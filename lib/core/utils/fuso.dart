// Datas no fuso do back (America/Sao_Paulo).
//
// O `observadoEm` já vem com -03:00, mas o celular (ou o emulador) pode estar em
// outro fuso. Datas na tela e "hoje", "ontem", "há N dias" usam o dia de São Paulo,
// o mesmo que o back usa para marcar DESATUALIZADO (contrato, nota 4). O Brasil
// não tem horário de verão desde 2019, então o deslocamento é fixo.

const fusoSaoPaulo = Duration(hours: -3);

/// O mesmo instante com ano, mês, dia e hora do relógio de São Paulo.
/// Volta marcado como UTC só para ninguém converter os campos de novo.
DateTime emSaoPaulo(DateTime d) => d.toUtc().add(fusoSaoPaulo);

/// Só a data em São Paulo (meia-noite), para contar dias sem errar perto da meia-noite.
DateTime diaEmSaoPaulo(DateTime d) {
  final sp = emSaoPaulo(d);
  return DateTime.utc(sp.year, sp.month, sp.day);
}
