import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../modelos/modelos.dart';

/// Como cada status aparece. Sempre ícone + texto, nunca só a cor.
/// Cores com contraste >= 4.5:1 sobre branco (WCAG AA para texto).
class StatusVisual {
  const StatusVisual(this.rotulo, this.icone, this.cor, this.explicacao);

  final String rotulo;
  final IconData icone;
  final Color cor;
  final String explicacao;

  static StatusVisual de(Status status) => switch (status) {
        Status.acessivel => const StatusVisual('Acessível', Icons.check_circle,
            Color(0xFF1E6B26), 'Visto recentemente e sem nada do que você evita.'),
        Status.barreira => const StatusVisual('Barreira', Icons.block,
            Color(0xFFB3261E), 'Tem algo que você pediu para evitar.'),
        Status.desatualizado => const StatusVisual('Desatualizado', Icons.history,
            Color(0xFF8A5100), 'A última informação tem mais de 60 dias.'),
        Status.semInformacao => const StatusVisual('Sem informação',
            Icons.help_outline, Color(0xFF4A4F57), 'Ninguém registrou este trecho ainda.'),
      };
}

String rotuloObstaculo(Obstaculo o) => switch (o) {
      Obstaculo.degrau => 'Degrau',
      Obstaculo.bloqueio => 'Bloqueio',
      Obstaculo.semRampa => 'Sem rampa',
      Obstaculo.pisoIrregular => 'Piso irregular',
    };

String descricaoObstaculo(Obstaculo o) => switch (o) {
      Obstaculo.degrau => 'Escada ou degrau no caminho',
      Obstaculo.bloqueio => 'Obra, carro ou objeto bloqueando',
      Obstaculo.semRampa => 'Falta rampa de acesso',
      Obstaculo.pisoIrregular => 'Piso irregular ou sem calçada',
    };

IconData iconeObstaculo(Obstaculo o) => switch (o) {
      Obstaculo.degrau => Icons.stairs,
      Obstaculo.bloqueio => Icons.do_not_disturb_on,
      Obstaculo.semRampa => Icons.accessible_forward,
      Obstaculo.pisoIrregular => Icons.terrain,
    };

String rotuloPiso(Piso p) => switch (p) {
      Piso.regular => 'Regular',
      Piso.irregular => 'Irregular',
      Piso.semCalcada => 'Sem calçada',
    };

final _data = DateFormat('dd/MM/yyyy');
final _hora = DateFormat('HH:mm');

/// "07/12/2026 às 00:31"
String formatarData(DateTime d) {
  final local = d.toLocal();
  return '${_data.format(local)} às ${_hora.format(local)}';
}

/// "hoje", "ontem", "há 87 dias"
String tempoDesde(DateTime d, {DateTime? agora}) {
  final hoje = DateUtils.dateOnly(agora ?? DateTime.now());
  final dia = DateUtils.dateOnly(d.toLocal());
  final dias = hoje.difference(dia).inDays;
  if (dias <= 0) return 'hoje';
  if (dias == 1) return 'ontem';
  return 'há $dias dias';
}

String formatarMetros(int metros) =>
    metros >= 1000 ? '${(metros / 1000).toStringAsFixed(1).replaceAll('.', ',')} km' : '$metros m';

/// Resumo em texto da condição registrada, para tela e leitor de tela.
String condicaoEmTexto(Observacao o) => [
      'Piso ${rotuloPiso(o.piso).toLowerCase()}',
      o.temDegrau ? 'tem degrau' : 'sem degrau',
      o.temRampa ? 'tem rampa' : 'sem rampa',
      o.bloqueado ? 'bloqueado' : 'livre',
    ].join(', ');

/// Selo de status: ícone + texto sobre fundo claro da mesma cor.
class SeloStatus extends StatelessWidget {
  const SeloStatus(this.status, {super.key, this.compacto = false});

  final Status status;
  final bool compacto;

  @override
  Widget build(BuildContext context) {
    final v = StatusVisual.de(status);
    return Semantics(
      label: 'Status: ${v.rotulo}',
      excludeSemantics: true,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: compacto ? 8 : 10, vertical: 4),
        decoration: BoxDecoration(
          color: Color.alphaBlend(v.cor.withAlpha(26), Colors.white),
          border: Border.all(color: v.cor, width: 1.5),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(v.icone, color: v.cor, size: 18),
            const SizedBox(width: 4),
            Text(v.rotulo,
                style: TextStyle(color: v.cor, fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}

/// Caixa de erro com botão de tentar de novo.
class ErroComRetry extends StatelessWidget {
  const ErroComRetry({super.key, required this.mensagem, required this.aoTentar});

  final String mensagem;
  final VoidCallback aoTentar;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.wifi_off, size: 48, color: Theme.of(context).colorScheme.error),
            const SizedBox(height: 12),
            Text(mensagem, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: aoTentar,
              icon: const Icon(Icons.refresh),
              label: const Text('Tentar de novo'),
            ),
          ],
        ),
      ),
    );
  }
}
