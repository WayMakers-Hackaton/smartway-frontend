import 'enums.dart';

/// Como a pessoa se desloca. Só aparece na tela; não vai para a API.
enum Deslocamento { cadeiraDeRodas, andadorOuMuletas, carrinhoDeBebe }

/// Perfil de quem usa o app, guardado só no aparelho.
///
/// Só [evitar] vai para a API. [deslocamento] e [evitarSemInformacao] mudam
/// apenas o que a tela destaca: o status de cada trecho continua vindo do back.
class Perfil {
  const Perfil({this.deslocamento, this.evitar = const {}, this.evitarSemInformacao = false});

  final Deslocamento? deslocamento;
  final Set<Obstaculo> evitar;

  /// Avisa no resumo do caminho quantos trechos estão desatualizados ou sem informação.
  final bool evitarSemInformacao;

  bool get vazio => evitar.isEmpty && !evitarSemInformacao;
}
