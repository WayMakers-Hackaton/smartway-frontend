import 'package:shared_preferences/shared_preferences.dart';

import '../../models/models.dart';

/// Perfil de quem usa o app. Fica só no aparelho (sem login, sem dado de saúde
/// no servidor) e vai como parâmetro `evitar` em cada consulta.
class PerfilService {
  PerfilService(this._prefs);

  static Future<PerfilService> abrir() async =>
      PerfilService(await SharedPreferences.getInstance());

  final SharedPreferences _prefs;

  static const _chaveEvitar = 'perfil.evitar';
  static const _chaveOrigem = 'ultimo.origem';
  static const _chaveDestino = 'ultimo.destino';

  Set<Obstaculo> get evitar {
    final salvos = _prefs.getStringList(_chaveEvitar) ?? const [];
    return {
      for (final o in Obstaculo.values)
        if (salvos.contains(o.api)) o,
    };
  }

  Future<void> salvarEvitar(Set<Obstaculo> evitar) =>
      _prefs.setStringList(_chaveEvitar, [for (final o in evitar) o.api]);

  Destino? get ultimoDestino {
    final origem = _prefs.getString(_chaveOrigem);
    final destino = _prefs.getString(_chaveDestino);
    if (origem == null || destino == null) return null;
    return Destino(origem: origem, destino: destino);
  }

  Future<void> salvarDestino(Destino d) async {
    await _prefs.setString(_chaveOrigem, d.origem);
    await _prefs.setString(_chaveDestino, d.destino);
  }
}
