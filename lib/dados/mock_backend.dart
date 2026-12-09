import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// Servidor falso, em memória, que imita a API do back (branch feat/api-smartway).
///
/// Fonte: SmartWayController.java, Acessibilidade.java e data.sql. Devolve o
/// mesmo JSON, os mesmos códigos HTTP e as mesmas mensagens de erro, para o app
/// funcionar igual com mock e com a API real.
///
/// Diferenças conhecidas em relação ao back de hoje:
/// - GET /destinos já devolve [{origem, destino}] (pedido ao back).
/// - A regra de status existe aqui só para simular o servidor. O app nunca
///   calcula status fora deste arquivo.
/// - Como no H2, os dados voltam ao seed quando o app reinicia.
class MockBackend {
  MockBackend({DateTime Function()? agora, this.latencia = const Duration(milliseconds: 350)})
      : _agora = agora ?? DateTime.now {
    _semear();
  }

  static const baseUrl = 'http://mock.smartway/api';
  static const diasDesatualizado = 60;

  final DateTime Function() _agora;
  final Duration latencia;

  final _trechos = <Map<String, dynamic>>[];
  final _rotas = <Map<String, dynamic>>[];
  final _rotaTrechos = <int, List<int>>{};
  final _observacoes = <Map<String, dynamic>>[];
  int _proximaObservacao = 1;

  static const _evitarValidos = {'DEGRAU', 'BLOQUEIO', 'SEM_RAMPA', 'PISO_IRREGULAR'};
  static const _pisosValidos = {'REGULAR', 'IRREGULAR', 'SEM_CALCADA'};
  static const _ordemStatus = ['ACESSIVEL', 'BARREIRA', 'DESATUALIZADO', 'SEM_INFORMACAO'];

  http.Client cliente() => MockClient((requisicao) async {
        if (latencia > Duration.zero) await Future<void>.delayed(latencia);
        return responder(requisicao);
      });

  // ---------------------------------------------------------------- seed

  void _semear() {
    // IDs e coordenadas iguais ao data.sql.
    _trechos.addAll([
      _trecho(1, 'Rampa da Rua das Flores', [[-49.0661, -26.9194], [-49.0645, -26.9198]], 180),
      _trecho(2, 'Escadaria da Rua Sete', [[-49.0661, -26.9194], [-49.0656, -26.9194]], 60),
      _trecho(3, 'Av. Central', [[-49.0650, -26.9194], [-49.0630, -26.9194]], 200),
      _trecho(4, 'Calçada da Rua das Flores', [[-49.0645, -26.9198], [-49.0650, -26.9194]], 75),
      _trecho(5, 'Travessa da Rua Sete', [[-49.0656, -26.9194], [-49.0650, -26.9194]], 65),
    ]);
    _rotas.addAll([
      {'id': 1, 'nome': 'Caminho mais curto', 'origem': 'Terminal', 'destino': 'Praça Central'},
      {'id': 2, 'nome': 'Pela Rua das Flores', 'origem': 'Terminal', 'destino': 'Praça Central'},
    ]);
    _rotaTrechos[1] = [2, 5, 3];
    _rotaTrechos[2] = [1, 4, 3];

    // Datas relativas, como CURRENT_TIMESTAMP - INTERVAL 'n' DAY no data.sql.
    final agora = _agora();
    void observar(int trecho, int diasAtras, String descricao,
        {bool degrau = false, bool rampa = true}) {
      _observacoes.add({
        'id': _proximaObservacao++,
        'trechoId': trecho,
        'observadoEm': agora.subtract(Duration(days: diasAtras)),
        'piso': 'REGULAR',
        'temDegrau': degrau,
        'temRampa': rampa,
        'bloqueado': false,
        'descricao': descricao,
      });
    }

    observar(2, 87, 'Registro anterior da escadaria.', degrau: true, rampa: false);
    observar(2, 2, 'Escadaria sem rampa.', degrau: true, rampa: false);
    observar(1, 87, 'Rampa sem obstáculos.');
    observar(4, 1, 'Calçada regular e livre.');
    observar(5, 1, 'Travessa livre.');
  }

  Map<String, dynamic> _trecho(int id, String nome, List<List<double>> coords, int metros) =>
      {'id': id, 'nome': nome, 'coordenadas': coords, 'comprimentoM': metros};

  // ---------------------------------------------------------------- rotas HTTP

