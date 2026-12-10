import 'enums.dart';
import 'observacao.dart';

/// Ponto no formato da API: [lng, lat].
typedef Coordenada = ({double lng, double lat});

/// Trecho avaliado pela API. O app nunca calcula o status: só lê.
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
          for (final m in (json['motivos'] as List? ?? const [])) ObstaculoApi.ler(m),
        ],
        ultimaObservacao: json['ultimaObservacao'] == null
            ? null
            : Observacao.fromJson(json['ultimaObservacao'] as Map<String, dynamic>),
      );
}
