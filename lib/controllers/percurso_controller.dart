import 'package:flutter/foundation.dart';

import '../core/utils/estado_carga.dart';
import '../models/models.dart';
import '../services/api/smartway_api_service.dart';

/// Controller da tela Percurso: caminhos do par com o status de cada trecho.
class PercursoController extends ChangeNotifier {
  PercursoController(this._api, this.destino, this.evitar);

  final SmartWayApiService _api;
  final Destino destino;
  final Set<Obstaculo> evitar;

  EstadoCarga _estado = EstadoCarga.carregando;
  Object? _erro;
  List<Rota> _rotas = const [];
  int abaAtual = 0;

  EstadoCarga get estado => _estado;
  Object? get erro => _erro;
  List<Rota> get rotas => _rotas;

  Future<void> carregar() async {
    _estado = EstadoCarga.carregando;
    _erro = null;
    notifyListeners();
    try {
      _rotas = await _api.rotas(destino, evitar);
      _estado = EstadoCarga.pronto;
    } catch (e) {
      _erro = e;
      _estado = EstadoCarga.erro;
    }
    notifyListeners();
  }
}
