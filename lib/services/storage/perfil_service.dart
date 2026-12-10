import 'package:shared_preferences/shared_preferences.dart';

import '../../models/models.dart';

/// Perfil de quem usa o app. Fica só no aparelho (sem login, sem dado de saúde
/// no servidor); só o `evitar` vai como parâmetro em cada consulta.
class PerfilService {
  PerfilService(this._prefs);

  static Future<PerfilService> abrir() async =>
      PerfilService(await SharedPreferences.getInstance());

  final SharedPreferences _prefs;

  static const _chaveEvitar = 'perfil.evitar';
  static const _chaveDeslocamento = 'perfil.deslocamento';
  static const _chaveSemInformacao = 'perfil.evitarSemInformacao';
  static const _chaveOrigem = 'ultimo.origem';
  static const _chaveDestino = 'ultimo.destino';

  Perfil get perfil => Perfil(
        deslocamento: deslocamento,
        evitar: evitar,
        evitarSemInformacao: evitarSemInformacao,
      );

  Set<Obstaculo> get evitar {
    final salvos = _prefs.getStringList(_chaveEvitar) ?? const [];
    return {
      for (final o in Obstaculo.values)
        if (salvos.contains(o.api)) o,
    };
  }

  Future<void> salvarEvitar(Set<Obstaculo> evitar) =>
      _prefs.setStringList(_chaveEvitar, [for (final o in evitar) o.api]);

  Deslocamento? get deslocamento =>
      Deslocamento.values.asNameMap()[_prefs.getString(_chaveDeslocamento)];

  Future<void> salvarDeslocamento(Deslocamento? d) => d == null
      ? _prefs.remove(_chaveDeslocamento)
      : _prefs.setString(_chaveDeslocamento, d.name);

  bool get evitarSemInformacao => _prefs.getBool(_chaveSemInformacao) ?? false;

  Future<void> salvarEvitarSemInformacao(bool marcado) =>
      _prefs.setBool(_chaveSemInformacao, marcado);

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
