# SmartWay (app Android)

App do SmartWay para o hackathon Devs2Blu (Desafio 3: acessibilidade nos trajetos urbanos). Mostra, antes
de sair de casa, se cada trecho de um caminho serve para quem tem mobilidade reduzida.

Os APKs da pipeline usam a API de produção quando gerados pela `main` e a API de
desenvolvimento quando gerados pela `develop`. As duas APIs já estão na internet:
não é preciso subir o back na sua máquina. O desenvolvimento local usa develop por padrão.

**Por onde começar:**
- Só quer usar o app no celular: seção 1.
- Vai rodar o código: seções 2 e 3 (emulador) ou 2 e 4 (celular pelo cabo).

## 1. Instalar o APK no celular

Baixe o APK em **GitHub → Actions → Frontend CI → execução → Artifacts** e extraia o ZIP.
Versões estáveis criadas por tags também ficam em **Releases**. O arquivo tem um nome como
`smartway-1.0.0-develop.42-build.42-attempt.1-a1b2c3d.apk`. Também é possível gerar localmente (seção 5).

1. No celular Android, abra o arquivo.
2. Se o Android pedir, permita **instalar apps desta fonte**.
3. Confira a origem do arquivo: o APK não vem da Play Store. Os APKs da pipeline usam uma chave fixa
   de distribuição; os gerados localmente sem configuração usam a chave de teste da máquina.
4. Abra o SmartWay com internet ligada (Wi-Fi ou dados móveis).

Os APKs da pipeline atualizam as instalações anteriores da própria pipeline. Ao migrar de um APK
local com outra assinatura, será necessário desinstalar o antigo uma vez, removendo os dados locais.
O Android também pode recusar APKs com número de build inferior ao instalado.

## 2. Preparar a máquina (uma vez)

