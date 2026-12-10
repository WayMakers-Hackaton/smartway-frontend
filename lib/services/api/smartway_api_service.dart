import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../core/config/app_config.dart';
import '../../models/models.dart';
import 'api_erro.dart';
import 'mock/mock_backend.dart';

export 'api_erro.dart';

/// Cliente dos endpoints do SmartWay.
///
/// O mesmo código serve para a API real e para o mock: no mock, o [http.Client]
/// é trocado por um servidor falso em memória ([MockBackend]) que devolve o
/// mesmo JSON do back. Assim a troca mock -> HTTP real é só a flag em [ConfigApi].
class SmartWayApiService {
  SmartWayApiService({required this.baseUrl, required http.Client cliente})
      : _cliente = cliente;

  /// Escolhe mock ou HTTP real conforme [ConfigApi].
  factory SmartWayApiService.daConfig(ConfigApi config) => config.usarMock
      ? SmartWayApiService(baseUrl: MockBackend.baseUrl, cliente: MockBackend().cliente())
      : SmartWayApiService(baseUrl: config.apiUrl, cliente: http.Client());

  final String baseUrl;
  final http.Client _cliente;

  static const _timeout = Duration(seconds: 15);

  /// O develop devolve só os nomes (`["Praça Central"]`); a origem é
  /// [Destino.origemPadrao]. Ver [Destino.daApi].
  Future<List<Destino>> destinos() async {
    final json = await _get('/destinos') as List;
    return [for (final d in json) Destino.daApi(d)];
  }

  Future<List<Rota>> rotas(Destino destino, Set<Obstaculo> evitar) async {
    final json = await _get('/rotas', {
      'origem': destino.origem,
      'destino': destino.destino,
      ..._evitar(evitar),
    }) as List;
    return [for (final r in json) Rota.fromJson(r as Map<String, dynamic>)];
  }

  /// Todos os trechos, avaliados para o mesmo `evitar` de [rotas]. Nenhuma tela usa hoje.
  Future<List<Trecho>> trechos(Set<Obstaculo> evitar) async {
    final json = await _get('/trechos', _evitar(evitar)) as List;
    return [for (final t in json) Trecho.fromJson(t as Map<String, dynamic>)];
  }

  Future<List<Observacao>> historico(int trechoId) async {
    final json = await _get('/trechos/$trechoId/observacoes') as List;
    return [for (final o in json) Observacao.fromJson(o as Map<String, dynamic>)];
  }

  Future<Observacao> registrar(int trechoId, NovaObservacao nova) async {
    final json = await _enviar(() => _cliente.post(
          _uri('/trechos/$trechoId/observacoes'),
          // Sem este header o pacote http manda text/plain e a API responde 415.
          headers: {'Content-Type': 'application/json; charset=utf-8'},
          body: jsonEncode(nova.toJson()),
        ));
    return Observacao.fromJson(json as Map<String, dynamic>);
  }

  /// `evitar` só vai quando a pessoa marcou algo.
  static Map<String, String> _evitar(Set<Obstaculo> evitar) =>
      evitar.isEmpty ? const {} : {'evitar': evitarParaApi(evitar)};

  Uri _uri(String caminho, [Map<String, String>? query]) {
    final uri = Uri.parse('$baseUrl$caminho');
    return (query == null || query.isEmpty) ? uri : uri.replace(queryParameters: query);
  }

  Future<Object?> _get(String caminho, [Map<String, String>? query]) =>
      _enviar(() => _cliente.get(_uri(caminho, query),
          headers: {'Accept': 'application/json'}));

  Future<Object?> _enviar(Future<http.Response> Function() requisicao) async {
    final http.Response resposta;
    try {
      resposta = await requisicao().timeout(_timeout);
    } on TimeoutException {
      throw const ApiErro(TipoErroApi.timeout);
    } on IOException {
      // SocketException (sem rede, DNS) e HandshakeException (TLS do HTTPS).
      throw const ApiErro(TipoErroApi.semConexao);
    } on http.ClientException {
      throw const ApiErro(TipoErroApi.semConexao);
    }

    final texto = utf8.decode(resposta.bodyBytes);
    Object? corpo;
    try {
      corpo = texto.isEmpty ? null : jsonDecode(texto);
    } on FormatException {
      corpo = null;
    }

    if (resposta.statusCode >= 200 && resposta.statusCode < 300) {
      return corpo;
    }
    if (corpo is Map && corpo['erro'] is String) {
      throw ApiErro(TipoErroApi.api,
          mensagem: corpo['erro'] as String,
          campo: corpo['campo'] as String?,
          statusCode: resposta.statusCode);
    }
    throw ApiErro(TipoErroApi.http, statusCode: resposta.statusCode);
  }
}
