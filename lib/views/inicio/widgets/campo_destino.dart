import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../controllers/inicio_controller.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/estado_carga.dart';
import '../../../core/utils/formatters.dart';
import '../../../models/models.dart';
import '../../shared/widgets/titulo_secao.dart';

/// Campo branco do cabeçalho com o destino escolhido e, embaixo, a origem.
/// Os destinos são fixos no banco, então tocar abre a lista em vez de busca livre.
class CampoDestino extends StatelessWidget {
  const CampoDestino({super.key});

  Future<void> _escolher(BuildContext context, InicioController c) async {
    final l10n = Formatters.of(context).l10n;
    final escolhido = await showModalBottomSheet<Destino>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.only(bottom: 16),
          children: [
            TituloSecao(l10n.inicioTitulo, padding: const EdgeInsets.fromLTRB(16, 0, 16, 8)),
            for (final d in c.destinos)
              ListTile(
                leading: const Icon(Icons.place_outlined),
                title: Text(d.destino),
                subtitle: Text(l10n.inicioSaindoDe(d.origem)),
                selected: d == c.escolhido,
                trailing: d == c.escolhido ? const Icon(Icons.check) : null,
                onTap: () => Navigator.of(ctx).pop(d),
              ),
          ],
        ),
      ),
    );
    if (escolhido != null) c.escolher(escolhido);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<InicioController>();
    final l10n = Formatters.of(context).l10n;
    final tema = Theme.of(context);
    final escolhido = c.escolhido;
    final pronto = c.estado == EstadoCarga.pronto;
    final podeTrocar = pronto && c.destinos.isNotEmpty;

    final texto = switch (c.estado) {
      EstadoCarga.carregando => l10n.inicioCarregando,
      EstadoCarga.pronto when c.destinos.isEmpty => l10n.inicioNenhumCaminho,
      _ when escolhido != null && pronto => escolhido.destino,
      _ => l10n.inicioEscolhaDestino,
    };
    final temValor = pronto && escolhido != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          button: podeTrocar,
          label: pronto && escolhido != null ? l10n.inicioDestinoSemantica(escolhido.destino) : texto,
          onTap: podeTrocar ? () => _escolher(context, c) : null,
          excludeSemantics: true,
          child: Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: podeTrocar ? () => _escolher(context, c) : null,
              child: SizedBox(
                height: 56,
                child: Row(
                  children: [
                    const SizedBox(width: 14),
                    Icon(Icons.search, color: tema.colorScheme.onSurfaceVariant),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        texto,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: tema.textTheme.bodyLarge?.copyWith(
                          color: temValor
                              ? tema.colorScheme.onSurface
                              : tema.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    if (c.estado == EstadoCarga.carregando)
                      const Padding(
                        padding: EdgeInsets.only(right: 14),
                        child: SizedBox.square(
                            dimension: 20, child: CircularProgressIndicator(strokeWidth: 2)),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (pronto && escolhido != null)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(
              l10n.inicioSaindoDe(escolhido.origem),
              style: tema.textTheme.bodyMedium?.copyWith(color: AppTheme.textoSobreAzul),
            ),
          ),
      ],
    );
  }
}
