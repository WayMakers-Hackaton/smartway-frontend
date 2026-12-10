# SmartWay: o que o app precisa do backend

Conferido em 10/12/2026 no servidor `https://smartway-develop.devopsenac.com` e no código do app
(branch `feat/flutter-run`).

**Resumo:** o develop já atende os 5 endpoints do jeito que o app espera e o app usa o develop por
padrão. `GET /api/destinos` devolve só o nome do destino; o app usa a origem fixa `Terminal` no MVP
(seção 3.1). O que falta são ajustes no Swagger.

---

## 1. O que falta entregar

| # | O quê | Prioridade | Hoje no develop |
|---|---|---|---|
| 1 | `GET /api/destinos` devolver `[{"origem": "...", "destino": "..."}]` (seção 3.1) | Opcional, quando houver mais de uma origem | Devolve `["Praça Central"]`. O app usa a origem `Terminal`. |
| 2 | Swagger: documentar o corpo do `POST /api/trechos/{id}/observacoes` | Recomendado | Aparece como `JsonNode` (campos internos do Jackson). |
| 3 | Swagger: documentar `coordenadas` como lista de `[lng, lat]` | Recomendado | Aparece como `JsonNode`. |
| 4 | Swagger: documentar as respostas de erro (400, 404, 415) | Recomendado | Só aparecem 200 e 201. |
| 5 | Swagger: título e versão do projeto | Opcional | "OpenAPI definition", versão `v0`. |

Swagger UI: `https://smartway-develop.devopsenac.com/swagger-ui/index.html` (JSON em `/v3/api-docs`).

**Sobre o item 1:** `/api/rotas` exige `origem` e `destino`, e não há endpoint de origens. Enquanto todas
as rotas saírem do Terminal, o app manda `origem=Terminal` fixo. O app já aceita os dois formatos de
`/api/destinos`, então a mudança pode ser feita no back sem nova versão do APK.

---

## 2. Convenções gerais

| Item | Regra |
|---|---|
| Base URL | `https://smartway-develop.devopsenac.com/api`, sem barra no final. É o padrão do app; outra URL vem pelo `--dart-define=API_BASE_URL` ou pela chave `api_url` do Firebase Remote Config. |
| Formato | JSON em UTF-8 em todas as respostas, inclusive erros. Resposta 2xx sem JSON quebra o app. |
| Cabeçalhos enviados | `Accept: application/json` nos GET. `Content-Type: application/json; charset=utf-8` no POST. |
| Autenticação | Nenhuma. O app não manda usuário, token nem identificação do aparelho. |
| Tempo limite | O app desiste depois de **15 s** por requisição e mostra "sem resposta". |
| Datas | ISO-8601 com fuso, ex.: `2026-12-07T16:15:17.123456-03:00`. De 0 a 6 casas na fração de segundo. O app conta os dias no calendário de São Paulo. |
| Enums | Texto em maiúsculas com `_`, ex.: `SEM_INFORMACAO`. |
| Coordenadas | `[lng, lat]`, nessa ordem (padrão GeoJSON). |
| IDs | Inteiros. |
| Status do trecho | Sempre calculado no back. O app nunca calcula, só exibe. |
| Query string | O app manda espaço como `+` e vírgula como `%2C` (ex.: `destino=Pra%C3%A7a+Central&evitar=DEGRAU%2CSEM_RAMPA`). O develop já aceita. |

### Compatibilidade

- **Pode** acrescentar campos novos nas respostas: o app ignora o que não conhece.
- **Não pode** renomear ou remover campos, nem mandar `null` onde a seção 4 diz que não pode.
- **Não pode** criar valor novo de enum (status, obstáculo, piso) sem avisar o front: o app rejeita
  valor desconhecido e a tela mostra erro.

---

## 3. Endpoints

| Método | Rota | Tela do app | Situação no develop |
|---|---|---|---|
| GET | `/api/destinos` | Início: lista de destinos | OK (só os nomes; origem `Terminal` no app) |
| GET | `/api/rotas` | Percurso: caminhos, mapa e trechos | OK |
| GET | `/api/trechos/{id}/observacoes` | Registrar: histórico do trecho | OK |
| POST | `/api/trechos/{id}/observacoes` | Registrar: enviar observação | OK |
| GET | `/api/trechos` | Nenhuma (o cliente tem `trechos()`, sem tela) | OK |

### 3.1 `GET /api/destinos`

Lista os destinos que têm pelo menos uma rota cadastrada.

Resposta de hoje no develop, `200`: `["Praça Central"]`. O app monta o par com a origem `Terminal`.

Formato que o app também aceita, para quando houver mais de uma origem:

