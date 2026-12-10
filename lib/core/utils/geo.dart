import 'dart:math';

import '../../models/models.dart';

/// Ponto na metade do comprimento da linha (não a média das pontas), para a
/// marca de status ficar em cima do trecho mesmo quando ele faz curva.
///
/// A longitude é encolhida pelo cosseno da latitude; para trechos de poucas
/// centenas de metros isso basta. [linha] não pode ser vazia.
Coordenada pontoMedio(List<Coordenada> linha) {
  double distancia(Coordenada a, Coordenada b) {
    final dx = (b.lng - a.lng) * cos(a.lat * pi / 180);
    final dy = b.lat - a.lat;
    return sqrt(dx * dx + dy * dy);
  }

  final partes = [for (var i = 1; i < linha.length; i++) distancia(linha[i - 1], linha[i])];
  var falta = partes.fold<double>(0, (s, d) => s + d) / 2;
  for (final (i, parte) in partes.indexed) {
    if (parte > 0 && falta <= parte) {
      final a = linha[i], b = linha[i + 1], t = falta / parte;
      return (lng: a.lng + (b.lng - a.lng) * t, lat: a.lat + (b.lat - a.lat) * t);
    }
    falta -= parte;
  }
  return linha.last;
}
