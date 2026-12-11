# Pipeline Android e versões do APK

O workflow [Frontend CI](../.github/workflows/ci.yml) usa GitHub Actions, Flutter 3.47.6,
Java 17 e Ubuntu 24.04. As actions estão fixadas por commit.

## Execuções e entrega

| Evento | Resultado |
| --- | --- |
| PR para `develop` ou `main` | Regras de versão, `flutter analyze` e `flutter test`, sem acesso à chave de assinatura. |
| Push em `develop`, `main` ou `feat/**` | Mesmas verificações, build e artefato com APK universal assinado. |
| Execução manual em uma branch | Mesmas verificações e APK; o código vem da branch selecionada. |
| Push de tag `vMAJOR.MINOR.PATCH` | Verificações, APK e GitHub Release com os mesmos arquivos verificados. |

O botão **Run workflow** fica disponível depois que o arquivo do workflow estiver também
na branch padrão (`main`), conforme a [regra do GitHub](https://docs.github.com/en/actions/how-tos/manage-workflow-runs/manually-run-a-workflow).
Pushes na branch de implementação já executam a pipeline antes dessa integração.

Para baixar uma compilação, abra **Actions → Frontend CI → execução → Artifacts**.
Extraia o ZIP e instale o `.apk` no Android. O APK universal atende às arquiteturas
Android suportadas pelo Flutter, dispensando escolher um arquivo por processador.

Cada artefato contém:

- APK com versão, build, tentativa e commit no nome;
- checksum SHA-256 do APK;
- `build-metadata.json` com versão Android, commit, ref, SDK, URL da execução, ambiente/API de build e estado do Remote Config;
- `signing-certificate.txt` com a verificação da assinatura e identificação pública do certificado.

Os artefatos de Actions ficam disponíveis por 30 dias, sujeitos à política do repositório.
As versões de tags também ficam em **Releases**, sem depender dessa retenção.
O repositório é privado: o download no GitHub exige acesso ao projeto.

## Regra de versão

A versão funcional é a linha `version: 1.0.0+1` no `pubspec.yaml`.
Incremente a primeira parte seguindo `MAJOR.MINOR.PATCH`: quebra de compatibilidade,
funcionalidade e correção, respectivamente. O `+1` continua sendo o build local;
na CI ele é substituído pelo número da execução do workflow.

| Origem | `versionName` (exemplo) | `versionCode` |
| --- | --- | --- |
| `develop` | `1.0.0-develop.42` | `42` |
| `main` | `1.0.0-main.43` | `43` |
| `feat/alguma-coisa` | `1.0.0-preview.44` | `44` |
| Tag `v1.0.0` | `1.0.0` | `45` |

O nome do arquivo será, por exemplo,
`smartway-1.0.0-develop.42-build.42-attempt.1-a1b2c3d.apk`.

`versionCode` usa `github.run_number`, compartilhado entre as branches deste workflow,
e é validado contra o limite Android/Google Play de 2.100.000.000. Uma nova execução
incrementa esse número mesmo sem mudança na versão funcional. Reexecutar uma execução
antiga preserva seu número e só muda `attempt` no nome do artefato; para distribuir uma
atualização depois de builds mais recentes, inicie uma **nova** execução.
Mantenha o nome/identidade deste workflow para preservar a sequência. Se for recriado,
planeje um deslocamento acima do maior `versionCode` já distribuído.

Todos os canais usam o mesmo application ID (`br.com.smartway.smartway`) e a mesma chave.
Assim, um build novo pode atualizar o app instalado, inclusive entre canais. O Android
bloqueia a instalação de um APK com código inferior ao instalado. Para voltar a código
antigo sem desinstalar, gere uma nova execução daquele código, obtendo um build maior.

Para lançar uma versão estável, atualize o `pubspec.yaml`, integre a alteração e crie a tag
no commit escolhido (exemplo para a primeira versão):

```bash
git switch main
git pull --ff-only
git tag -a v1.0.0 -m 'SmartWay 1.0.0'
git push origin v1.0.0
```

A tag deve coincidir exatamente com a versão funcional do `pubspec.yaml`; divergências
bloqueiam o build. Releases existentes não são sobrescritas: publique uma nova versão/tag.
Criar uma Release não faz deploy do backend nem publica na Play Store.

## Assinatura fixa (configuração inicial)

A assinatura deve usar uma única chave, mantida entre todas as execuções. A CI falha
se os secrets não estiverem configurados; ela não distribui um APK com chave temporária.
O Gradle lê as credenciais do ambiente, sem gravar senhas em `key.properties`.

Cadastre em **Settings → Secrets and variables → Actions → Repository secrets**:

| Secret | Valor |
| --- | --- |
| `ANDROID_KEYSTORE_BASE64` | Conteúdo base64 do keystore JKS. |
| `ANDROID_KEYSTORE_PASSWORD` | Senha do keystore. |
| `ANDROID_KEY_PASSWORD` | Senha da chave. |

O alias é a variável pública de repositório `ANDROID_KEY_ALIAS` (padrão `smartway`).
Ele identifica a chave dentro do keystore e não é uma credencial. Não o cadastre como
secret: se o valor também aparecer no nome dos artefatos, a proteção do GitHub pode
suprimir os outputs usados pelo job de Release.

Se o time já usa uma chave de distribuição, reutilize-a. Caso contrário, gere uma vez com
o `keytool` do JDK, em um diretório protegido fora dos arquivos versionados:

```bash
mkdir -p .local-signing
chmod 700 .local-signing
keytool -genkeypair -v -keystore .local-signing/smartway-release.jks \
  -storetype JKS -alias smartway -keyalg RSA -keysize 3072 -validity 10000
base64 -w 0 .local-signing/smartway-release.jks | \
  gh secret set ANDROID_KEYSTORE_BASE64 --repo WayMakers-Hackaton/smartway-frontend
gh secret set ANDROID_KEYSTORE_PASSWORD --repo WayMakers-Hackaton/smartway-frontend
gh variable set ANDROID_KEY_ALIAS --body smartway --repo WayMakers-Hackaton/smartway-frontend
gh secret set ANDROID_KEY_PASSWORD --repo WayMakers-Hackaton/smartway-frontend
```

Os comandos de senha do `gh` abrem entrada interativa sem colocar a senha na linha de comando.
Guarde backup do keystore, alias e senhas em local seguro do time. Os secrets do GitHub
não permitem recuperar os valores depois; perder a chave impede atualizar instalações
assinadas por ela. `.local-signing/` é ignorado pelo Git e pelo contexto Docker.

O keystore só é reconstruído no diretório temporário do runner, com acesso restrito, e
é removido ao final do job. Nenhuma chave ou senha entra nos artefatos.

APKs antigos, assinados com a chave debug de cada computador, precisarão ser desinstalados
uma vez antes de instalar o primeiro APK da CI; isso remove os dados locais do app.
Os próximos APKs da CI podem atualizar a instalação usando a mesma chave.
Builds locais sem as variáveis de assinatura continuam usando a chave debug.

## Configuração da API

A CI escolhe o destino pela ref do build, junto com o versionamento:

| Origem do APK | API |
| --- | --- |
| `main` | Produção: `https://smartway.devopsenac.com/api` |
| `develop` | Desenvolvimento: `https://smartway-develop.devopsenac.com/api` |
| `feat/**` | Desenvolvimento: `https://smartway-develop.devopsenac.com/api` |
| Tags `vMAJOR.MINOR.PATCH` | Produção: `https://smartway.devopsenac.com/api` |

A execução manual segue a branch selecionada. A variável global de repositório
`API_BASE_URL` não é usada pela pipeline: a seleção é fixa por ambiente.

Os APKs da CI recebem `API_BASE_URL` e `REMOTE_CONFIG=false` via `--dart-define`.
Assim, o Firebase não troca a API nem ativa o mock por configuração remota nos APKs
distribuídos. O destino e `remote_config: false` ficam nos metadados do artefato.
Antes de compilar o APK, um teste Flutter com os mesmos defines verifica a configuração
efetivamente carregada pelo app.

O build local sem defines continua usando develop e pode usar o Remote Config como antes.
O arquivo `google-services.json` é opcional e não é fornecido por esta pipeline.

## Verificação

O workflow executa os testes de versionamento e do Flutter antes de compilar. Depois do
build, verifica a assinatura via `apksigner` e confere `versionName`, `versionCode` e
application ID dentro do APK via `apkanalyzer` antes de disponibilizar o artefato.

Para testar somente as regras de versão, sem instalar Flutter:

```bash
python3 -m unittest discover -s scripts/tests -v
```

Referências: [build e assinatura no Flutter](https://docs.flutter.dev/deployment/android),
[versionamento Android](https://developer.android.com/studio/publish/versioning) e
[artefatos do Actions](https://github.com/actions/upload-artifact).
