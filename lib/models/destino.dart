/// Par origem/destino com rota cadastrada (GET /api/destinos).
class Destino {
  const Destino({required this.origem, required this.destino});

  /// A API não tem endpoint de origens: no MVP toda rota sai daqui.
  static const origemPadrao = 'Terminal';

  final String origem;
  final String destino;

  /// Um item de GET /api/destinos. O develop devolve só o nome do destino
  /// (`"Praça Central"`) e a origem fica [origemPadrao]. Se o back passar a
  /// mandar `{"origem", "destino"}`, o par vem completo.
  factory Destino.daApi(Object? json) => switch (json) {
        String destino => Destino(origem: origemPadrao, destino: destino),
        Map<String, dynamic> par => Destino.fromJson(par),
        _ => throw FormatException('Destino inesperado: $json'),
      };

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
