import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../dados/smartway_api.dart';
import '../modelos/modelos.dart';
import '../ui/visual.dart';

/// Tela 3: nova observação de um trecho, com o histórico dele embaixo.
/// Ao registrar, volta para o percurso com `true` para recarregar os status.
class RegistrarTela extends StatefulWidget {
  const RegistrarTela({super.key, required this.trecho});

  final Trecho trecho;

  @override
  State<RegistrarTela> createState() => _RegistrarTelaState();
}

class _RegistrarTelaState extends State<RegistrarTela> {
  Future<List<Observacao>>? _historico;
  final _descricao = TextEditingController();

  Piso? _piso;
  bool? _temDegrau;
  bool? _temRampa;
  bool? _bloqueado;
  bool _enviando = false;
  bool _tentouEnviar = false;
  String? _erroGeral;
  String? _erroCampo;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _historico ??= AppScope.of(context).api.historico(widget.trecho.id);
  }

  @override
  void dispose() {
    _descricao.dispose();
    super.dispose();
  }

  bool get _completo =>
      _piso != null && _temDegrau != null && _temRampa != null && _bloqueado != null;

  Future<void> _enviar() async {
    setState(() {
      _tentouEnviar = true;
      _erroGeral = null;
      _erroCampo = null;
    });
    if (!_completo) {
      setState(() => _erroGeral = 'Responda as quatro perguntas antes de enviar.');
      return;
    }
    setState(() => _enviando = true);
    try {
      await AppScope.of(context).api.registrar(
            widget.trecho.id,
            NovaObservacao(
              piso: _piso!,
              temDegrau: _temDegrau!,
              temRampa: _temRampa!,
              bloqueado: _bloqueado!,
              descricao: _descricao.text,
            ),
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Observação registrada. Status atualizado.')),
      );
      Navigator.of(context).pop(true);
    } on ApiErro catch (e) {
      setState(() {
        _erroGeral = e.mensagem;
        _erroCampo = e.campo;
      });
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final t = widget.trecho;
    return Scaffold(
      appBar: AppBar(title: const Text('Registrar observação')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          Semantics(
            header: true,
            child: Text(t.nome, style: tema.textTheme.headlineSmall),
          ),
          const SizedBox(height: 8),
          Row(children: [
            SeloStatus(t.status),
            const SizedBox(width: 8),
            Text(formatarMetros(t.comprimentoM)),
          ]),
          const SizedBox(height: 16),
          Text(
            'Conte como o trecho está agora. A data é a de hoje e seu nome não é guardado.',
            style: tema.textTheme.bodyLarge,
          ),
          _Pergunta<Piso>(
            titulo: 'Como está o piso?',
            opcoes: [for (final p in Piso.values) (p, rotuloPiso(p))],
            valor: _piso,
            aoMudar: (v) => setState(() => _piso = v),
            faltando: _tentouEnviar && _piso == null,
            erroApi: _erroCampo == 'piso' ? _erroGeral : null,
          ),
          _Pergunta<bool>(
            titulo: 'Tem degrau ou escada?',
            opcoes: const [(true, 'Sim'), (false, 'Não')],
            valor: _temDegrau,
            aoMudar: (v) => setState(() => _temDegrau = v),
            faltando: _tentouEnviar && _temDegrau == null,
            erroApi: _erroCampo == 'temDegrau' ? _erroGeral : null,
          ),
          _Pergunta<bool>(
            titulo: 'Tem rampa de acesso?',
            opcoes: const [(true, 'Sim'), (false, 'Não')],
            valor: _temRampa,
            aoMudar: (v) => setState(() => _temRampa = v),
            faltando: _tentouEnviar && _temRampa == null,
            erroApi: _erroCampo == 'temRampa' ? _erroGeral : null,
          ),
          _Pergunta<bool>(
            titulo: 'Está bloqueado (obra, carro, objeto)?',
            opcoes: const [(true, 'Sim'), (false, 'Não')],
            valor: _bloqueado,
            aoMudar: (v) => setState(() => _bloqueado = v),
            faltando: _tentouEnviar && _bloqueado == null,
            erroApi: _erroCampo == 'bloqueado' ? _erroGeral : null,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _descricao,
            maxLength: 280,
            maxLines: 3,
            minLines: 2,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: 'Detalhes (opcional)',
              hintText: 'Ex.: rampa com buraco no meio',
              border: const OutlineInputBorder(),
              errorText: _erroCampo == 'descricao' ? _erroGeral : null,
            ),
          ),
          if (_erroGeral != null &&
              !{'piso', 'temDegrau', 'temRampa', 'bloqueado', 'descricao'}.contains(_erroCampo)) ...[
            const SizedBox(height: 8),
            Semantics(
              liveRegion: true,
              child: Row(children: [
                Icon(Icons.error_outline, color: tema.colorScheme.error),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(_erroGeral!, style: TextStyle(color: tema.colorScheme.error)),
                ),
              ]),
            ),
          ],
          const SizedBox(height: 16),
          FilledButton.icon(
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
            onPressed: _enviando ? null : _enviar,
            icon: _enviando
                ? const SizedBox.square(
                    dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.send),
            label: Text(_enviando ? 'Enviando...' : 'Enviar observação'),
          ),
          const SizedBox(height: 32),
          Semantics(
            header: true,
            child: Text('Histórico deste trecho', style: tema.textTheme.titleLarge),
          ),
          const SizedBox(height: 8),
          FutureBuilder<List<Observacao>>(
            future: _historico,
            builder: (context, snap) {
              if (snap.connectionState != ConnectionState.done) {
                return const Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(
                    child: CircularProgressIndicator(semanticsLabel: 'Carregando histórico'),
                  ),
                );
              }
              if (snap.hasError) {
                return ErroComRetry(
                  mensagem: '${snap.error}',
                  aoTentar: () => setState(() =>
                      _historico = AppScope.of(context).api.historico(widget.trecho.id)),
                );
              }
              final lista = snap.data!;
              if (lista.isEmpty) {
                return const Text('Ninguém registrou este trecho ainda.');
              }
              return Column(
                children: [
                  for (final o in lista)
                    MergeSemantics(
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.event_note),
                        title: Text('${formatarData(o.observadoEm)} (${tempoDesde(o.observadoEm)})'),
                        subtitle: Text([
                          '${condicaoEmTexto(o)}.',
                          if (o.descricao != null) '"${o.descricao}"',
                        ].join('\n')),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Pergunta de escolha obrigatória. Começa sem resposta para ninguém enviar
/// "não tem rampa" sem querer.
class _Pergunta<T> extends StatelessWidget {
  const _Pergunta({
    required this.titulo,
    required this.opcoes,
    required this.valor,
    required this.aoMudar,
    required this.faltando,
    this.erroApi,
  });

  final String titulo;
  final List<(T, String)> opcoes;
  final T? valor;
  final ValueChanged<T?> aoMudar;
  final bool faltando;
  final String? erroApi;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final erro = erroApi ?? (faltando ? 'Escolha uma opção.' : null);
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(titulo, style: tema.textTheme.titleMedium),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<T>(
              style: SegmentedButton.styleFrom(minimumSize: const Size(0, 48)),
              emptySelectionAllowed: true,
              showSelectedIcon: true,
              segments: [
                for (final (v, rotulo) in opcoes)
                  ButtonSegment<T>(value: v, label: Text(rotulo)),
              ],
              selected: {if (valor != null) valor as T},
              onSelectionChanged: (s) => aoMudar(s.isEmpty ? null : s.first),
            ),
          ),
          if (erro != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Semantics(
                liveRegion: true,
                child: Row(children: [
                  Icon(Icons.error_outline, size: 18, color: tema.colorScheme.error),
                  const SizedBox(width: 6),
                  Flexible(child: Text(erro, style: TextStyle(color: tema.colorScheme.error))),
                ]),
              ),
            ),
        ],
      ),
    );
  }
}
