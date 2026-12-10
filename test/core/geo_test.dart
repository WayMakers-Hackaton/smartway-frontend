import 'package:flutter_test/flutter_test.dart';
import 'package:smartway/core/utils/geo.dart';

void main() {
  test('ponto médio fica na metade do comprimento, em cima da linha', () {
    // No equador, 3 para o leste e 1 para o norte: a metade (2) cai no primeiro pedaço.
    // A média das pontas daria (1,5; 0,5), fora da linha.
    final meio = pontoMedio(const [(lng: 0, lat: 0), (lng: 3, lat: 0), (lng: 3, lat: 1)]);
    expect(meio.lng, closeTo(2, 1e-9));
    expect(meio.lat, closeTo(0, 1e-9));
  });

  test('trecho reto de dois pontos: a média das pontas', () {
    final meio = pontoMedio(const [(lng: -49.0661, lat: -26.9194), (lng: -49.0656, lat: -26.9194)]);
    expect(meio.lng, closeTo(-49.06585, 1e-9));
    expect(meio.lat, closeTo(-26.9194, 1e-9));
  });

  test('um ponto só ou pontos repetidos', () {
    expect(pontoMedio(const [(lng: 1, lat: 2)]), (lng: 1.0, lat: 2.0));
    expect(pontoMedio(const [(lng: 1, lat: 2), (lng: 1, lat: 2)]), (lng: 1.0, lat: 2.0));
  });
}