  /// Atende uma requisição como o SmartWayController.
  Future<http.Response> responder(http.Request req) async {
    final prefixo = Uri.parse(baseUrl).path;
    final caminho = req.url.path.startsWith(prefixo)
        ? req.url.path.substring(prefixo.length)
        : req.url.path;
    final partes = caminho.split('/').where((p) => p.isNotEmpty).toList();
    final q = req.url.queryParameters;

    try {
      if (req.method == 'GET' && caminho == '/destinos') {
        return _json(200, _destinos());
      }
      if (req.method == 'GET' && caminho == '/rotas') {
        final origem = (q['origem'] ?? '').trim();
        final destino = (q['destino'] ?? '').trim();
        if (origem.isEmpty) throw _Erro(400, 'Informe a origem.', 'origem');
        if (destino.isEmpty) throw _Erro(400, 'Informe o destino.', 'destino');
        return _json(200, _rotasAvaliadas(origem, destino, _lerPerfil(q['evitar'] ?? '')));
      }
      if (req.method == 'GET' && caminho == '/trechos') {
        final perfil = _lerPerfil(q['evitar'] ?? '');
        return _json(200, [for (final t in _trechos) _avaliarTrecho(t, perfil)]);
      }
      if (partes.length == 3 && partes[0] == 'trechos' && partes[2] == 'observacoes') {
        final id = int.tryParse(partes[1]);
        if (id == null) throw _Erro(400, 'Valor inválido.', 'id');
        if (!_trechos.any((t) => t['id'] == id)) {
          throw _Erro(404, 'Trecho não encontrado.', 'id');
        }
        if (req.method == 'GET') {
          return _json(200, [for (final o in _historico(id)) _observacaoJson(o)]);
        }
        if (req.method == 'POST') {
          if (!(req.headers['content-type'] ?? '').contains('application/json')) {
            // Igual ao Spring: 415 fora do formato {erro, campo}.
            return _json(415, {'status': 415, 'error': 'Unsupported Media Type'});
          }
          return _json(201, _observacaoJson(_registrar(id, req.body)));
        }
        return _json(405, {'status': 405, 'error': 'Method Not Allowed'});
      }
      return _json(404, {'status': 404, 'error': 'Not Found'});
    } on _Erro catch (e) {
      return _json(e.status, {'erro': e.mensagem, 'campo': e.campo});
    }
  }

  http.Response _json(int status, Object corpo) => http.Response.bytes(
        utf8.encode(jsonEncode(corpo)),
        status,
        headers: {'content-type': 'application/json'},
      );

  // ---------------------------------------------------------------- regras

  List<Map<String, String>> _destinos() {
    final pares = {for (final r in _rotas) '${r['origem']}\u0000${r['destino']}'}.toList()..sort();
    return [
      for (final p in pares)
        {'origem': p.split('\u0000')[0], 'destino': p.split('\u0000')[1]},
    ];
  }

  Set<String> _lerPerfil(String evitar) {
    if (evitar.trim().isEmpty) return {};
    final perfil = <String>{};
    for (final valor in evitar.split(',')) {
      final v = valor.trim();
      if (!_evitarValidos.contains(v)) {
        throw _Erro(400, 'Opção de acessibilidade inválida.', 'evitar');
      }
      perfil.add(v);
    }
    return perfil;
  }

  List<Map<String, dynamic>> _rotasAvaliadas(String origem, String destino, Set<String> perfil) {
    return [
      for (final rota in _rotas.where((r) => r['origem'] == origem && r['destino'] == destino))
        () {
          final trechos = [
            for (final id in _rotaTrechos[rota['id']]!)
              _avaliarTrecho(_trechos.firstWhere((t) => t['id'] == id), perfil),
          ];
          final contagem = {for (final s in _ordemStatus) s: 0};
          for (final t in trechos) {
            contagem[t['status'] as String] = contagem[t['status']]! + 1;
          }
          return {
            ...rota,
            'trechos': trechos,
            'resumo': {
              'totalMetros': trechos.fold<int>(0, (s, t) => s + (t['comprimentoM'] as int)),
              'porStatus': contagem,
            },
          };
        }(),
    ];
  }

  List<Map<String, dynamic>> _historico(int trechoId) {
    final lista = _observacoes.where((o) => o['trechoId'] == trechoId).toList()
      ..sort((a, b) {
        final porData = (b['observadoEm'] as DateTime).compareTo(a['observadoEm'] as DateTime);
        return porData != 0 ? porData : (b['id'] as int).compareTo(a['id'] as int);
      });
    return lista;
  }

