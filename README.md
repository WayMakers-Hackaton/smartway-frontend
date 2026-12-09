# SmartWay (Flutter, Android)

App do SmartWay para o hackathon Devs2Blu (Desafio 3: acessibilidade nos trajetos urbanos).
Mostra, antes de sair de casa, se cada trecho de um caminho serve para quem tem mobilidade reduzida.

- **Flutter 3.47.6** (Dart 3.13.5). Mesma versão do `Dockerfile` e do CI. Se mudar, mude nos três.
- Só **APK Android** (sem Flutter Web).
- `pubspec.lock` é commitado para o build ser reproduzível.

## Organização (MVC + Provider)

Seguindo a apostila do curso: camadas separadas e estado com **Provider + ChangeNotifier**.

```
lib/
  main.dart                  # providers globais (API e perfil) e runApp
  app.dart                   # MaterialApp: tema, i18n, rotas
  core/
    config/app_config.dart   # API_URL e USE_MOCK (--dart-define)
    routes/app_routes.dart   # rotas nomeadas; cada tela recebe seu controller
    theme/app_theme.dart     # tema e cores de status (WCAG AA)
    utils/                   # formatters (datas, distâncias, textos) e estado de carga
  l10n/
    app_pt.arb               # todos os textos do app (pt-BR)
    generated/               # gerado por `flutter gen-l10n`
  models/                    # Model: dados do contrato da API (fromJson/toJson)
  services/
    api/                     # cliente HTTP, ApiErro e o mock (servidor falso)
    storage/                 # perfil no aparelho (shared_preferences)
  controllers/               # Controller: um ChangeNotifier por tela
  views/                     # View: telas e widgets, só desenham e chamam o controller
    inicio/  percurso/  registrar/  shared/
test/                        # mesma divisão: models, services, controllers, views, core
```

Regras:
- A **view** não chama a API nem o `shared_preferences`; ela lê o controller (`context.watch`) e chama métodos dele.
- O **controller** não importa nada de UI (só `foundation`) e não monta texto para a tela.
- O **service** não sabe de tela nem de idioma: erros saem como `ApiErro` com um tipo, e a view traduz.
- O app nunca calcula status de trecho; só o back (e o mock, que imita o back).

| Tela | View | Controller |
|---|---|---|
| 1. Início | `views/inicio/inicio_view.dart` | `controllers/inicio_controller.dart` |
| 2. Percurso | `views/percurso/percurso_view.dart` | `controllers/percurso_controller.dart` |
| 3. Registrar | `views/registrar/registrar_view.dart` | `controllers/registrar_controller.dart` |

## Textos e idioma (i18n)

Todos os textos estão em `lib/l10n/app_pt.arb` (só pt-BR por enquanto). Para mudar um texto, edite o ARB
e rode `flutter gen-l10n` (o `flutter run`/`build` também gera). Outro idioma = novo `app_xx.arb`
e o locale em `supportedLocales` no `app.dart`. Datas e números usam o formato do locale.

## Mock × API real

O app usa o mesmo cliente HTTP (`lib/services/api/smartway_api_service.dart`) nos dois casos. No mock, o cliente
é trocado por um servidor falso em memória (`lib/services/api/mock/mock_backend.dart`) que imita o back
(`SmartWayController.java` + `data.sql`): mesmo JSON, mesmos códigos HTTP e mesmas mensagens de erro.

| Comando | Usa |
|---|---|
| `flutter run` | mock (sem `API_URL`) |
| `flutter run --dart-define=API_URL=http://10.0.2.2:8080/api` | API real, emulador Android (10.0.2.2 = localhost do PC) |
| `flutter run --dart-define=API_URL=http://192.168.0.10:8080/api` | API real, celular na mesma rede (IP do notebook) |
| `--dart-define=USE_MOCK=true` ou `false` | força um dos dois |

Com mock, o app mostra a faixa **MOCK** no canto. Como no H2 do back, os dados voltam ao seed quando o app reinicia.

O mock já devolve `GET /api/destinos` como `[{"origem": "...", "destino": "..."}]`, formato pedido ao back.

## Comandos

```bash
flutter pub get
flutter test
flutter build apk --release --dart-define=API_URL=http://192.168.0.10:8080/api
```

APK em `build/app/outputs/flutter-apk/app-release.apk` (assinatura debug, sem keystore).

### Build do APK com Docker

```bash
docker build --build-arg API_URL=http://192.168.0.10:8080/api --output type=local,dest=./saida .
# -> ./saida/app-release.apk
```

## Acessibilidade

- Status sempre com **ícone + texto**, além da cor. No mapa, o traço também muda
  (contínuo = acessível/barreira, tracejado = desatualizado, pontilhado = sem informação) e cada
  trecho tem o número que aparece na lista.
- Cores com contraste WCAG AA; alvos de toque ≥ 48 dp; `Semantics` nos cabeçalhos, selos e cartões.
- O mapa tem uma descrição para o leitor de tela; a lista abaixo dele tem a mesma informação.
- Os testes em `test/views/views_test.dart` rodam as diretrizes de alvo de toque, rótulo e contraste do Flutter.

## Android

- `usesCleartextTraffic="true"` e permissão `INTERNET` no manifest principal (API local em `http://`).
- `applicationId`: `br.com.smartway.smartway`. Versão em `pubspec.yaml` (`version:`).
- Tiles do OpenStreetMap com `userAgentPackageName` definido, como pede a política de uso do OSM.