```json
[
  { "origem": "Terminal", "destino": "Praça Central" }
]
```

- Um item por par, sem repetir: duas rotas Terminal → Praça Central geram um item só.
- Ordenado por `origem` e depois por `destino`.
- Sem rotas cadastradas: `[]`.
- Os textos têm de ser idênticos aos que `/api/rotas` aceita: o app manda o par exatamente como recebeu.

### 3.2 `GET /api/rotas`

Devolve os caminhos entre uma origem e um destino, com o status de cada trecho para o perfil da pessoa.

| Parâmetro | Obrigatório | Exemplo | Regra |
|---|---|---|---|
| `origem` | Sim | `Terminal` | Fixo no MVP, ou o do par vindo de `/api/destinos`. |
| `destino` | Sim | `Praça Central` | Idem. |
| `evitar` | Não | `DEGRAU,SEM_RAMPA` | Obstáculos separados por vírgula: `DEGRAU`, `BLOQUEIO`, `SEM_RAMPA`, `PISO_IRREGULAR`. O app omite o parâmetro quando a pessoa não marca nada. |

Exemplo: `GET /api/rotas?origem=Terminal&destino=Praça Central&evitar=DEGRAU,SEM_RAMPA`

Resposta, `200`: lista de `RotaAvaliada` (seção 4).

```json
[
  {
    "id": 1,
    "nome": "Caminho mais curto",
    "origem": "Terminal",
    "destino": "Praça Central",
    "trechos": [
      {
        "id": 2,
        "nome": "Escadaria da Rua Sete",
        "coordenadas": [[-49.0661, -26.9194], [-49.0656, -26.9194]],
        "comprimentoM": 60,
        "status": "BARREIRA",
        "motivos": ["DEGRAU", "SEM_RAMPA"],
        "ultimaObservacao": {
          "id": 2,
          "trechoId": 2,
          "observadoEm": "2026-12-07T16:15:17.123456-03:00",
          "piso": "REGULAR",
          "temDegrau": true,
          "temRampa": false,
          "bloqueado": false,
          "descricao": "Escadaria sem rampa."
        }
      },
      {
        "id": 5,
        "nome": "Travessa da Rua Sete",
        "coordenadas": [[-49.0656, -26.9194], [-49.0650, -26.9194]],
        "comprimentoM": 65,
        "status": "ACESSIVEL",
        "motivos": [],
        "ultimaObservacao": {
          "id": 5,
          "trechoId": 5,
          "observadoEm": "2026-12-08T16:15:17.123-03:00",
          "piso": "REGULAR",
          "temDegrau": false,
          "temRampa": true,
          "bloqueado": false,
          "descricao": "Travessa livre."
        }
      },
      {
        "id": 3,
        "nome": "Av. Central",
        "coordenadas": [[-49.0650, -26.9194], [-49.0630, -26.9194]],
        "comprimentoM": 200,
        "status": "SEM_INFORMACAO",
        "motivos": [],
        "ultimaObservacao": null
      }
    ],
    "resumo": {
      "totalMetros": 325,
      "porStatus": { "ACESSIVEL": 1, "BARREIRA": 1, "DESATUALIZADO": 0, "SEM_INFORMACAO": 1 }
    }
  }
]
```

O que o app usa desta resposta:

- `trechos` na ordem do caminho, da origem ao destino. O mapa e a lista seguem essa ordem.
- `resumo.totalMetros` igual à soma de `comprimentoM` dos trechos.
- `resumo.porStatus` com as 4 chaves, mesmo as que valem 0. O app abre no caminho com menos
  `BARREIRA` e avisa quantos trechos estão `DESATUALIZADO` + `SEM_INFORMACAO`.
- Ordem das rotas: em empate de barreiras, o app mantém a ordem da API.
- Par sem rota: `[]`.
- Sem cache: depois do POST de uma observação, o app chama `/api/rotas` de novo e espera ver o
  trecho já recalculado.

**Regra de status.** O back calcula; o app só exibe. As regras são testadas nesta ordem, então um
trecho desatualizado não vira barreira mesmo com obstáculo.

| Ordem | Status | Quando | `motivos` |
|---|---|---|---|
| 1 | `SEM_INFORMACAO` | Trecho sem nenhuma observação | `[]` |
| 2 | `DESATUALIZADO` | Última observação com mais de 60 dias (a partir do 61º dia, no calendário de São Paulo) | `[]` |
| 3 | `BARREIRA` | A última observação tem pelo menos um obstáculo pedido em `evitar` | Os obstáculos encontrados, na ordem `DEGRAU`, `BLOQUEIO`, `SEM_RAMPA`, `PISO_IRREGULAR` |
| 4 | `ACESSIVEL` | Nenhum dos casos acima | `[]` |

