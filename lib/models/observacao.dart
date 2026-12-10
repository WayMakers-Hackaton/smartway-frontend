import 'enums.dart';

/// Observação de um trecho, como a API devolve.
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

  /// `descricao` só vai quando tem texto; vazia ou só espaços fica de fora.
  Map<String, dynamic> toJson() {
    final texto = descricao?.trim() ?? '';
    return {
      'piso': piso.api,
      'temDegrau': temDegrau,
      'temRampa': temRampa,
      'bloqueado': bloqueado,
      if (texto.isNotEmpty) 'descricao': texto,
    };
  }
}
