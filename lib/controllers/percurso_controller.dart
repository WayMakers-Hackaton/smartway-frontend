import 'package:flutter/foundation.dart';

import '../core/utils/estado_carga.dart';
import '../models/models.dart';
import '../services/api/smartway_api_service.dart';

/// Controller da tela Percurso: caminhos do par com o status de cada trecho.
class PercursoController extends ChangeNotifier {
  PercursoController(this._api, this.destino, this.perfil);

  final SmartWayApiService _api;
  final Destino destino;
  final Perfil perfil;

  EstadoCarga _estado = EstadoCarga.carregando;
  Object? _erro;
  List<Rota> _rotas = const [];

  /// Caminho escolhido, pelo `rota.id` (estável enquanto a API não reinicia).
  int? _rotaId;

  EstadoCarga get estado => _estado;
  Object? get erro => _erro;
  List<Rota> get rotas => _rotas;
  Rota? get rota => _rotas.where((r) => r.id == _rotaId).firstOrNull;

  Future<void> carregar() async {
    _estado = EstadoCarga.carregando;
    _erro = null;
    notifyListeners();
    try {
      _rotas = await _api.rotas(destino, perfil.evitar);
      // Na primeira carga abre no caminho com menos barreiras; depois mantém a
      // escolha pelo id. Se o caminho sumiu (API reiniciou), escolhe de novo.
      if (rota == null) _rotaId = _menosBarreiras()?.id;
      _estado = EstadoCarga.pronto;
    } catch (e) {
      _erro = e;
      _estado = EstadoCarga.erro;
    }
    notifyListeners();
  }

  void selecionar(Rota r) {
    _rotaId = r.id;
    notifyListeners();
  }

  /// Usa só as contagens do resumo que o back devolve; em empate, a ordem da API.
  Rota? _menosBarreiras() {
    int peso(Rota r) => r.resumo.quantos(Status.barreira);
    int incerteza(Rota r) => perfil.evitarSemInformacao ? r.resumo.semConfirmacao : 0;
    Rota? melhor;
    for (final r in _rotas) {
      if (melhor == null ||
          peso(r) < peso(melhor) ||
          (peso(r) == peso(melhor) && incerteza(r) < incerteza(melhor))) {
        melhor = r;
      }
    }
    return melhor;
  }
}
