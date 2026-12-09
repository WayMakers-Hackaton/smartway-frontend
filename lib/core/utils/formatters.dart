import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../models/models.dart';

/// Formatação de datas, distâncias e condições no idioma do app.
class Formatters {
  Formatters(this.l10n, this.locale);

  factory Formatters.of(BuildContext context) => Formatters(
        AppLocalizations.of(context),
        Localizations.localeOf(context).toLanguageTag(),
      );

  final AppLocalizations l10n;
  final String locale;

  /// "07/12/2026 às 00:31"
  String dataHora(DateTime d) {
    final local = d.toLocal();
    return l10n.dataHora(
      DateFormat.yMd(locale).format(local),
      DateFormat.Hm(locale).format(local),
    );
  }

  /// "hoje", "ontem", "há 87 dias"
  String tempoDesde(DateTime d, {DateTime? agora}) {
    final hoje = DateUtils.dateOnly(agora ?? DateTime.now());
    final dias = hoje.difference(DateUtils.dateOnly(d.toLocal())).inDays;
    if (dias <= 0) return l10n.tempoHoje;
    if (dias == 1) return l10n.tempoOntem;
    return l10n.tempoDias(dias);
  }

  /// "07/12/2026 às 00:31 (há 2 dias)"
  String quando(DateTime d) => l10n.quandoComTempo(dataHora(d), tempoDesde(d));

  String distancia(int metros) => metros >= 1000
      ? l10n.quilometros(NumberFormat('0.0', locale).format(metros / 1000))
      : l10n.metros(metros);

  String obstaculo(Obstaculo o) => switch (o) {
        Obstaculo.degrau => l10n.obstaculoDegrau,
        Obstaculo.bloqueio => l10n.obstaculoBloqueio,
        Obstaculo.semRampa => l10n.obstaculoSemRampa,
        Obstaculo.pisoIrregular => l10n.obstaculoPisoIrregular,
      };

  String descricaoObstaculo(Obstaculo o) => switch (o) {
        Obstaculo.degrau => l10n.obstaculoDegrauDescricao,
        Obstaculo.bloqueio => l10n.obstaculoBloqueioDescricao,
        Obstaculo.semRampa => l10n.obstaculoSemRampaDescricao,
        Obstaculo.pisoIrregular => l10n.obstaculoPisoIrregularDescricao,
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
}
