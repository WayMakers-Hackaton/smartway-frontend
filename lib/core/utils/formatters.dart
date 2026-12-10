import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../models/models.dart';
import 'fuso.dart';

/// Formatação de datas, distâncias e condições no idioma do app.
class Formatters {
  Formatters(this.l10n, this.locale);

  factory Formatters.of(BuildContext context) => Formatters(
        AppLocalizations.of(context),
        Localizations.localeOf(context).toLanguageTag(),
      );

  final AppLocalizations l10n;
  final String locale;

  /// "07/12/2026 às 00:31" (lido pelo TalkBack). Datas sempre no fuso de São Paulo.
  String dataHora(DateTime d) {
    final sp = emSaoPaulo(d);
    return l10n.dataHora(DateFormat.yMd(locale).format(sp), DateFormat.Hm(locale).format(sp));
  }

  /// "12/09/2026 · 14:20" (linha do histórico)
  String dataHoraCurta(DateTime d) {
    final sp = emSaoPaulo(d);
    return l10n.dataHoraCurta(DateFormat.yMd(locale).format(sp), DateFormat.Hm(locale).format(sp));
  }

  /// "07/12/2026"
  String data(DateTime d) => DateFormat.yMd(locale).format(emSaoPaulo(d));

  /// "07/12"
  String diaMes(DateTime d) => DateFormat('dd/MM', locale).format(emSaoPaulo(d));

  /// "hoje", "ontem", "há 12 dias", "há cerca de 3 meses", contando dias em São Paulo.
  ///
  /// Até 60 dias fica em dias: o back só marca DESATUALIZADO a partir de 61, e um
  /// trecho Acessível "há cerca de 2 meses" pareceria velho (contrato, nota 3).
  String tempoDesde(DateTime d, {DateTime? agora}) {
    final dias = diaEmSaoPaulo(agora ?? DateTime.now()).difference(diaEmSaoPaulo(d)).inDays;
    if (dias <= 0) return l10n.tempoHoje;
    if (dias == 1) return l10n.tempoOntem;
    if (dias <= 60) return l10n.tempoDias(dias);
    return l10n.tempoMeses((dias / 30).round());
  }

  String distancia(int metros) => metros >= 1000
      ? l10n.quilometros(NumberFormat('0.0', locale).format(metros / 1000))
      : l10n.metros(metros);

  String obstaculo(Obstaculo o) => switch (o) {
        Obstaculo.degrau => l10n.obstaculoDegrau,
        Obstaculo.bloqueio => l10n.obstaculoBloqueio,
        Obstaculo.semRampa => l10n.obstaculoSemRampa,
        Obstaculo.pisoIrregular => l10n.obstaculoPisoIrregular,
      };

  /// "degrau, sem rampa". O back usa PISO_IRREGULAR também para sem calçada
  /// (contrato, nota 2); o piso da última observação diz qual dos dois escrever.
  String motivos(Trecho t) => [
        for (final m in t.motivos)
          m == Obstaculo.pisoIrregular && t.ultimaObservacao?.piso == Piso.semCalcada
              ? l10n.pisoSemCalcada
              : obstaculo(m),
      ].join(', ').toLowerCase();

  /// Rótulo do chip em "Quero evitar".
  String evitar(Obstaculo o) => switch (o) {
        Obstaculo.degrau => l10n.evitarDegraus,
        Obstaculo.bloqueio => l10n.evitarBloqueios,
        Obstaculo.semRampa => l10n.evitarFaltaDeRampa,
        Obstaculo.pisoIrregular => l10n.evitarPisoIrregular,
      };

  /// "degraus, bloqueios e trechos sem informação" (vazio se nada marcado).
  String evitarLista(Perfil p) => juntar([
        for (final o in Obstaculo.values)
          if (p.evitar.contains(o)) evitar(o).toLowerCase(),
        if (p.evitarSemInformacao) l10n.evitarSemInformacao.toLowerCase(),
      ]);

  String deslocamento(Deslocamento d) => switch (d) {
        Deslocamento.cadeiraDeRodas => l10n.deslocamentoCadeiraDeRodas,
        Deslocamento.andadorOuMuletas => l10n.deslocamentoAndadorOuMuletas,
        Deslocamento.carrinhoDeBebe => l10n.deslocamentoCarrinhoDeBebe,
      };

  String piso(Piso p) => switch (p) {
        Piso.regular => l10n.pisoRegular,
        Piso.irregular => l10n.pisoIrregular,
        Piso.semCalcada => l10n.pisoSemCalcada,
      };

  String status(Status s) => switch (s) {
        Status.acessivel => l10n.statusAcessivel,
        Status.barreira => l10n.statusBarreira,
        Status.desatualizado => l10n.statusDesatualizado,
        Status.semInformacao => l10n.statusSemInformacao,
      };

  /// "piso regular, sem degrau, tem rampa, livre"
  String condicao(Observacao o) => [
        l10n.condicaoPiso(piso(o.piso).toLowerCase()),
        o.temDegrau ? l10n.condicaoComDegrau : l10n.condicaoSemDegrau,
        o.temRampa ? l10n.condicaoComRampa : l10n.condicaoSemRampa,
        o.bloqueado ? l10n.condicaoBloqueado : l10n.condicaoLivre,
      ].join(', ');

  /// Só o que atrapalha, para o histórico: "Tem degrau, sem rampa" ou "Sem obstáculos".
  String problemas(Observacao o) {
    final lista = [
      if (o.bloqueado) l10n.condicaoBloqueado,
      if (o.temDegrau) l10n.condicaoComDegrau,
      if (!o.temRampa) l10n.condicaoSemRampa,
      if (o.piso == Piso.irregular) l10n.condicaoPiso(l10n.pisoIrregular.toLowerCase()),
      if (o.piso == Piso.semCalcada) l10n.pisoSemCalcada.toLowerCase(),
    ];
    return lista.isEmpty ? l10n.historicoSemObstaculos : maiuscula(lista.join(', '));
  }

  /// "a, b e c"
  String juntar(List<String> itens) => itens.length < 2
      ? itens.join()
      : l10n.listaE(itens.sublist(0, itens.length - 1).join(', '), itens.last);

  static String maiuscula(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}
