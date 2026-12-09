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
