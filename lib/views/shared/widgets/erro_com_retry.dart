import 'package:flutter/material.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../../services/api/api_erro.dart';

/// Texto do erro para a pessoa, no idioma do app.
String mensagemDeErro(AppLocalizations l10n, Object? erro) {
  if (erro is! ApiErro) return l10n.erroInesperado;
  return switch (erro.tipo) {
    TipoErroApi.api => erro.mensagem ?? l10n.erroInesperado,
    TipoErroApi.http => l10n.erroHttp(erro.statusCode ?? 0),
    TipoErroApi.timeout => l10n.erroTimeout,
    TipoErroApi.semConexao => l10n.erroSemConexao,
  };
}

/// Caixa de erro com botão de tentar de novo.
class ErroComRetry extends StatelessWidget {
  const ErroComRetry({super.key, required this.erro, required this.aoTentar});

  final Object? erro;
  final VoidCallback aoTentar;

  static bool _semRede(Object? erro) =>
      erro is ApiErro && (erro.tipo == TipoErroApi.semConexao || erro.tipo == TipoErroApi.timeout);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tema = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(_semRede(erro) ? Icons.wifi_off : Icons.error_outline,
                size: 48, color: tema.colorScheme.error),
            const SizedBox(height: 12),
            Text(mensagemDeErro(l10n, erro),
                textAlign: TextAlign.center, style: tema.textTheme.bodyLarge),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: aoTentar,
              icon: const Icon(Icons.refresh),
              label: Text(l10n.tentarDeNovo),
            ),
          ],
        ),
      ),
    );
  }
}
