# SmartWay (Flutter, Android)

App do SmartWay para o hackathon Devs2Blu (Desafio 3: acessibilidade nos trajetos urbanos).
Mostra, antes de sair de casa, se cada trecho de um caminho serve para quem tem mobilidade reduzida.

- **Flutter 3.27.1** (Dart 3.6). Mesma versão do `Dockerfile` e do CI. Se mudar, mude nos três.
- Só **APK Android** (sem Flutter Web).
- `pubspec.lock` é commitado para o build ser reproduzível.

## Telas

| Tela | Arquivo | O que faz |
|---|---|---|
| 1. Início | `lib/telas/inicio_tela.dart` | Escolhe origem/destino e o que evitar (perfil salvo no aparelho) |
| 2. Percurso | `lib/telas/percurso_tela.dart` | Mapa OSM com cada trecho por status e uma aba por caminho |
| 3. Registrar | `lib/telas/registrar_tela.dart` | Nova observação de um trecho e o histórico dele |

## Mock × API real

O app usa o mesmo cliente HTTP (`lib/dados/smartway_api.dart`) nos dois casos. No mock, o cliente
é trocado por um servidor falso em memória (`lib/dados/mock_backend.dart`) que imita o back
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
- Os testes em `test/telas_test.dart` rodam as diretrizes de alvo de toque, rótulo e contraste do Flutter.

## Android

- `usesCleartextTraffic="true"` e permissão `INTERNET` no manifest principal (API local em `http://`).
- `applicationId`: `br.com.smartway.smartway`. Versão em `pubspec.yaml` (`version:`).
- Tiles do OpenStreetMap com `userAgentPackageName` definido, como pede a política de uso do OSM.