1. Instale o **Flutter 3.47.6** ([guia oficial](https://docs.flutter.dev/get-started/install)) e confira
   com `flutter --version`.
2. Instale o **Android Studio**. Ele traz o Android SDK, o emulador e o Java que o Flutter usa.
3. No Android Studio, abra o **Device Manager** e crie um emulador (ex.: Pixel 7).
4. Rode `flutter doctor` e resolva o que aparecer com ✗ em "Android toolchain". Normalmente basta
   `flutter doctor --android-licenses` e aceitar tudo.
5. Baixe o projeto e as dependências:

   ```bash
   git clone <url-do-repositório> smartway-frontend
   cd smartway-frontend
   git checkout feat/flutter-run     # enquanto o código não estiver na main
   flutter pub get
   ```

No VS Code, instale as extensões **Flutter** e **Dart**.

## 3. Rodar no emulador

Pelo terminal:

```bash
flutter emulators                     # lista os emuladores, ex.: Pixel_7
flutter emulators --launch Pixel_7    # abre o emulador
flutter run                           # compila, instala e abre o app
```

A primeira compilação leva de 1 a 3 minutos; as próximas são bem mais rápidas.

Pelo VS Code: clique no nome do dispositivo no canto inferior direito, escolha o emulador e aperte **F5**.

Com o app aberto, use estas teclas no terminal do `flutter run`:

| Tecla | O que faz |
|---|---|
| `r` | Hot reload: aplica a mudança no código sem sair da tela |
| `R` | Hot restart: reinicia o app |
| `q` | Encerra o app |

## 4. Rodar no celular Android, pelo cabo

1. Ative as **Opções do desenvolvedor**: em Configurações › Sobre o telefone, toque 7 vezes em
   **Número da versão** (em alguns aparelhos, **Número de compilação**, dentro de Informações do software).
2. Em Configurações › Opções do desenvolvedor, ligue a **Depuração USB**.
3. Conecte o celular ao computador e aceite o aviso **Permitir depuração USB?** no celular.
4. Confira se ele aparece com `flutter devices`.
5. Rode `flutter run`. Com mais de um dispositivo conectado, escolha um: `flutter run -d <id>`.

## 5. Gerar o APK para o time

A pipeline gera o APK automaticamente em pushes para `develop`, `main` e `feat/**`, após análise
e testes. Ela também pode ser iniciada em **Actions → Frontend CI → Run workflow**.
O APK da `main` usa `https://smartway.devopsenac.com/api`; o da `develop` usa
`https://smartway-develop.devopsenac.com/api`. Tags de release usam produção e features usam
develop. Os APKs da CI desativam o Firebase Remote Config para preservar essa seleção.
O [guia da pipeline Android](docs/pipeline-android.md) explica os secrets de assinatura,
o versionamento e a criação de Releases com tags como `v1.0.0`.

Para gerar na sua máquina:

```bash
flutter build apk --release
```

O arquivo fica em `build/app/outputs/flutter-apk/app-release.apk` e usa a API de develop. Mande esse
arquivo e siga a seção 1 no celular.

Sem Flutter instalado, dá para gerar o APK com Docker:

```bash
docker build --output type=local,dest=./saida .
# -> ./saida/app-release.apk
```

## 6. Usar outra API

No desenvolvimento local, o app usa a API de develop por padrão. Para trocar, passe um `--dart-define`:

| Comando | Usa |
|---|---|
| `flutter run` | API de develop (padrão) |
| `flutter run --dart-define=USE_MOCK=true` | Mock: dados falsos dentro do app, sem internet. Aparece a faixa **MOCK** no canto. |
| `flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080/api` | Back rodando no seu PC, app no emulador (`10.0.2.2` é o seu PC visto de dentro do emulador). |
| `flutter run --dart-define=API_BASE_URL=http://192.168.0.10:8080/api` | Back rodando no seu PC, app no celular na mesma rede Wi-Fi (troque pelo IP do seu PC). |

Os mesmos `--dart-define` funcionam no `flutter build apk`. No Docker, use
`--build-arg API_BASE_URL=...`.

## 7. Conferir se está funcionando

- A tela inicial mostra **Praça Central** e **Saindo de: Terminal**, sem a faixa MOCK.
- **Ver condições do caminho** mostra 2 caminhos, Caminho mais curto (325 m) e Pela Rua das Flores
  (455 m), e o mapa em Blumenau.
- Para saber se a API está no ar, abra no navegador
  <https://smartway-develop.devopsenac.com/api/destinos>. Deve aparecer `["Praça Central"]`.

> **O banco de develop é compartilhado pelo time.** Toda observação enviada pelo app fica no histórico
> para sempre e muda o status que todos veem. Em testes, use uma descrição como `teste front`.

## 8. Testes automáticos

```bash
flutter analyze
flutter test
```

Os testes usam só o mock e nunca acessam o develop.

## 9. Problemas comuns

| Mensagem ou sintoma | O que fazer |
|---|---|
| "Cannot launch without an active device" ou "No supported devices connected" | Abra um emulador ou conecte o celular antes de rodar. |
| "Failed to launch Pixel 7: The Android emulator exited..." | O emulador provavelmente já está aberto, e não dá para abrir o mesmo duas vezes. Use o que está aberto. |
| "JDK 17 or higher is required" no VS Code | Aviso da extensão de Gradle do VS Code, não do Flutter. Não impede o app de rodar. |
| O app mostra "Sem conexão com o servidor" | Confira a internet do emulador ou do celular e se a API abre no navegador (seção 7). |
| O app mostra "O servidor demorou para responder" | A API levou mais de 15 s. Toque em **Tentar de novo**. |
| Mapa em branco ou cinza | O mapa (OpenStreetMap) precisa de internet. |
| O celular não aparece no `flutter devices` | Troque o cabo (alguns só carregam) e aceite o aviso de depuração USB no celular. |
| Mudou o `--dart-define` e nada mudou | Encerre com `q` e rode `flutter run` de novo. O hot reload não aplica `--dart-define`. |
| "App não instalado" ao instalar o APK | Desinstale a versão antiga e instale de novo. |
