// Modelos do contrato da API (seções 5 e 8.6 do contexto).
// O front nunca calcula status: ele só lê o que a API devolve.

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

/// Par origem/destino com rota cadastrada (GET /api/destinos).
class Destino {
  const Destino({required this.origem, required this.destino});

  final String origem;
  final String destino;

  factory Destino.fromJson(Map<String, dynamic> json) => Destino(
        origem: json['origem'] as String,
        destino: json['destino'] as String,
      );

  Map<String, dynamic> toJson() => {'origem': origem, 'destino': destino};

  @override
  bool operator ==(Object other) =>
      other is Destino && other.origem == origem && other.destino == destino;

  @override
  int get hashCode => Object.hash(origem, destino);
}

class Observacao {
  const Observacao({
    required this.id,
    required this.trechoId,
    required this.observadoEm,
    required this.piso,
    required this.temDegrau,
    required this.temRampa,
    required this.bloqueado,
    this.descricao,
  });

  final int id;
  final int trechoId;
  final DateTime observadoEm;
  final Piso piso;
  final bool temDegrau;
  final bool temRampa;
  final bool bloqueado;
  final String? descricao;

  factory Observacao.fromJson(Map<String, dynamic> json) => Observacao(
        id: (json['id'] as num).toInt(),
        trechoId: (json['trechoId'] as num).toInt(),
        observadoEm: DateTime.parse(json['observadoEm'] as String),
        piso: PisoApi.ler(json['piso']),
        temDegrau: json['temDegrau'] as bool,
        temRampa: json['temRampa'] as bool,
        bloqueado: json['bloqueado'] as bool,
        descricao: json['descricao'] as String?,
      );
}

/// Corpo do POST /api/trechos/{id}/observacoes. Data e autor não são enviados.
class NovaObservacao {
  const NovaObservacao({
    required this.piso,
    required this.temDegrau,
    required this.temRampa,
    required this.bloqueado,
    this.descricao,
  });

  final Piso piso;
  final bool temDegrau;
  final bool temRampa;
  final bool bloqueado;
  final String? descricao;

  Map<String, dynamic> toJson() {
    final texto = descricao?.trim();
    return {
      'piso': piso.api,
      'temDegrau': temDegrau,
      'temRampa': temRampa,
      'bloqueado': bloqueado,
      'descricao': (texto == null || texto.isEmpty) ? null : texto,
    };
  }
}

/// Ponto no formato da API: [lng, lat].
typedef Coordenada = ({double lng, double lat});

class Trecho {
  const Trecho({
    required this.id,
    required this.nome,
    required this.coordenadas,
    required this.comprimentoM,
    required this.status,
    required this.motivos,
    this.ultimaObservacao,
  });

  final int id;
  final String nome;
  final List<Coordenada> coordenadas;
  final int comprimentoM;
  final Status status;
  final List<Obstaculo> motivos;

  /// `null` quando o trecho não tem observação.
  final Observacao? ultimaObservacao;

  factory Trecho.fromJson(Map<String, dynamic> json) => Trecho(
        id: (json['id'] as num).toInt(),
        nome: json['nome'] as String,
        coordenadas: [
          for (final ponto in json['coordenadas'] as List)
            (
              lng: ((ponto as List)[0] as num).toDouble(),
              lat: (ponto[1] as num).toDouble(),
            ),
        ],
        comprimentoM: (json['comprimentoM'] as num).toInt(),
        status: StatusApi.ler(json['status']),
        motivos: [
          for (final m in (json['motivos'] as List? ?? const []))
            ObstaculoApi.ler(m),
        ],
        ultimaObservacao: json['ultimaObservacao'] == null
            ? null
            : Observacao.fromJson(
                json['ultimaObservacao'] as Map<String, dynamic>),
      );
}

class Resumo {
  const Resumo({required this.totalMetros, required this.porStatus});

  final int totalMetros;
  final Map<Status, int> porStatus;

  int quantos(Status status) => porStatus[status] ?? 0;

  factory Resumo.fromJson(Map<String, dynamic> json) => Resumo(
        totalMetros: (json['totalMetros'] as num).toInt(),
        porStatus: {
          for (final e in (json['porStatus'] as Map<String, dynamic>).entries)
            StatusApi.ler(e.key): (e.value as num).toInt(),
        },
      );
}

class Rota {
  const Rota({
    required this.id,
    required this.nome,
    required this.origem,
    required this.destino,
    required this.trechos,
    required this.resumo,
  });

  final int id;
  final String nome;
  final String origem;
  final String destino;
  final List<Trecho> trechos;
  final Resumo resumo;

  factory Rota.fromJson(Map<String, dynamic> json) => Rota(
        id: (json['id'] as num).toInt(),
        nome: json['nome'] as String,
        origem: json['origem'] as String,
        destino: json['destino'] as String,
        trechos: [
          for (final t in json['trechos'] as List)
            Trecho.fromJson(t as Map<String, dynamic>),
        ],
        resumo: Resumo.fromJson(json['resumo'] as Map<String, dynamic>),
      );
}
