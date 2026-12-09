enum TipoErroApi {
  /// A API respondeu no formato `{"erro": "...", "campo": "..."}`.
  api,

  /// Erro HTTP fora desse formato (415, 405, 500 no padrão do Spring).
  http,
  timeout,
  semConexao,
}

/// Falha ao falar com a API. O texto para a pessoa é montado na view (i18n);
/// só [TipoErroApi.api] traz a mensagem pronta, vinda do back.
class ApiErro implements Exception {
  const ApiErro(this.tipo, {this.mensagem, this.campo, this.statusCode});

  final TipoErroApi tipo;
  final String? mensagem;
  final String? campo;
  final int? statusCode;

  @override
  String toString() => 'ApiErro($tipo, $statusCode, $campo, $mensagem)';
}
