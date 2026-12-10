import 'package:flutter/foundation.dart';

import '../core/utils/estado_carga.dart';
import '../models/models.dart';
import '../services/api/smartway_api_service.dart';

/// Controller da tela Registrar: formulário da nova observação e histórico.
///
/// Se o trecho já tem registro, as respostas vêm dele e a pessoa muda só o que
/// estiver diferente. Sem registro, as quatro começam vazias (null) para
/// ninguém enviar "não tem rampa" sem querer.
class RegistrarController extends ChangeNotifier {
  RegistrarController(this._api, this.trecho) {
    final ultima = trecho.ultimaObservacao;
    if (ultima != null) {
      piso = ultima.piso;
      temDegrau = ultima.temDegrau;
      temRampa = ultima.temRampa;
      bloqueado = ultima.bloqueado;
    }
  }

  final SmartWayApiService _api;
  final Trecho trecho;

  // Histórico
  EstadoCarga _estadoHistorico = EstadoCarga.carregando;
  Object? _erroHistorico;
  List<Observacao> _historico = const [];

  EstadoCarga get estadoHistorico => _estadoHistorico;
  Object? get erroHistorico => _erroHistorico;
  List<Observacao> get historico => _historico;

  // Formulário
  Piso? piso;
  bool? temDegrau;
  bool? temRampa;
  bool? bloqueado;
  bool _tentouEnviar = false;
  bool _enviando = false;
  ApiErro? _erroEnvio;

  bool get tentouEnviar => _tentouEnviar;
  bool get enviando => _enviando;
  ApiErro? get erroEnvio => _erroEnvio;
  bool get completo => piso != null && temDegrau != null && temRampa != null && bloqueado != null;

  /// As respostas vieram do último registro do trecho.
  bool get preenchidoComUltimo => trecho.ultimaObservacao != null;

  /// Campo apontado pela API no último erro (piso, temDegrau, descricao...).
  String? get campoComErro => _erroEnvio?.campo;

  Future<void> carregarHistorico() async {
    _estadoHistorico = EstadoCarga.carregando;
    _erroHistorico = null;
    notifyListeners();
    try {
      _historico = await _api.historico(trecho.id);
      _estadoHistorico = EstadoCarga.pronto;
    } catch (e) {
      _erroHistorico = e;
      _estadoHistorico = EstadoCarga.erro;
    }
    notifyListeners();
  }

  void definirPiso(Piso? v) => _mudar(() => piso = v);
  void definirDegrau(bool? v) => _mudar(() => temDegrau = v);
  void definirRampa(bool? v) => _mudar(() => temRampa = v);
  void definirBloqueado(bool? v) => _mudar(() => bloqueado = v);

  void _mudar(VoidCallback f) {
    f();
    notifyListeners();
  }

  /// Envia a observação. Devolve `true` se a API aceitou.
  Future<bool> enviar(String descricao) async {
    _tentouEnviar = true;
    _erroEnvio = null;
    if (!completo) {
      notifyListeners();
      return false;
    }
    _enviando = true;
    notifyListeners();
    try {
      await _api.registrar(
        trecho.id,
        NovaObservacao(
          piso: piso!,
          temDegrau: temDegrau!,
          temRampa: temRampa!,
          bloqueado: bloqueado!,
          descricao: descricao,
        ),
      );
      return true;
    } on ApiErro catch (e) {
      _erroEnvio = e;
      return false;
    } finally {
      _enviando = false;
      notifyListeners();
    }
  }
}
