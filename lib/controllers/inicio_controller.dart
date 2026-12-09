import 'package:flutter/foundation.dart';

import '../core/utils/estado_carga.dart';
import '../models/models.dart';
import '../services/api/smartway_api_service.dart';
import '../services/storage/perfil_service.dart';

/// Controller da tela Início: destinos disponíveis e perfil do que evitar.
class InicioController extends ChangeNotifier {
  InicioController(this._api, this._perfil)
      : _evitar = _perfil.evitar,
        _escolhido = _perfil.ultimoDestino;

  final SmartWayApiService _api;
  final PerfilService _perfil;

  EstadoCarga _estado = EstadoCarga.carregando;
  Object? _erro;
  List<Destino> _destinos = const [];
  Destino? _escolhido;
  final Set<Obstaculo> _evitar;

  EstadoCarga get estado => _estado;
  Object? get erro => _erro;
  List<Destino> get destinos => _destinos;
  Destino? get escolhido => _escolhido;
  Set<Obstaculo> get evitar => Set.unmodifiable(_evitar);
  bool get podeContinuar => _escolhido != null;

  Future<void> carregar() async {
    _estado = EstadoCarga.carregando;
    _erro = null;
    notifyListeners();
    try {
      _destinos = await _api.destinos();
      // Mantém o último par usado, se ainda existir; senão, o primeiro.
      if (!_destinos.contains(_escolhido)) {
        _escolhido = _destinos.isEmpty ? null : _destinos.first;
      }
      _estado = EstadoCarga.pronto;
    } catch (e) {
      _erro = e;
      _estado = EstadoCarga.erro;
    }
    notifyListeners();
  }

  void escolher(Destino? destino) {
    _escolhido = destino;
    notifyListeners();
  }

  Future<void> alternar(Obstaculo o, bool marcado) async {
    marcado ? _evitar.add(o) : _evitar.remove(o);
    notifyListeners();
    await _perfil.salvarEvitar(_evitar);
  }

  /// Guarda o destino escolhido para a próxima abertura.
  Future<void> confirmarDestino() async {
    final d = _escolhido;
    if (d != null) await _perfil.salvarDestino(d);
  }
}
