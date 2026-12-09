import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../config.dart';
import '../modelos/modelos.dart';
import 'mock_backend.dart';

/// Erro da API no formato `{"erro": "...", "campo": "..."}`, ou um erro genérico
/// (sem rede, 415/405/500 no formato padrão do Spring etc.).
class ApiErro implements Exception {
  const ApiErro(this.mensagem, {this.campo, this.statusCode});

  final String mensagem;
  final String? campo;
  final int? statusCode;

  @override
  String toString() => mensagem;
}

/// Cliente dos endpoints do SmartWay.
///
/// O mesmo código serve para a API real e para o mock: no mock, o [http.Client]
/// é trocado por um servidor falso em memória ([MockBackend]) que devolve o
/// mesmo JSON do back. Assim a troca mock -> HTTP real é só a flag em [Config].
class SmartWayApi {
  SmartWayApi({required this.baseUrl, required http.Client cliente})
      : _cliente = cliente;

  /// Escolhe mock ou HTTP real conforme [Config].
  factory SmartWayApi.daConfig() => Config.usarMock
      ? SmartWayApi(baseUrl: MockBackend.baseUrl, cliente: MockBackend().cliente())
      : SmartWayApi(baseUrl: Config.apiUrl, cliente: http.Client());

  final String baseUrl;
  final http.Client _cliente;

  static const _timeout = Duration(seconds: 10);

  Future<List<Destino>> destinos() async {
    final json = await _get('/destinos') as List;
    return [for (final d in json) Destino.fromJson(d as Map<String, dynamic>)];
  }

  Future<List<Rota>> rotas(Destino destino, Set<Obstaculo> evitar) async {
    final json = await _get('/rotas', {
      'origem': destino.origem,
      'destino': destino.destino,
      if (evitar.isNotEmpty) 'evitar': evitarParaApi(evitar),
    }) as List;
    return [for (final r in json) Rota.fromJson(r as Map<String, dynamic>)];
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

  Uri _uri(String caminho, [Map<String, String>? query]) {
    final uri = Uri.parse('$baseUrl$caminho');
    return query == null ? uri : uri.replace(queryParameters: query);
  }

  Future<Object?> _get(String caminho, [Map<String, String>? query]) =>
      _enviar(() => _cliente.get(_uri(caminho, query),
          headers: {'Accept': 'application/json'}));

  Future<Object?> _enviar(Future<http.Response> Function() requisicao) async {
    final http.Response resposta;
    try {
      resposta = await requisicao().timeout(_timeout);
    } on TimeoutException {
      throw const ApiErro('A API demorou para responder. Tente de novo.');
    } on SocketException {
      throw const ApiErro(
          'Sem conexão com a API. Confira o Wi-Fi e o endereço do servidor.');
    } on http.ClientException {
      throw const ApiErro(
          'Sem conexão com a API. Confira o Wi-Fi e o endereço do servidor.');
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
      throw ApiErro(corpo['erro'] as String,
          campo: corpo['campo'] as String?, statusCode: resposta.statusCode);
    }
    throw ApiErro(
        'Não foi possível concluir (erro ${resposta.statusCode}). Tente de novo.',
        statusCode: resposta.statusCode);
  }
}
