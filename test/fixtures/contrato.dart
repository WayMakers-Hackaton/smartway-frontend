// Respostas da API copiadas do contrato (contrato-api.md, 09/12/2026).
//
// Servem para testar o app contra o JSON combinado com o back, sem depender do
// MockBackend (que é a nossa imitação do back). Onde o contrato mostra "...",
// os trechos foram completados com o seed (seção 6). As datas usam de 0 a 6
// casas nas frações de segundo, como o contrato avisa que acontece.

/// GET /api/destinos como o develop devolve (10/12/2026): só os nomes.
const destinosJson = '''
[ "Praça Central" ]
''';

/// GET /api/destinos com a origem junto, se o back passar a mandar o par.
const destinosComOrigemJson = '''
[ { "origem": "Terminal", "destino": "Praça Central" } ]
''';

/// GET /api/rotas?origem=Terminal&destino=Praça Central&evitar=DEGRAU,SEM_RAMPA (seção 3.2).
const rotasJson = '''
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
  },
  {
    "id": 2,
    "nome": "Pela Rua das Flores",
    "origem": "Terminal",
    "destino": "Praça Central",
    "trechos": [
      {
        "id": 1,
        "nome": "Rampa da Rua das Flores",
        "coordenadas": [[-49.0661, -26.9194], [-49.0645, -26.9198]],
        "comprimentoM": 180,
        "status": "DESATUALIZADO",
        "motivos": [],
        "ultimaObservacao": {
          "id": 3,
          "trechoId": 1,
          "observadoEm": "2026-09-13T16:15:17-03:00",
          "piso": "REGULAR",
          "temDegrau": false,
          "temRampa": true,
          "bloqueado": false,
          "descricao": "Rampa sem obstáculos."
        }
      },
      {
        "id": 4,
        "nome": "Calçada da Rua das Flores",
        "coordenadas": [[-49.0645, -26.9198], [-49.0650, -26.9194]],
        "comprimentoM": 75,
        "status": "ACESSIVEL",
        "motivos": [],
        "ultimaObservacao": {
          "id": 4,
          "trechoId": 4,
          "observadoEm": "2026-12-08T16:15:17.5-03:00",
          "piso": "REGULAR",
          "temDegrau": false,
          "temRampa": true,
          "bloqueado": false,
          "descricao": null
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
      "totalMetros": 455,
      "porStatus": { "ACESSIVEL": 1, "BARREIRA": 0, "DESATUALIZADO": 1, "SEM_INFORMACAO": 1 }
    }
  }
]
''';

/// GET /api/trechos/2/observacoes (seção 3.4).
const observacoesJson = '''
[
  { "id": 2, "trechoId": 2, "observadoEm": "2026-12-07T16:15:17.123456-03:00", "piso": "REGULAR",
    "temDegrau": true, "temRampa": false, "bloqueado": false, "descricao": "Escadaria sem rampa." },
  { "id": 1, "trechoId": 2, "observadoEm": "2026-09-13T16:15:17.123456-03:00", "piso": "REGULAR",
    "temDegrau": true, "temRampa": false, "bloqueado": false, "descricao": "Registro anterior da escadaria." }
]
''';

/// 201 do POST /api/trechos/2/observacoes (seção 3.5).
const observacaoCriadaJson = '''
{ "id": 6, "trechoId": 2, "observadoEm": "2026-12-09T10:00:00.1-03:00", "piso": "REGULAR",
  "temDegrau": false, "temRampa": true, "bloqueado": false,
  "descricao": "Rampa livre e piso em boas condições" }
''';

/// Erro tratado pelo back (seção 1).
const erroJson = '''
{ "erro": "Informe true ou false.", "campo": "temRampa" }
''';

/// Erro fora do handler, no formato padrão do Spring Boot (seção 1).
const erroSpringJson = '''
{ "timestamp": "2026-12-09T19:20:00.000+00:00", "status": 415, "error": "Unsupported Media Type", "path": "/api/trechos/2/observacoes" }
''';
