import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/percurso_controller.dart';
import '../../core/routes/app_routes.dart';
import '../../core/utils/estado_carga.dart';
import '../../core/utils/formatters.dart';
import '../../models/models.dart';
import '../shared/widgets/cabecalho.dart';
import '../shared/widgets/carregando.dart';
import '../shared/widgets/erro_com_retry.dart';
import '../shared/widgets/marca_status.dart';
import '../shared/widgets/rodape.dart';
import '../shared/widgets/titulo_secao.dart';
import 'widgets/linha_trecho.dart';
import 'widgets/mapa_rota.dart';
import 'widgets/opcoes_caminho.dart';

/// Tela 2: compara os caminhos, mostra o mapa e cada trecho com o seu status.
class PercursoView extends StatelessWidget {
  const PercursoView({super.key});

  /// "Cadeira de rodas · evitar degraus e bloqueios"
  static String _subtitulo(Formatters f, Perfil p) {
    final lista = f.evitarLista(p);
    return Formatters.maiuscula([
      if (p.deslocamento != null) f.deslocamento(p.deslocamento!),
      lista.isEmpty ? f.l10n.percursoNadaAEvitar : f.l10n.percursoEvitar(lista),
    ].join(' · '));
  }

  /// Abre o Registrar; se a pessoa enviou, recarrega para ver o status novo.
  static Future<void> abrirTrecho(BuildContext context, Trecho trecho) async {
    final c = context.read<PercursoController>();
    final messenger = ScaffoldMessenger.of(context);
    final mensagem = Formatters.of(context).l10n.observacaoRegistrada;
    final registrou = await Navigator.of(context).pushNamed<bool>(
      AppRoutes.registrar,
      arguments: trecho,
    );
    if (registrou == true) {
      messenger.showSnackBar(SnackBar(content: Text(mensagem)));
      await c.carregar();
    }
  }

  Future<void> _escolherTrecho(BuildContext context, Rota rota) async {
    final l10n = Formatters.of(context).l10n;
    final f = Formatters.of(context);
    final trecho = await showModalBottomSheet<Trecho>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.only(bottom: 16),
          children: [
            TituloSecao(l10n.percursoQualTrecho, padding: const EdgeInsets.fromLTRB(16, 0, 16, 8)),
            for (final t in rota.trechos)
              ListTile(
                leading: MarcaStatus(t.status),
                title: Text(t.nome),
                subtitle: Text(f.status(t.status)),
                onTap: () => Navigator.of(ctx).pop(t),
              ),
          ],
        ),
      ),
    );
    if (trecho != null && context.mounted) await abrirTrecho(context, trecho);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<PercursoController>();
    final f = Formatters.of(context);
    final l10n = f.l10n;
    final rota = c.rota;
    // Na recarga (depois de registrar) a tela antiga continua à vista, com o rodapé.
    final temRota = c.estado != EstadoCarga.erro && rota != null;

    return Scaffold(
      body: Column(
        children: [
          Cabecalho(
            titulo: l10n.percursoTitulo(c.destino.origem, c.destino.destino),
            tituloSemantica: l10n.percursoTituloSemantica(c.destino.origem, c.destino.destino),
            subtitulo: _subtitulo(f, c.perfil),
            voltar: true,
            acoes: [
              IconButton(
                tooltip: l10n.atualizar,
                onPressed: c.estado == EstadoCarga.carregando ? null : c.carregar,
                color: Colors.white,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          Expanded(
            child: switch (c.estado) {
              EstadoCarga.carregando when c.rotas.isEmpty => Carregando(l10n.percursoCarregando),
              EstadoCarga.erro => ErroComRetry(erro: c.erro, aoTentar: c.carregar),
              _ when rota == null => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(l10n.percursoNenhumCaminho, textAlign: TextAlign.center),
                  ),
                ),
              _ => _Conteudo(rota: rota),
            },
          ),
          if (temRota)
            Rodape(children: [
              FilledButton(
                onPressed: () => _escolherTrecho(context, rota),
                child: Text(l10n.percursoRegistrar),
              ),
            ]),
        ],
      ),
    );
  }
}

class _Conteudo extends StatelessWidget {
  const _Conteudo({required this.rota});

  final Rota rota;

  @override
  Widget build(BuildContext context) {
    final c = context.watch<PercursoController>();
    final tema = Theme.of(context);
    final l10n = Formatters.of(context).l10n;

    return ListView(
      padding: const EdgeInsets.only(bottom: 8),
      children: [
        const OpcoesCaminho(),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              height: 220,
              child: MapaRota(key: ValueKey(rota.id), rota: rota),
            ),
          ),
        ),
        if (c.perfil.evitar.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline, size: 20, color: tema.colorScheme.onSurfaceVariant),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(l10n.percursoPerfilVazio, style: tema.textTheme.bodyMedium),
                ),
              ],
            ),
          ),
        const SizedBox(height: 8),
        for (final (i, t) in rota.trechos.indexed) ...[
          if (i > 0) const Divider(height: 1, indent: 60, endIndent: 16),
          LinhaTrecho(trecho: t, aoAbrir: () => PercursoView.abrirTrecho(context, t)),
        ],
      ],
    );
  }
}
