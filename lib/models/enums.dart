// Enums do contrato da API e a conversão para o texto que a API usa.

enum Status { acessivel, barreira, desatualizado, semInformacao }

enum Obstaculo { degrau, bloqueio, semRampa, pisoIrregular }

enum Piso { regular, irregular, semCalcada }

const _status = {
  'ACESSIVEL': Status.acessivel,
  'BARREIRA': Status.barreira,
  'DESATUALIZADO': Status.desatualizado,
  'SEM_INFORMACAO': Status.semInformacao,
};

const _obstaculos = {
  'DEGRAU': Obstaculo.degrau,
  'BLOQUEIO': Obstaculo.bloqueio,
  'SEM_RAMPA': Obstaculo.semRampa,
  'PISO_IRREGULAR': Obstaculo.pisoIrregular,
};

const _pisos = {
  'REGULAR': Piso.regular,
  'IRREGULAR': Piso.irregular,
  'SEM_CALCADA': Piso.semCalcada,
};

String _chave<T>(Map<String, T> mapa, T valor) =>
    mapa.entries.firstWhere((e) => e.value == valor).key;

T _ler<T>(Map<String, T> mapa, Object? valor, String campo) {
  final resultado = mapa[valor];
  if (resultado == null) {
    throw FormatException('Valor inesperado em "$campo": $valor');
  }
  return resultado;
}

extension StatusApi on Status {
  String get api => _chave(_status, this);
  static Status ler(Object? valor) => _ler(_status, valor, 'status');
}

extension ObstaculoApi on Obstaculo {
  String get api => _chave(_obstaculos, this);
  static Obstaculo ler(Object? valor) => _ler(_obstaculos, valor, 'motivos');
}

extension PisoApi on Piso {
  String get api => _chave(_pisos, this);
  static Piso ler(Object? valor) => _ler(_pisos, valor, 'piso');
}

/// Monta o parâmetro `evitar`: maiúsculas, separados por vírgula, sem vírgula no final.
String evitarParaApi(Set<Obstaculo> evitar) =>
    (evitar.toList()..sort((a, b) => a.index.compareTo(b.index)))
        .map((o) => o.api)
        .join(',');
