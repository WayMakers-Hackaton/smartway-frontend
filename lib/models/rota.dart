import 'enums.dart';
import 'trecho.dart';

class Resumo {
  const Resumo({required this.totalMetros, required this.porStatus});

  final int totalMetros;
  final Map<Status, int> porStatus;

  int quantos(Status status) => porStatus[status] ?? 0;

  /// Trechos que ninguém confirmou há pouco tempo (desatualizados ou sem informação).
  int get semConfirmacao => quantos(Status.desatualizado) + quantos(Status.semInformacao);

  factory Resumo.fromJson(Map<String, dynamic> json) => Resumo(
        totalMetros: (json['totalMetros'] as num).toInt(),
        porStatus: {
          for (final e in (json['porStatus'] as Map<String, dynamic>).entries)
            StatusApi.ler(e.key): (e.value as num).toInt(),
        },
      );
}

/// Caminho entre origem e destino, com os trechos em ordem.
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
          for (final t in json['trechos'] as List) Trecho.fromJson(t as Map<String, dynamic>),
        ],
        resumo: Resumo.fromJson(json['resumo'] as Map<String, dynamic>),
      );
}