  Map<String, dynamic> _avaliarTrecho(Map<String, dynamic> trecho, Set<String> perfil) {
    final historico = _historico(trecho['id'] as int);
    final ultima = historico.isEmpty ? null : historico.first;
    String status;
    var motivos = <String>[];
    if (ultima == null) {
      status = 'SEM_INFORMACAO';
    } else if (_dataBrasilia(ultima['observadoEm'] as DateTime)
        .add(const Duration(days: diasDesatualizado))
        .isBefore(_dataBrasilia(_agora()))) {
      status = 'DESATUALIZADO';
    } else {
      // Mesma ordem do enum Obstaculo no back.
      motivos = [
        for (final o in ['DEGRAU', 'BLOQUEIO', 'SEM_RAMPA', 'PISO_IRREGULAR'])
          if (perfil.contains(o) &&
              switch (o) {
                'DEGRAU' => ultima['temDegrau'] == true,
                'BLOQUEIO' => ultima['bloqueado'] == true,
                'SEM_RAMPA' => ultima['temRampa'] == false,
                _ => ultima['piso'] != 'REGULAR',
              })
            o,
      ];
      status = motivos.isEmpty ? 'ACESSIVEL' : 'BARREIRA';
    }
    return {
      ...trecho,
      'status': status,
      'motivos': motivos,
      'ultimaObservacao': ultima == null ? null : _observacaoJson(ultima),
    };
  }

  Map<String, dynamic> _registrar(int trechoId, String corpo) {
    Object? dados;
    try {
      dados = jsonDecode(corpo);
    } on FormatException {
      throw _Erro(400, 'Envie um corpo JSON válido.', 'corpo');
    }
    if (dados is! Map<String, dynamic>) throw _Erro(400, 'Envie um objeto JSON.', 'corpo');

    final piso = dados['piso'];
    if (piso is! String) {
      throw _Erro(400, 'Informe o piso como REGULAR, IRREGULAR ou SEM_CALCADA.', 'piso');
    }
    if (!_pisosValidos.contains(piso)) {
      throw _Erro(400, 'Use REGULAR, IRREGULAR ou SEM_CALCADA.', 'piso');
    }
    bool booleano(String campo) {
      final v = dados as Map<String, dynamic>;
      if (v[campo] is! bool) throw _Erro(400, 'Informe true ou false.', campo);
      return v[campo] as bool;
    }

    final temDegrau = booleano('temDegrau');
    final temRampa = booleano('temRampa');
    final bloqueado = booleano('bloqueado');

    final bruta = dados['descricao'];
    String? descricao;
    if (bruta != null) {
      if (bruta is! String) throw _Erro(400, 'Informe a descrição como texto.', 'descricao');
      descricao = bruta.trim();
      if (descricao.length > 280) {
        throw _Erro(400, 'A descrição pode ter até 280 caracteres.', 'descricao');
      }
      if (descricao.isEmpty) descricao = null;
    }

    final nova = {
      'id': _proximaObservacao++,
      'trechoId': trechoId,
      'observadoEm': _agora(), // data do servidor; o cliente não manda data
      'piso': piso,
      'temDegrau': temDegrau,
      'temRampa': temRampa,
      'bloqueado': bloqueado,
      'descricao': descricao,
    };
    _observacoes.add(nova);
    return nova;
  }

  Map<String, dynamic> _observacaoJson(Map<String, dynamic> o) => {
        ...o,
        'observadoEm': _isoBrasilia(o['observadoEm'] as DateTime),
      };

  // ---------------------------------------------------------------- datas (America/Sao_Paulo, -03:00)

  static DateTime _brasilia(DateTime d) => d.toUtc().subtract(const Duration(hours: 3));

  static DateTime _dataBrasilia(DateTime d) {
    final b = _brasilia(d);
    return DateTime.utc(b.year, b.month, b.day);
  }

  /// Ex.: 2026-12-07T00:31:00.000000-03:00, como o Jackson do back.
  static String _isoBrasilia(DateTime d) {
    final b = _brasilia(d);
    String dois(int n) => n.toString().padLeft(2, '0');
    final micro = (b.millisecond * 1000 + b.microsecond).toString().padLeft(6, '0');
    return '${b.year.toString().padLeft(4, '0')}-${dois(b.month)}-${dois(b.day)}'
        'T${dois(b.hour)}:${dois(b.minute)}:${dois(b.second)}.$micro-03:00';
  }
}

class _Erro implements Exception {
  _Erro(this.status, this.mensagem, this.campo);
  final int status;
  final String mensagem;
  final String campo;
}