Cada obstáculo vem de um campo da última observação:

| Obstáculo | Conta quando |
|---|---|
| `DEGRAU` | `temDegrau` é `true` |
| `BLOQUEIO` | `bloqueado` é `true` |
| `SEM_RAMPA` | `temRampa` é `false` |
| `PISO_IRREGULAR` | `piso` é `IRREGULAR` ou `SEM_CALCADA` |

Não precisa de um obstáculo próprio para "sem calçada": quando o motivo é `PISO_IRREGULAR` e o piso da
última observação é `SEM_CALCADA`, o app já escreve "sem calçada".

Erros:

| HTTP | `erro` | `campo` | Quando |
|---|---|---|---|
| 400 | Informe a origem. | `origem` | `origem` ausente ou vazia |
| 400 | Informe o destino. | `destino` | `destino` ausente ou vazio |
| 400 | Opção de acessibilidade inválida. | `evitar` | Valor fora da lista de obstáculos |

### 3.3 `GET /api/trechos/{id}/observacoes`

Histórico completo do trecho, mostrado na tela Registrar.

Resposta, `200`: lista de `Observacao`, da mais recente para a mais antiga (`observadoEm`
decrescente; no empate, `id` decrescente). Trecho sem observações: `[]`.

```json
[
  { "id": 2, "trechoId": 2, "observadoEm": "2026-12-07T16:15:17.123456-03:00", "piso": "REGULAR",
    "temDegrau": true, "temRampa": false, "bloqueado": false, "descricao": "Escadaria sem rampa." },
  { "id": 1, "trechoId": 2, "observadoEm": "2026-09-13T16:15:17.123456-03:00", "piso": "REGULAR",
    "temDegrau": true, "temRampa": false, "bloqueado": false, "descricao": "Registro anterior da escadaria." }
]
```

Erros:

| HTTP | `erro` | `campo` | Quando |
|---|---|---|---|
| 400 | Valor inválido. | `id` | `id` não numérico |
| 404 | Trecho não encontrado. | `id` | Trecho não existe |

### 3.4 `POST /api/trechos/{id}/observacoes`

Registra o que a pessoa encontrou no trecho.

Cabeçalho: `Content-Type: application/json; charset=utf-8`

Corpo (`NovaObservacao`):

```json
{
  "piso": "REGULAR",
  "temDegrau": false,
  "temRampa": true,
  "bloqueado": false,
  "descricao": "Rampa livre e piso em boas condições"
}
```

| Campo | Tipo | Obrigatório | Regra |
|---|---|---|---|
| `piso` | `Piso` | Sim | `REGULAR`, `IRREGULAR` ou `SEM_CALCADA` |
| `temDegrau` | boolean | Sim | `true` ou `false` (não aceita `"true"` nem `0`/`1`) |
| `temRampa` | boolean | Sim | Idem |
| `bloqueado` | boolean | Sim | Idem |
| `descricao` | string ou `null` | Não | Até 280 caracteres depois do trim. Texto vazio ou só espaços vira `null`. |

O app manda `descricao` só quando tem texto. **Não** envia data, autor nem localização. `observadoEm` é a hora do servidor.

Resposta, `201`: a `Observacao` criada, já com `id` e `observadoEm`.

```json
{ "id": 6, "trechoId": 2, "observadoEm": "2026-12-09T10:00:00.1-03:00", "piso": "REGULAR",
  "temDegrau": false, "temRampa": true, "bloqueado": false,
  "descricao": "Rampa livre e piso em boas condições" }
```

Erros, na ordem em que são verificados (o corpo é lido antes de conferir se o trecho existe):

| HTTP | `erro` | `campo` | Quando |
|---|---|---|---|
| 415 | (formato Spring, seção 5) | | Sem `Content-Type: application/json` |
| 400 | Valor inválido. | `id` | `id` não numérico |
| 400 | Envie um corpo JSON válido. | `corpo` | JSON malformado, mesmo em trecho inexistente |
| 404 | Trecho não encontrado. | `id` | Trecho não existe |
| 400 | Envie um objeto JSON. | `corpo` | Corpo não é objeto (ex.: uma lista) |
| 400 | Informe o piso como REGULAR, IRREGULAR ou SEM_CALCADA. | `piso` | `piso` ausente ou não é texto |
| 400 | Use REGULAR, IRREGULAR ou SEM_CALCADA. | `piso` | Valor fora da lista |
| 400 | Informe true ou false. | `temDegrau`, `temRampa` ou `bloqueado` | Ausente ou não booleano |
| 400 | Informe a descrição como texto. | `descricao` | Não é texto nem `null` |
| 400 | A descrição pode ter até 280 caracteres. | `descricao` | Mais de 280 caracteres |

