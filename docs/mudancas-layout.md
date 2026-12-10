# Novo layout das 3 telas (branch `feat/flutter-run`, 09/12/2026)

O app passou a seguir o layout aprovado para as telas Início, Percurso e Registrar: cabeçalho azul com
linha amarela, botão principal fixo no rodapé e status sempre com ícone + texto.

**O contrato da API não mudou.** Nenhum endpoint, parâmetro ou campo novo. As pendências do back
continuam as mesmas (`GET /api/destinos` com `origem` + `destino`, e Swagger).

Estado: `flutter analyze` sem avisos, 26 testes passando. Conferido no emulador Android, no modo mock.

---

## 1. O que mudou em cada tela

### Tela 1: Início ("Para onde você vai?")
- Campo branco no cabeçalho com o destino escolhido e "Saindo de: {origem}" embaixo. Tocar abre a lista
  de destinos (os pares são fixos no banco, então não é busca livre).
- **Novo:** "Eu me desloco de" (Cadeira de rodas, Andador ou muletas, Carrinho de bebê). Escolha única.
- "Quero evitar" virou chips: Degraus, Bloqueios, Falta de rampa, Piso irregular e o **novo**
  "Trechos sem informação".
- Botão fixo "Ver condições do caminho".

### Tela 2: Percurso
- Título "{origem} → {destino}" e subtítulo com o perfil, ex.:
  "Cadeira de rodas · evitar degraus, bloqueios e trechos sem informação".
- As abas viraram **cartões lado a lado**: nome do caminho, distância e "1 barreira" (em vermelho) ou
  "sem barreiras".
- O mapa ganhou o símbolo do status em cada trecho (✓, relógio, ?, bloqueio) e marcadores de origem
  (preto) e destino (azul) com o nome.
- A lista de trechos ficou compacta, ex.: "Acessível · visto em 02/12" e
  "Desatualizado · último registro em 12/09". O link "Histórico" aparece nos desatualizados.
- Rodapé com um botão só, "Registrar o que encontrei": pergunta em qual trecho e abre o Registrar.

### Tela 3: Registrar ("O que você encontrou?")
- Cartão na cor do status com o nome do trecho, a situação
  ("Desatualizado: último registro há cerca de 3 meses") e o histórico completo.
- **O formulário já vem preenchido com o último registro** ("Mude só o que estiver diferente").
  Trecho sem registro continua começando vazio e exigindo as quatro respostas.
- Perguntas Sim/Não em linha (rampa, bloqueado, degrau) e piso em largura total.
- Aviso de privacidade com cadeado e botão fixo "Enviar observação".

---

## 2. Decisões tomadas (combinadas com o Gui)

| Item do layout | Como ficou | Por quê |
|---|---|---|
| "Trechos sem informação" em "Quero evitar" | Só no app. Não vai para a API e não muda status. Faz o cartão do caminho avisar "N sem confirmação". | O `evitar` da API só aceita os 4 obstáculos. |
| "Seguir por este caminho" | **Retirado.** "Registrar o que encontrei" virou o botão principal do rodapé. | A integração com o Google Maps chegou a ser feita, mas não ficou boa. |
| "Eu me desloco de" | Só rótulo, salvo no aparelho. Aparece no subtítulo do Percurso. Não marca nada sozinho. | O perfil continua começando vazio. |

Outros comportamentos novos:
- O Percurso **abre no caminho com menos barreiras**, usando as contagens do `resumo` que o back devolve
  (em empate, a ordem da API). Depois de recarregar, mantém o caminho que a pessoa escolheu.
- Datas com 60 dias ou mais aparecem como "há cerca de N meses".
- O app continua **sem calcular status**: tudo vem do back (ou do mock).

Diferenças conscientes em relação ao mockup:
- Os nomes dos caminhos vêm da API ("Caminho mais curto", "Pela Rua das Flores").
- O mapa é o OpenStreetMap real, não o desenho esquemático. As duas rotas continuam quase sobrepostas
  (problema conhecido do seed).
- Foi mantido um botão de atualizar no topo do Percurso.
- O rótulo "Detalhes (opcional)" fica na borda do campo, para o TalkBack ler junto com o campo.

---

## 3. Bug corrigido

**Tocar num trecho não abria o Registrar.** O problema já existia antes desta mudança. O
`onGenerateRoute` devolvia `MaterialPageRoute<dynamic>`, mas o Percurso chama `pushNamed<bool>` (o
Registrar devolve `true` quando a observação foi enviada). O cast falhava e a navegação não acontecia.

Correção em `lib/core/routes/app_routes.dart`: a rota do Registrar agora é `MaterialPageRoute<bool>`.
Um teste novo cobre o fluxo completo da demo: abrir o trecho desatualizado, enviar e ver o status virar
Acessível.

---

## 4. Arquivos

