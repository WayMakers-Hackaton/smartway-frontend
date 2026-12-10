import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/registrar_controller.dart';
import '../../core/utils/formatters.dart';
import '../../models/models.dart';
import '../shared/widgets/cabecalho.dart';
import '../shared/widgets/erro_com_retry.dart';
import '../shared/widgets/rodape.dart';
import 'widgets/cartao_historico.dart';
import 'widgets/pergunta_escolha.dart';

/// Tela 3: nova observação de um trecho, com o histórico dele em cima.
/// Ao registrar, volta para o percurso com `true` para recarregar os status.
class RegistrarView extends StatefulWidget {
  const RegistrarView({super.key});

  @override
  State<RegistrarView> createState() => _RegistrarViewState();
}

class _RegistrarViewState extends State<RegistrarView> {
  final _descricao = TextEditingController();

  static const _camposDoFormulario = {'piso', 'temDegrau', 'temRampa', 'bloqueado', 'descricao'};

  @override
  void dispose() {
    _descricao.dispose();
    super.dispose();
  }

  Future<void> _enviar(RegistrarController c) async {
    final ok = await c.enviar(_descricao.text);
    if (ok && mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<RegistrarController>();
    final f = Formatters.of(context);
    final l10n = f.l10n;
    final tema = Theme.of(context);
    final secundario = tema.colorScheme.onSurfaceVariant;
    final erroApi = c.erroEnvio == null ? null : mensagemDeErro(l10n, c.erroEnvio);
    String? erroDo(String campo) => c.campoComErro == campo ? erroApi : null;
    final erroGeral = !c.completo && c.tentouEnviar
        ? l10n.respondaTodas
        : (erroApi != null && !_camposDoFormulario.contains(c.campoComErro) ? erroApi : null);
    final simNao = [(true, l10n.sim), (false, l10n.nao)];

    return Scaffold(
      body: Column(
        children: [
          Cabecalho(titulo: l10n.registrarTitulo, voltar: true),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: [
                const CartaoHistorico(),
                const SizedBox(height: 16),
                Text(
                  c.preenchidoComUltimo ? l10n.registrarJaPreenchido : l10n.registrarInstrucao,
                  style: tema.textTheme.bodyMedium?.copyWith(color: secundario),
                ),
                PerguntaEscolha<bool>(
                  titulo: l10n.perguntaRampa,
                  opcoes: simNao,
                  valor: c.temRampa,
                  aoMudar: c.definirRampa,
                  faltando: c.tentouEnviar && c.temRampa == null,
                  erroApi: erroDo('temRampa'),
                  emLinha: true,
                ),
                PerguntaEscolha<bool>(
                  titulo: l10n.perguntaBloqueio,
                  opcoes: simNao,
                  valor: c.bloqueado,
                  aoMudar: c.definirBloqueado,
                  faltando: c.tentouEnviar && c.bloqueado == null,
                  erroApi: erroDo('bloqueado'),
                  emLinha: true,
                ),
                PerguntaEscolha<bool>(
                  titulo: l10n.perguntaDegrau,
                  opcoes: simNao,
                  valor: c.temDegrau,
                  aoMudar: c.definirDegrau,
                  faltando: c.tentouEnviar && c.temDegrau == null,
                  erroApi: erroDo('temDegrau'),
                  emLinha: true,
                ),
                PerguntaEscolha<Piso>(
                  titulo: l10n.perguntaPiso,
                  opcoes: [for (final p in Piso.values) (p, f.piso(p))],
                  valor: c.piso,
                  aoMudar: c.definirPiso,
                  faltando: c.tentouEnviar && c.piso == null,
                  erroApi: erroDo('piso'),
                ),
                const SizedBox(height: 24),
                TextField(
                  controller: _descricao,
                  maxLength: 280,
                  maxLines: 3,
                  minLines: 2,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    labelText: l10n.detalhesRotulo,
                    hintText: l10n.detalhesDica,
                    floatingLabelBehavior: FloatingLabelBehavior.always,
                    alignLabelWithHint: true,
                    errorText: erroDo('descricao'),
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.lock_outline, size: 18, color: secundario),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.registrarPrivacidade,
                        style: tema.textTheme.bodySmall?.copyWith(color: secundario),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Rodape(children: [
            if (erroGeral != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Semantics(
                  liveRegion: true,
                  child: Row(children: [
                    Icon(Icons.error_outline, color: tema.colorScheme.error),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(erroGeral, style: TextStyle(color: tema.colorScheme.error)),
                    ),
                  ]),
                ),
              ),
            FilledButton(
              onPressed: c.enviando ? null : () => _enviar(c),
              child: c.enviando
                  ? Row(mainAxisSize: MainAxisSize.min, children: [
                      const SizedBox.square(
                          dimension: 20, child: CircularProgressIndicator(strokeWidth: 2)),
                      const SizedBox(width: 12),
                      Text(l10n.enviando),
                    ])
                  : Text(l10n.enviarObservacao),
            ),
          ]),
        ],
      ),
    );
  }
}