### 3.5 `GET /api/trechos`

Lista todos os trechos avaliados e aceita o mesmo `evitar` de `/api/rotas`. O cliente do app tem
`trechos(evitar)`, mas nenhuma tela chama esta rota hoje.

---

## 4. Modelos

### `Destino`

| Campo | Tipo | Pode ser `null` |
|---|---|---|
| `origem` | string | Não |
| `destino` | string | Não |

### `RotaAvaliada`

| Campo | Tipo | Pode ser `null` | Observação |
|---|---|---|---|
| `id` | integer | Não | |
| `nome` | string | Não | Aparece no cartão do caminho, ex.: "Caminho mais curto" |
| `origem` | string | Não | |
| `destino` | string | Não | |
| `trechos` | `TrechoAvaliado[]` | Não | Na ordem do caminho |
| `resumo` | `Resumo` | Não | |

### `Resumo`

| Campo | Tipo | Pode ser `null` | Observação |
|---|---|---|---|
| `totalMetros` | integer | Não | Soma de `comprimentoM` |
| `porStatus` | objeto `{ Status: integer }` | Não | Sempre com as 4 chaves |

### `TrechoAvaliado`

| Campo | Tipo | Pode ser `null` | Observação |
|---|---|---|---|
| `id` | integer | Não | |
| `nome` | string | Não | |
| `coordenadas` | `[[lng, lat], ...]` (números) | Não | Pelo menos 2 pontos |
| `comprimentoM` | integer | Não | Em metros |
| `status` | `Status` | Não | |
| `motivos` | `Obstaculo[]` | Não | `[]` quando não é `BARREIRA` |
| `ultimaObservacao` | `Observacao` | **Sim** | `null` quando o trecho não tem observação |

### `Observacao`

| Campo | Tipo | Pode ser `null` | Observação |
|---|---|---|---|
| `id` | integer | Não | |
| `trechoId` | integer | Não | |
| `observadoEm` | string (date-time com fuso) | Não | Hora do servidor |
| `piso` | `Piso` | Não | |
| `temDegrau` | boolean | Não | |
| `temRampa` | boolean | Não | |
| `bloqueado` | boolean | Não | |
| `descricao` | string | **Sim** | |

### Enums

| Enum | Valores |
|---|---|
| `Status` | `ACESSIVEL`, `BARREIRA`, `DESATUALIZADO`, `SEM_INFORMACAO` |
| `Obstaculo` | `DEGRAU`, `BLOQUEIO`, `SEM_RAMPA`, `PISO_IRREGULAR` |
| `Piso` | `REGULAR`, `IRREGULAR`, `SEM_CALCADA` |

---

## 5. Formato de erro

**Erro tratado pelo back** (400 e 404 das regras acima):

```json
{ "erro": "Informe true ou false.", "campo": "temRampa" }
```

- O app mostra o texto de `erro` **como veio**, então ele tem de ser em português, curto e escrito
  para a pessoa usuária.
- No POST, se `campo` for `piso`, `temDegrau`, `temRampa`, `bloqueado` ou `descricao`, a mensagem
  aparece embaixo da pergunta correspondente. Outro `campo` aparece no topo do formulário.

**Erro fora do handler** (rota inexistente, 405, 415, 500), no formato padrão do Spring Boot:

```json
{ "timestamp": "2026-12-09T19:20:00.000+00:00", "status": 415, "error": "Unsupported Media Type", "path": "/api/trechos/2/observacoes" }
```

O app não lê esse corpo: mostra uma mensagem genérica com o código HTTP.

---

## 6. Checklist de entrega

- [ ] (Opcional) `GET /api/destinos` devolve `[{"origem": "...", "destino": "..."}]` (seção 3.1)
- [ ] Swagger: corpo do POST documentado como `NovaObservacao` (seção 3.4)
- [ ] Swagger: `coordenadas` documentado como lista de `[lng, lat]`
- [ ] Swagger: respostas 400, 404 e 415 documentadas com o formato `{ "erro", "campo" }`
- [ ] Swagger: título e versão do projeto
- [ ] Avisar o front antes de mudar nome de campo, valor de enum ou formato de data

Para conferir o item 1, se ele for feito:

```
curl https://smartway-develop.devopsenac.com/api/destinos
# hoje: ["Praça Central"]   depois: [{"origem":"Terminal","destino":"Praça Central"}]
```