### Novos
| Arquivo | Para quê |
|---|---|
| `lib/models/perfil.dart` | `Perfil` (deslocamento, evitar, evitarSemInformacao) e enum `Deslocamento` |
| `lib/views/inicio/widgets/campo_destino.dart` | Campo de destino do cabeçalho + lista de destinos |
| `lib/views/percurso/widgets/opcoes_caminho.dart` | Cartões para comparar caminhos |
| `lib/views/percurso/widgets/linha_trecho.dart` | Linha da lista de trechos |
| `lib/views/registrar/widgets/cartao_historico.dart` | Cartão de status + histórico |
| `lib/views/shared/widgets/cabecalho.dart` | Faixa azul com linha amarela (usada nas 3 telas) |
| `lib/views/shared/widgets/rodape.dart` | Área fixa do botão principal |
| `lib/views/shared/widgets/chip_opcao.dart` | Chip de opção no estilo do layout |
| `lib/views/shared/widgets/marca_status.dart` | Círculo com o símbolo do status (lista e mapa) |

### Removidos (substituídos pelos novos)
`cartao_trecho.dart`, `resumo_rota.dart`, `historico_lista.dart`, `numero_trecho.dart`, `selo_status.dart`.

### Alterados (principais)
| Arquivo | Mudança |
|---|---|
| `controllers/inicio_controller.dart` | Deslocamento, "sem informação" e `perfil` |
| `controllers/percurso_controller.dart` | Recebe `Perfil`; seleção de caminho |
| `controllers/registrar_controller.dart` | Pré-preenche com o último registro; `preenchidoComUltimo` |
| `services/storage/perfil_service.dart` | Salva deslocamento e "sem informação" |
| `models/rota.dart` | `Resumo.semConfirmacao` (desatualizados + sem informação, pelas contagens do back) |
| `core/routes/app_routes.dart` | `PercursoArgs` com `Perfil`; correção do tipo da rota |
| `core/theme/app_theme.dart` | Cores do layout (azul, amarelo, azul-claro) e estilo dos botões |
| `core/utils/formatters.dart` | Datas curtas, meses, lista "a, b e c", resumo do histórico |
| `l10n/app_pt.arb` | Textos novos; textos que ficaram sem uso foram removidos |
| `views/*` | As 3 telas reescritas com o layout novo |
| `README.md` | Seção "Perfil no aparelho" e acessibilidade |

---

## 5. Dependências e Android

Nenhuma dependência nova, e o `AndroidManifest.xml` não mudou. O `url_launcher` e o `<queries>` que
o Google Maps usava saíram junto com ele.

---

## 6. Acessibilidade

- O TalkBack lê cada trecho como uma frase:
  "Escadaria da Rua Sete. Barreira. degrau, sem rampa. visto em 07/12".
- Os cartões de caminho são lidos com nome, distância, barreiras e trechos sem confirmação, e
  anunciam qual está selecionado.
- O título "A → B" é lido como "De A para B" (sem "seta").
- O chip marcado fica com borda grossa e texto em negrito, não só com outra cor.
- Os testes verificam alvo de toque (48 dp), rótulo e contraste nas três telas.

---

## 7. Testes

26 testes (eram 19). Novos ou ampliados:
- Perfil salvo no aparelho (deslocamento, evitar, "sem informação").
- Percurso abre no caminho sem barreira e mantém a escolha ao recarregar.
- Registrar pré-preenchido e Registrar vazio exigindo as quatro respostas.
- Tela Percurso (antes não tinha teste de tela) e o fluxo completo da demo.

Detalhe de teste: o `flutter_map` 8 guarda tiles em cache e pede a pasta ao `path_provider`, que não
existe no ambiente de teste. `test/views/views_test.dart` simula esse canal apontando para uma pasta
temporária. No app o cache fica ligado, o que ajuda na demo se o Wi-Fi oscilar.

---

## 8. Roteiro rápido para conferir (modo mock)

1. `flutter run` (aparece a faixa **MOCK**).
2. Início: marcar "Cadeira de rodas", "Degraus", "Falta de rampa" e "Trechos sem informação" →
   "Ver condições do caminho".
3. Percurso: abre em "Pela Rua das Flores" (sem barreiras, 2 sem confirmação). Tocar em
   "Caminho mais curto" mostra a Escadaria como Barreira.
4. Voltar para "Pela Rua das Flores" → tocar em "Rampa da Rua das Flores" (Desatualizado).
5. Registrar: o formulário já vem preenchido → "Enviar observação".
6. De volta ao Percurso: a Rampa aparece como **Acessível** e o cartão passa a "1 sem confirmação".

---

## 9. Pendências

- **Nada foi commitado ainda.** O `pubspec.lock` e os arquivos do Gradle (`gradle.properties`,
  `gradle-wrapper.properties`, `settings.gradle`) já estavam modificados pela migração para o
  Flutter 3.47.6 e podem ir no mesmo commit.
- O build avisa que o suporte às versões atuais do Gradle (8.14), do AGP (8.11.1) e do Kotlin (2.2.21)
  vai ser removido em breve. Não foi mexido.
- Integração com a API real da tela Início continua dependendo do back mudar `GET /api/destinos`.
