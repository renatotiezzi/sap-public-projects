# A Central de Agentes: o caminho correto para a IA dentro do SAP

Entregável: A004

Versão 1.2 · 25/11/2026

A Central de Agentes é o app do AI Governance em que o cliente diz **quais agentes de IA podem entrar no SAP e o que cada um pode fazer**. Ela também é o próprio servidor MCP: o agente se liga num endereço do SAP do cliente, e só enxerga e só executa o que a Central liberou para ele.

O Raio-X vê quem deu a volta. A Central define e serve o caminho certo.

**Desde 25/11/2026, a Central 3.0** (seção 5b): um cartão por agente, a ficha 360 de cada um e o assistente "Novo agente (guiado)", em UI5 no padrão da Visão geral.

**Onde está (23/11/2026):** construída no S/4 de teste (DEV, mandante 250), pacote `ZAIG`, ordem `S4HK914283`.
- **Provado de dentro do SAP:** o servidor MCP, as 10 conferências da porta (cada uma com um caso que passa e um que barra, no teste unitário automático), os perfis, o registro e o bloqueio nos modos "avisar" e "bloquear" (este em simulação).
- **O app:** abriu no Chrome do Renato em 20/11, com a lista e a página do agente certas. A edição pela tela (criar, editar, apagar) ainda não foi feita: o login do Chrome no S/4 expirou (seção 6).

## 1. O que ela faz e o que não faz

- **Faz:**
  - cadastra os agentes (quem é, de quem é, com que usuário SAP ele entra, com que perfil, até quando);
  - guarda os perfis, com o que cada um libera e os limites;
  - responde como servidor MCP, só com as ferramentas do perfil do agente;
  - registra cada chamada, permitida ou barrada, com o motivo;
  - cruza os achados do Raio-X com os agentes e aponta quem saiu do caminho.
- **Não faz, nesta versão:**
  - nenhuma ferramenta de escrita: o catálogo é só de leitura;
  - não usa IA no motor: toda decisão é regra fixa, lida das tabelas;
  - não trava ninguém por padrão: o bloqueio nasce desligado, e o cliente liga se quiser;
  - não guarda senha de agente.

## 2. O desenho

### 2.1 A porta única

Toda chamada MCP entra por um endereço só, `/sap/bc/zaig/mcp`, um serviço do próprio SAP (SICF) com a classe `ZCL_AIG_MCP_HTTP`. O SAP autentica o usuário antes de a Central ver a chamada. A classe `ZCL_AIG_PORTA` decide, sempre na mesma ordem:

| Passo | O que confere | Se falhar, o motivo gravado |
|---|---|---|
| 1 | A licença do produto é válida | `SEM_LICENCA` |
| 2 | O usuário autenticado é o usuário técnico de um agente cadastrado | `NAO_E_AGENTE` |
| 3 | O agente está ativo | `AGENTE_SUSPENSO` |
| 4 | O agente está dentro da validade | `AGENTE_VENCIDO` |
| 5 | O perfil do agente libera pelo menos uma ferramenta ativa | `PERFIL_BLOQUEADO` |
| 6 | A ferramenta pedida está no perfil e ativa no catálogo | `FERRAMENTA_FORA_DO_PERFIL` |
| 7 | A chamada está dentro do horário do perfil | `FORA_DO_HORARIO` |
| 8 | O alvo (a tabela, o objeto) está na lista do perfil | `ALVO_FORA_DA_LISTA` |
| 9 | O agente não passou das chamadas por hora | `ORCAMENTO_ESTOURADO` |
| 10 | O próprio usuário tem a autorização do SAP para o alvo (`AUTHORITY-CHECK`) | `SEM_AUTORIZACAO_SAP` |

Só depois do passo 10 a ferramenta roda. A chamada é gravada no registro nos dois casos: a barrada, com o motivo; a permitida, com as linhas e a duração.

A Central não troca a autorização do SAP: ela aperta. O agente nunca lê pelo MCP o que o usuário dele não poderia ler no SAP.

### 2.2 O que o servidor MCP fala

MCP por HTTP (JSON-RPC 2.0), um pedido por `POST`, sem sessão:

| Método | Resposta |
|---|---|
| `initialize` | a versão do protocolo, o nome do servidor e o nome do agente reconhecido |
| `notifications/initialized` | HTTP 202, sem corpo |
| `ping` | vazio |
| `tools/list` | só as ferramentas que o perfil do agente libera, com a descrição e o esquema dos argumentos |
| `tools/call` | o resultado da ferramenta, ou a recusa com o motivo |

- **O servidor não tem lista fixa:** o `tools/list` e o `tools/call` leem as tabelas da Central a cada chamada. Mudou o perfil no app, mudou o servidor na chamada seguinte.
- **A recusa é clara:**
  - o agente que não pode entrar (sem cadastro, suspenso, vencido, sem licença, perfil bloqueado) recebe um erro JSON-RPC, código `-32001`, com o motivo;
  - a ferramenta que o perfil não libera recebe o erro `-32602`;
  - a chamada que bate num limite (tabela fora da lista, orçamento, horário, campo mascarado, autorização) volta como resultado com `isError: true` e o texto "Barrado pela Central de Agentes", para o modelo entender e não insistir.
- **`GET` não é aceito** (HTTP 405): esta versão não abre fluxo de eventos.

### 2.3 "Gerar o servidor MCP"

Gerar o servidor é **cadastrar o agente**. Na página do agente, a Central mostra o endereço e o trecho pronto para colar no `mcp.json` do Claude, do Copilot ou de outro cliente MCP. O que o serviço devolveu para o agente de teste:

```json
{
  "mcpServers": {
    "sap-central-de-agentes": {
      "type": "http",
      "url": "https://ndc-s4hana.opus-idc.com.br:8100/sap/bc/zaig/mcp?sap-client=250",
      "headers": { "Authorization": "Basic <base64 de RXTIEZZI:senha>" }
    }
  }
}
```

A senha do usuário técnico nunca passa pela Central: quem monta o cabeçalho é o dono do agente, na máquina dele. O trecho é calculado pela classe `ZCL_AIG_VIRTUAL`.

### 2.4 As tabelas

| Tabela | O que guarda |
|---|---|
| `ZAIG_AGENTE` | o agente: id, nome, dono, usuário SAP técnico, perfil, estado (ativo ou suspenso), validade, o motivo da suspensão |
| `ZAIG_PERFIL` | o perfil: id, nome, descrição, se veio pré-definido |
| `ZAIG_FERRAM` | a ferramenta do catálogo: o nome MCP, o título, a descrição, leitura ou escrita, o risco, a implementação, se está ativa |
| `ZAIG_PERMIS` | o que o perfil libera: a ferramenta e os limites (alvos permitidos, campos mascarados, máximo de linhas, chamadas por hora, horário) |
| `ZAIG_CHAMADA` | o registro de cada chamada: quando, agente, usuário, método, ferramenta, alvo, permitida ou barrada e o motivo, linhas, duração, IP |
| `ZAIG_FORA` | quem saiu do caminho: o agente, o usuário, o achado do Raio-X e o que a Central fez ou faria |
| `ZAIG_CONFIG` | a configuração: o modo do bloqueio (desligado, avisar, bloquear), a simulação e os dias de guarda |

- **A guarda:** o registro e a lista de quem saiu do caminho ficam 30 dias, como o Raio-X. A limpeza roda a cada `initialize` e na ronda.
- **Os limites, regra geral:**
  - lista de alvos vazia libera nada; `*` libera tudo; aceita padrão com `*` (ex.: `T00*`, `Z*`);
  - máximo de linhas 0 vale o padrão do produto, 100; chamadas por hora 0 vale 60. Nunca existe "sem limite";
  - o orçamento conta as chamadas permitidas dos últimos 60 minutos, por agente e por ferramenta;
  - horário em branco nos dois campos é sem restrição.

### 2.5 O catálogo inicial: só leitura

| Ferramenta MCP | O que faz | O limite que vale | A autorização do SAP conferida |
|---|---|---|---|
| `sap_ler_tabela` | lê linhas de uma tabela transparente, com filtro por campo | a tabela na lista; máximo de linhas | a da tabela (`VIEW_AUTHORITY_CHECK`: `S_TABU_NAM` ou `S_TABU_DIS`) |
| `sap_descrever_tabela` | os campos de uma tabela no dicionário | a tabela na lista | `S_DEVELOP`, exibir |
| `sap_ler_fonte` | o código ativo de um programa, classe ou interface | o nome na lista (ex.: `Z*`); máximo de linhas | `S_DEVELOP`, exibir, com o pacote do objeto |
| `sap_buscar_objeto` | acha objetos do repositório pelo nome | só devolve o que está na lista; máximo de linhas | `S_DEVELOP`, exibir |

- **O filtro de `sap_ler_tabela`** é uma lista de condições (campo, operador, valor), nunca um texto SQL livre: assim o agente não escapa da lista de tabelas com uma subconsulta.
- **O campo mascarado** não entra no `SELECT`: o dado não sai do banco. Ele também não pode ser usado em filtro, para o agente não descobrir o valor por tentativa.

### 2.6 Os perfis pré-definidos

Gravados na instalação pela classe `ZCL_AIG_INSTALAR`. O cliente adapta pelo app; a instalação pode rodar de novo e nunca sobrescreve o que ele mudou.

| Perfil | O que libera |
|---|---|
| **Consulta** (`CONSULTA`) | `sap_ler_tabela` e `sap_descrever_tabela` em `T001, T001W, T005T, T006A, MARA, MAKT, KNA1, LFA1`; máscara em `STCD*, STCEG, TELF*, TELTX, TELX1, STRAS, PSTLZ, PFACH, ADRNR, NAME2, NAME3, NAME4, SMTP_ADDR, BANKN, BANKL, IBAN`; 100 linhas; 60 chamadas por hora |
| **Desenvolvedor em DEV** (`DESENVOLVEDOR`) | `sap_ler_fonte` e `sap_buscar_objeto` só em `Z*, Y*`; `sap_descrever_tabela` em tudo; 120 chamadas por hora; nenhuma leitura de dado; sem escrita |
| **Bloqueado** (`BLOQUEADO`) | nada: o agente fica no cadastro, mas não entra |

### 2.7 O app

Fiori elements V4 sobre RAP, como o Raio-X. Um app (`ZAIG_CENTRAL`, id `aig.central.agentes`), com abas:

| Aba | O que mostra | O que dá para fazer |
|---|---|---|
| Agentes | os agentes, o perfil, o estado, a validade | criar, alterar, apagar; **Suspender agente** e **Reativar**; ver o endereço e o `mcp.json` |
| Perfis | os perfis e, dentro de cada um, o que ele libera | criar, alterar, apagar; mudar os limites |
| Ferramentas | o catálogo | só ver |
| Chamadas | o registro inteiro | só ver |
| Barradas | só as chamadas barradas | só ver |
| Fora do caminho | os agentes que apareceram no Raio-X | só ver |
| Configuração | o modo do bloqueio (lista de escolha: Desligado, Avisar, Bloquear), a simulação e os dias de guarda | alterar |

- **Quem vê:** quem tem `S_ADMI_FCD` = `AUDD`, a mesma autorização do Raio-X (controle de acesso `ZAIG_CENTRAL`).
- **Quem altera:** quem tem `S_ADMI_FCD` = `AUDA` (a administração da auditoria de segurança). É uma escolha desta versão: quem pode configurar o Security Audit Log pode configurar a Central. [A ESCLARECER: quando o produto ganhar o namespace próprio, trocar por um objeto de autorização do produto.]
- **O que o app confere ao gravar um agente:** o nome, o usuário e o perfil preenchidos; o usuário existe no SAP; o usuário não é de outro agente (é por ele que a porta reconhece o agente); o perfil existe.

### 2.8 O bloqueio de quem sai do caminho

A classe `ZCL_AIG_BLOQUEIO` cruza os achados gravados do Raio-X (`ZRIEVO_ACHADO`) com os agentes da Central. O usuário técnico de um agente só deveria aparecer no endereço MCP. Se ele aparece no Raio-X por outro caminho, está **fora do caminho**.

As regras do Raio-X que contam como "outro caminho": `L03` (leitura genérica de tabela), `L04` (ferramenta de desenvolvimento), `L08` (download), `L09` (SE16 e parecidas), `L10` (SQL pelo ADT), `L11` (leitor de tabela por RFC), `L13` e `L14` (código executado ou criado pelo ADT), `L15` (código por RFC), `L16` (OData) e `L18` (cadência de robô no SAP GUI). Ficam de fora as que o próprio caminho MCP pode acender ou que não são uso por fora: `L01`, `L02`, `L06`, `L07`, `L12` e `L17`. [A ESCLARECER: se esta lista deve virar configuração do cliente.] Desde 25/11/2026 é a regra F01 do catálogo único (a R19 de antes).

| Modo | O que a Central faz |
|---|---|
| Desligado (padrão) | nada |
| Avisar | grava em `ZAIG_FORA` |
| Bloquear | grava, suspende o agente na Central e trava o usuário (`BAPI_USER_LOCK`) |

As travas que não dependem de configuração:
- só trava usuário que está cadastrado como agente;
- nunca trava usuário de pessoa (tipo diálogo), usuário padrão da SAP (`SAP*`, `DDIC`, `TMSADM`, `EARLYWATCH`) nem o usuário que roda a ronda: nesses casos só suspende o agente e diz por quê;
- com a simulação ligada, grava o que faria e não muda nada. A instalação deixa a simulação ligada;
- no laboratório (licença com a marca `RIEVO-LAB`), a simulação é forçada pelo código;
- o achado que já teve ação de verdade não gera ação de novo: reativar o agente depois de olhar o caso não o derruba na ronda seguinte.

O programa `ZAIG_CENTRAL_RONDA` roda o cruzamento e a limpeza; é para agendar de hora em hora, depois da coleta do Raio-X. **Não está agendado**: o modo é "desligado".

## 3. Os objetos

Todos no pacote `ZAIG`, na ordem `S4HK914283` (aberta, não liberada). O fonte de cada um está em `tecnico/central-de-agentes/` (49 arquivos), copiado por leitura do que está ativo no S/4 em 20/11. A contagem de linhas de cada arquivo foi conferida contra o S/4; não houve comparação caractere a caractere. Em caso de diferença, vale o S/4.

| Tipo | Objetos |
|---|---|
| Tabelas | `ZAIG_AGENTE`, `ZAIG_PERFIL`, `ZAIG_FERRAM`, `ZAIG_PERMIS`, `ZAIG_CHAMADA`, `ZAIG_FORA`, `ZAIG_CONFIG` |
| Tabelas de rascunho do app | `ZAIG_AGENTE_D`, `ZAIG_PERFIL_D`, `ZAIG_PERMIS_D`, `ZAIG_CONFIG_D` |
| O servidor MCP | `ZCL_AIG_MCP_HTTP` (o handler), `ZCL_AIG_PORTA` (a decisão e o registro), `ZCL_AIG_FERRAMENTAS` (as quatro ferramentas), o serviço SICF `/sap/bc/zaig/mcp` |
| O bloqueio | `ZCL_AIG_BLOQUEIO`, o programa `ZAIG_CENTRAL_RONDA` |
| A instalação | `ZCL_AIG_INSTALAR` (catálogo, perfis, configuração, serviço SICF), `ZCL_AIG_PUBLICAR` (publica o serviço OData V4 do app) |
| O app, lado SAP | as views `ZR_AIG_AGENTE`, `ZR_AIG_PERFIL`, `ZR_AIG_PERMIS`, `ZR_AIG_CONFIG` (base) e `ZC_AIG_AGENTE`, `ZC_AIG_PERFIL`, `ZC_AIG_PERMIS`, `ZC_AIG_CONFIG`, `ZC_AIG_FERRAM`, `ZC_AIG_CHAMADA`, `ZC_AIG_FORA`; os comportamentos (BDEF) das três raízes e das projeções; as classes `ZBP_AIG_AGENTE`, `ZBP_AIG_PERFIL`, `ZBP_AIG_CONFIG`; `ZCL_AIG_VIRTUAL`; o controle de acesso `ZAIG_CENTRAL`; o serviço `ZUI_AIG_CENTRAL` e o binding `ZUI_AIG_CENTRAL_O4` |
| O app, a tela | `ZAIG_CENTRAL` no repositório UI5 (`tecnico/central-de-agentes/app/webapp/`) |
| A tela, desde 23/11 | as metadata extensions `ZC_AIG_AGENTE`, `ZC_AIG_PERFIL`, `ZC_AIG_PERMIS`, `ZC_AIG_CONFIG`; a ajuda de valores `ZI_AIG_MODO_VH` |
| As provas | `ZCL_AIG_PROVA` (o endpoint), `ZCL_AIG_PROVA_DEV` (o perfil Desenvolvedor e as recusas de entrada), `ZCL_AIG_PROVA_API` (o app pela API), `ZCL_AIG_PROVA_BLOQ` (o bloqueio em simulação), `ZCL_AIG_PROVA_V2` (`SEM_LICENCA` ao vivo), `ZCL_AIG_PROVA_AVISO` (o modo "avisar") e o ABAP Unit de `ZCL_AIG_PORTA` |

**Sobra:** `ZCL_AIG_PACOTE`, em `$TMP`, o ajudante que criou o pacote. Apagar pede a sua aprovação no Speed Up desktop.

## 4. Como o cliente usa

1. **Instalar.** Importar a ordem e rodar `ZCL_AIG_INSTALAR` e `ZCL_AIG_PUBLICAR` (as duas podem rodar de novo sem estragar nada). Ficam prontos o catálogo, os três perfis, a configuração (bloqueio desligado, simulação ligada, 30 dias), o endereço MCP e o serviço do app.
2. **Criar o usuário técnico do agente** no SAP (SU01, tipo sistema ou comunicação), com as autorizações do que ele vai ler. Esse passo é do Basis do cliente; a Central não cria usuário.
3. **Cadastrar o agente** no app: o id, o nome, o dono, o usuário técnico, o perfil e a validade.
4. **Copiar o trecho do `mcp.json`** da página do agente para o cliente MCP, pondo o usuário e a senha no cabeçalho.
5. **Adaptar o perfil**, se precisar: abrir o perfil, editar a linha da ferramenta (as tabelas, os campos mascarados, as linhas, as chamadas por hora, o horário) ou criar um perfil novo.
6. **Acompanhar** nas abas Chamadas e Barradas.
7. **Suspender** um agente com um clique; ele para na chamada seguinte.
8. **Ligar o aviso ou o bloqueio**, se quiser: na aba Configuração, o modo "Avisar" ou "Bloquear", e agendar o `ZAIG_CENTRAL_RONDA`. Para o bloqueio agir de verdade, desligar a simulação.

Para o primeiro teste com um cliente MCP de verdade, o passo a passo de uma página é o [MANUAL_CLIENTE_MCP_CENTRAL.md](MANUAL_CLIENTE_MCP_CENTRAL.md): o usuário técnico e o papel mínimo na SU01 e na PFCG, o agente no app, o comando do Claude Code e as perguntas da prova.

## 5. A prova de cada parte

Tudo rodou no S/4 de teste em 20/11/2026, como `RXTIEZZI`, cadastrado como o agente `AGENTE-TESTE` (perfil `CONSULTA`). Nenhum usuário foi criado e nenhuma senha foi usada: as chamadas MCP foram feitas de dentro do SAP, pelo ICF (`cl_http_client=>create_internal`). O número entre parênteses é a evidência no Speed Up.

### 5.1 A instalação (`evi_9da5b6d4`)

`ZCL_AIG_INSTALAR` gravou as 4 ferramentas, os 3 perfis com as 5 permissões e a configuração, e criou os nós SICF `zaig` e `mcp`, ativos.

### 5.2 O endpoint MCP: `ZCL_AIG_PROVA`, 13 passos, todos passaram (`evi_30434c72`)

| Passo | O que foi pedido | O que voltou |
|---|---|---|
| 1 | `initialize` | protocolo `2025-06-18`, servidor `sap-central-de-agentes`, agente e perfil reconhecidos |
| 2 | `notifications/initialized` | HTTP 202, sem corpo |
| 3 | `tools/list` | só `sap_descrever_tabela` e `sap_ler_tabela`; `sap_ler_fonte` não aparece |
| 4 | **permitida:** `sap_ler_tabela` na `T001` | 3 linhas |
| 5 | **barrada, ferramenta fora do perfil:** `sap_ler_fonte` | erro `-32602`, `FERRAMENTA_FORA_DO_PERFIL` |
| 6 | **barrada, tabela fora da lista:** `USR02` | `isError: true`, `ALVO_FORA_DA_LISTA` |
| 7 | máscara: `KNA1` pedindo `STCD1` e `TELF1` | 2 linhas só com `KUNNR` e `LAND1`; os dois campos listados como mascarados |
| 8 | barrada: filtro pelo campo mascarado `STCD1` | `CAMPO_MASCARADO` |
| 9 | permitida: `sap_descrever_tabela` na `T001W` | 68 campos |
| 10 | **barrada, agente suspenso** | erro `-32001`, `AGENTE_SUSPENSO`, com o motivo |
| 11 | permitida: a última dentro do orçamento | 1 linha (`T005T`, Brasil) |
| 12 | **barrada, orçamento estourado** | `ORCAMENTO_ESTOURADO`: "já fez 8 chamadas na última hora; o perfil libera 8" |
| 13 | `GET` | HTTP 405 |

O registro da rodada, lido da `ZAIG_CHAMADA` (11 linhas; a notificação e o `GET` não geram registro):

```
13:27:37 AGENTE-TESTE initialize                         resultado=P
13:27:37 AGENTE-TESTE tools/list                         resultado=P linhas=2
13:27:37 AGENTE-TESTE tools/call sap_ler_tabela  T001    resultado=P linhas=3
13:27:37 AGENTE-TESTE tools/call sap_ler_fonte   ZCL_AIG_PORTA resultado=B FERRAMENTA_FORA_DO_PERFIL
13:27:37 AGENTE-TESTE tools/call sap_ler_tabela  USR02   resultado=B ALVO_FORA_DA_LISTA
13:27:37 AGENTE-TESTE tools/call sap_ler_tabela  KNA1    resultado=P linhas=2
13:27:37 AGENTE-TESTE tools/call sap_ler_tabela  KNA1    resultado=B CAMPO_MASCARADO
13:27:37 AGENTE-TESTE tools/call sap_descrever_tabela T001W resultado=P linhas=68
13:27:37 AGENTE-TESTE tools/call sap_ler_tabela  T001    resultado=B AGENTE_SUSPENSO
13:27:37 AGENTE-TESTE tools/call sap_ler_tabela  T005T   resultado=P linhas=1
13:27:37 AGENTE-TESTE tools/call sap_ler_tabela  T001    resultado=B ORCAMENTO_ESTOURADO
```

Cada chamada levou de 4 a 31 milissegundos.

### 5.3 O perfil adaptado e as ações, pela API do app: `ZCL_AIG_PROVA_API` (`evi_7a4c46ed`)

A classe usa o mesmo business object RAP que a tela usa.

| Passo | O que voltou |
|---|---|
| Antes de adaptar: `sap_ler_tabela` na `T005U` | barrada, `ALVO_FORA_DA_LISTA` |
| Adaptar o perfil `CONSULTA` pela API: pôr `T005U` na lista | gravado, sem falha |
| Depois: a mesma chamada | permitida, 3 linhas (os estados do Brasil: AC, AL, AM) |
| Ação "Suspender agente" | estado `S`, motivo "Suspenso por RXTIEZZI em 20.11.2026."; o MCP barra com `AGENTE_SUSPENSO` |
| Ação "Reativar" | estado `A`; o MCP libera |

O perfil `CONSULTA` ficou adaptado: a lista dele agora tem a `T005U`. O servidor MCP mudou sem tocar em código.

### 5.4 O perfil Desenvolvedor e as recusas de entrada: `ZCL_AIG_PROVA_DEV`, 12 passos, todos passaram (`evi_0a87bf32`)

A prova troca por instantes o perfil, a validade, o usuário e o horário do agente de teste, e devolve tudo ao fim.

| Passo | O que foi pedido | O que voltou |
|---|---|---|
| 1 | `tools/list` no perfil `DESENVOLVEDOR` | `sap_buscar_objeto`, `sap_descrever_tabela` e `sap_ler_fonte`; `sap_ler_tabela` não aparece |
| 2 | permitida: `sap_ler_fonte` da classe `ZCL_AIG_MCP_HTTP` | as linhas 1 a 8 de 34 |
| 3 | permitida: `sap_ler_fonte` do programa `ZAIG_CENTRAL_RONDA` | as linhas 1 a 3 de 11 |
| 4 | barrada: o código da SAP (`CL_HTTP_CLIENT`) | `ALVO_FORA_DA_LISTA`: o perfil só libera `Z*, Y*` |
| 5 | permitida: `sap_buscar_objeto` com `ZCL_AIG*` | as classes da Central, com o pacote |
| 6 | `sap_buscar_objeto` com `CL_HTTP*` | lista vazia: a busca só devolve o que está na lista |
| 7 | barrada: o desenvolvedor pede `sap_ler_tabela` | `FERRAMENTA_FORA_DO_PERFIL` |
| 8 | agente no perfil `BLOQUEADO`: `initialize` | erro `-32001`, `PERFIL_BLOQUEADO` |
| 9 | agente com a validade vencida ontem | `AGENTE_VENCIDO`: "venceu em 19.11.2026" |
| 10 | usuário que não é de nenhum agente | `NAO_E_AGENTE` |
| 11 | barrada: fora do horário do perfil (janela de 01:00 a 02:00) | `FORA_DO_HORARIO` |
| 12 | de volta ao estado da prova | permitida |

### 5.5 O bloqueio em simulação: `ZCL_AIG_PROVA_BLOQ` (`evi_69260906`)

Modo "bloquear", simulação, últimos 7 dias: 67 achados de agente fora do caminho.

| Agente | Usuário | O que o Raio-X pegou | O que a Central faria |
|---|---|---|---|
| `AGENTE-TESTE` | `RXTIEZZI` (pessoa) | 65 achados: SQL pelo ADT (25), leitura genérica de tabela (12), leitor por RFC (10), código criado (8) e executado (7) pelo ADT, OData (2), SE16 (1) | "suspenderia o agente; **não travaria** o usuário RXTIEZZI: é usuário de pessoa (diálogo)" |
| `AGENTE-SIMULADO` | `ZKA_CAP_NF` (técnico) | 2 achados de OData | "suspenderia o agente **e travaria** o usuário ZKA_CAP_NF" |

- **Nada mudou de verdade:** o `UFLAG` dos dois usuários na `USR02` era 0 antes e depois, e o estado dos agentes ficou igual.
- **O agente simulado:** para mostrar o caso "travaria", a prova cadastrou por instantes um agente com um usuário técnico que já existe e já aparece no Raio-X (`ZKA_CAP_NF`), no perfil `BLOQUEADO`, e apagou o cadastro ao fim. As 2 linhas dele ficaram na lista "Fora do caminho", marcadas como simulação.

### 5.6 O serviço do app

- **Publicado por ABAP** (`ZCL_AIG_PUBLICAR`, `evi_66c978ef`): o serviço atribuído ao grupo e o grupo publicado no alias `LOCAL`, pelas fachadas da SAP (`/IWBEP/CL_V4_COF_FACADE` e `/IWFND/CL_V4_COF_FACADE`). Não precisou das telas `V4_ADMIN` nem do seu login.
- **Responde pelo OData** (`evi_08e9a710` e seguintes): `Agentes` (com o endereço, o `mcp.json` e os botões que valem para o estado), `Perfis`, `Configuracao`, `ForaDoCaminho` e `Chamadas`.
- **O `$metadata` traz o que a tela usa** (`evi_849c5c0f`): as 7 entidades; a variante de seleção de cada aba (`Todos`, e `Barradas` nas chamadas); a lista e as seções de cada entidade; as ações `suspender` e `reativar`; o id do agente e do perfil como chave que o usuário digita na criação; a ferramenta da permissão como lista de escolha; o usuário do agente em maiúsculas.
- **O app está no repositório UI5** (`evi_4e453a9a`) e é servido em `/sap/bc/ui5_ui5/sap/zaig_central/` (`evi_5e9a107a`).

### 5.7 O teste unitário da porta: 11 testes, todos passaram (23/11, `evi_e9c232cb`)

O ABAP Unit de `ZCL_AIG_PORTA` (`zcl_aig_porta.clas.testclasses.abap`) roda sozinho, sem tocar no banco:
- **as tabelas da Central e a `T001`** são dublês (`CL_OSQL_TEST_ENVIRONMENT`): cada teste parte de um agente, um perfil e uma ferramenta de teste;
- **a licença** é trocada por uma `TEST-SEAM` só na linha da conferência;
- **a autorização do SAP** é cortada pelo dublê de `AUTHORITY-CHECK` do próprio ABAP Unit (`CL_AUNIT_AUTHORITY_CHECK`). O usuário continua o mesmo, mas, naquele teste, fica sem nenhuma autorização.

Cada conferência tem um caso que passa e um que barra:

| Teste | Passa quando | Barra com |
|---|---|---|
| `C01_LICENCA` | a licença é válida | `SEM_LICENCA` |
| `C02_E_AGENTE` | o usuário é o de um agente | `NAO_E_AGENTE` |
| `C03_ESTADO` | o agente está ativo | `AGENTE_SUSPENSO` |
| `C04_VALIDADE` | dentro da validade | `AGENTE_VENCIDO` (venceu ontem) |
| `C05_PERFIL` | o perfil libera algo | `PERFIL_BLOQUEADO` |
| `C06_FERRAMENTA` | a ferramenta é do perfil | `FERRAMENTA_FORA_DO_PERFIL` |
| `C07_HORARIO` | sem horário | `FORA_DO_HORARIO` (uma janela que não contém agora) |
| `C08_ALVO` | a tabela está na lista | `ALVO_FORA_DA_LISTA` |
| `C09_ORCAMENTO` | a 1ª e a 2ª de 2 por hora | `ORCAMENTO_ESTOURADO` na 3ª |
| `C10_AUTORIZACAO` | o usuário tem a autorização | `SEM_AUTORIZACAO_SAP` |
| `REGISTRO_GRAVA_O_MOTIVO` | as duas chamadas no registro, a barrada com o motivo e o alvo pedido | |

### 5.8 A licença e o modo "avisar", ao vivo (23/11)

- **`SEM_LICENCA`** (`ZCL_AIG_PROVA_V2`, `evi_59e0c5cb`):
  - a chave instalada foi trocada por uma inválida por um instante e o MCP respondeu `-32001`, "sem licença válida: a assinatura da chave não confere";
  - a chave original voltou na mesma rodada, e a conferência da licença do Raio-X voltou a dizer "válida até 31/12/2027" (`evi_ffd7e57b`);
  - a prova roda fora dos minutos 00 a 10, quando a coleta do Raio-X confere a licença.
- **Achado de teste:** a chamada interna (`create_internal`) roda na mesma sessão da classe de prova, e a conferência da licença guarda o resultado na sessão. Por isso a prova da licença roda sozinha. Num cliente de verdade, cada chamada HTTP é uma sessão nova.
- **O modo "avisar"** (`ZCL_AIG_PROVA_AVISO`, `evi_1599846b`):
  - 27 achados de agente fora do caminho nos últimos 7 dias, todos gravados no modo "avisar", nenhuma ação executada;
  - para o agente simulado, o texto gravado foi "usou o SAP por fora do endereço MCP. Nada foi alterado.";
  - o usuário e o estado dos agentes ficaram iguais antes e depois.
- **O endpoint de novo, com a licença de volta** (`ZCL_AIG_PROVA`, `evi_8ffd4b3a`): os 13 passos passaram.

### 5.9 A tela: a lista de escolha e a metadata extension (23/11)

- **O modo do bloqueio** virou lista de escolha (Desligado, Avisar, Bloquear), pela ajuda de valores `ZI_AIG_MODO_VH`. O `$metadata` traz a lista de valores fixos e o texto no lugar da letra (`evi_1247b273`).
- **As anotações de tela das quatro entidades de edição** (agente, perfil, permissão, configuração) saíram das views para as metadata extensions `ZC_AIG_AGENTE`, `ZC_AIG_PERFIL`, `ZC_AIG_PERMIS` e `ZC_AIG_CONFIG`. O `$metadata` seguiu com as mesmas listas e seções.
- A tela em si não foi aberta depois da mudança: o login do Chrome expirou.

## 5b. A Central 3.0: os cartões, a ficha 360 e o assistente (25/11/2026)

O Renato deu nota 3 para as telas em lista do Fiori elements: sem visual e sem guia. A Central passou a ser um app UI5 próprio, no padrão da Visão geral (`tecnico/visao-geral/app`), com o mesmo serviço `ZUI_AIG_CENTRAL` (RAP) por trás. As regras, o draft e as ações continuam no SAP.

**A lista** (`#AigCentralAgentes-manage`)
- Os números de cima: agentes ativos, fora da política em 7 dias, chamadas em 7 dias, os que vencem em 30 dias e os agentes do produto. Clicar num número filtra a lista.
- Um cartão por agente (as IAs de fora e os seis do produto): o estado (ativo, suspenso, vencido, ligado, em construção) e a conformidade dos 7 dias em cor, a política, o dono, o usuário SAP e a validade, e as chamadas e as barradas da semana. Primeiro vêm os que estão fora da política.
- O filtro (todos, fora da política, IAs de fora, agentes do produto, vencendo) e a busca por nome, dono ou usuário.

**A ficha 360** (um clique no cartão)
- No topo: as chamadas e as barradas em 7 dias, os dias fora da política em 30 dias e a validade em dias (ou, no agente do produto, se a conta de IA está cadastrada).
- O uso por dia, num gráfico de colunas com as permitidas e as barradas, em 7 ou 30 dias.
- A política em frases (de `ZCL_AIG_POLITICA`), com o atalho para o Guardrails MCP.
- A conformidade dos últimos 7 e 30 dias (`ZC_AIG_AG_PERIODO`).
- A conexão: o endereço da porta, o usuário técnico e o arquivo MCP pronto para copiar; no agente do produto, a IA, o modelo, a conta e os tetos.
- "O que ele está fazendo": os temas da investigação (`ZUI_AIG_INVEST`, os `Trabalhos` do sujeito), com o risco, e os atalhos para a investigação (`#AigInvestigacao-display?sujeito=<agente>`) e para o Monitor MCP (`#AigMonitor-analyze`).
- As últimas chamadas barradas: o que pediu e o que a porta respondeu.
- As ações: Editar (o draft do RAP: Edit, a mudança, o Activate, que roda as validações), Suspender e Reativar; no agente do produto, Trocar a IA e Testar conexão.

**O assistente "Novo agente (guiado)"**
- Os passos: o tipo (IA de fora ou agente do produto), quem é e quem responde por ele, o usuário SAP, a política (com a recomendação de começar pela CONSULTA e as frases da escolhida), a validade (30 dias, 90 dias ou até o fim do ano), a conexão e a revisão.
- Na conexão, a IA de fora recebe o arquivo MCP pronto. O agente do produto recebe a IA, o modelo e o "Testar conexão".
- Cada passo só libera o seguinte quando está completo. O usuário já usado por outro agente é avisado na hora ("um usuário técnico é de um agente só").
- Ao gravar, o app cria o rascunho e o ativa. Se o SAP recusar, o rascunho é descartado e a mensagem volta para a tela.

**O que mudou no SAP**

| Objeto | O que é |
|---|---|
| `ZR_AIG_AGENTE`, `ZC_AIG_AGENTE` | As associações `_Periodos`, `_Dias` (a `ZC_AIG_CONFORMIDADE`) e `_Barradas` (a `ZC_AIG_CHAMADA` barrada), e os elementos virtuais `PoliticaNome`, `PoliticaFrases`, `LinkInvestigacao`, `LinkMonitor`, `TextoInvestigacao`, `TextoMonitor` |
| `ZCL_AIG_VIRTUAL` | Calcula as frases da política e os atalhos. O pedido dos campos de origem passou de `APPEND` para `INSERT INTO TABLE`: a tabela é ordenada, e o `APPEND` derrubava o serviço (ITAB_ILLEGAL_SORT_ORDER) |
| `ZI_AIG_AG_PER_U`, `ZC_AIG_AG_PERIODO` | Cada agente nos últimos 7 e 30 dias: as chamadas, as barradas, os dias fora e os dias com uso |
| `ZR_AIG_AG_CAD`, `ZC_AIG_AG_CAD` (com o BDEF), `ZBP_AIG_AG_CAD` | Os agentes do produto viraram objeto RAP (managed, sem draft). As ações `trocarIa` (a IA, o modelo e os tetos, com o parâmetro `ZA_AIG_TROCAR_IA`) e `testarConexao` (uma chamada mínima à IA, com 5 tokens; a resposta volta em mensagem, sem a chave). A validação `conferirIa` aceita só ANTHROPIC ou SAPHUB, exige o modelo, 1 a 50 passos e pelo menos 1.000 tokens por dia. A conta aparece como "Cadastrada" ou "Não cadastrada", e o segredo nunca sai da `ZAIG_AG_CHAVE` |
| `ZI_AIG_IA_VH`, `ZI_AIG_MODELO_VH` | As listas de escolha da IA e do modelo |
| `ZAIG_CENTRAL` (DCL), `ZUI_AIG_CENTRAL` | O acesso aos objetos novos e as entidades `Periodos`, `IaValores` e `ModeloValores` |
| `ZCL_AIG_APPS_INDICE` | Recalcula o índice UI5 dos cinco apps da área e limpa os caches do launchpad. Substitui a `ZCL_AIG_UI5_INDICE`, que caía com HTTP 500, porque a lista do relatório ia para a tela |
| `ZCL_AIG_CACHE_SERVICOS` | Limpa o cache do ICM. Depois de mudar uma CDS ou uma anotação, o launchpad pede o `$metadata` com o mesmo `sap-context-token`, e o ICM devolvia a cópia velha |
| App `ZAIG_CENTRAL` 3.0 | UI5 próprio (`app/webapp`, com o `preload.js` que gera o `Component-preload.js`); deixou de ser Fiori elements |

**A prova (25/11/2026, no Chrome do Alienware):**
- a lista com os dez agentes em cartões;
- a ficha 360 do `CLAUDE-CODE-TESTE`: 5 chamadas e 2 barradas em 7 dias, fora da política, o gráfico com o 25/11, a política CONSULTA em frases, os temas da investigação (uso acima do normal, a consulta de KNA1/LFA1/BSEG) e as duas barradas (USR02 e BSEG);
- o agente `COPILOT-VENDAS` criado pelo assistente. O `RXTIEZZI`, pedido para a prova, foi recusado na hora por já ser do `AGENTE-TESTE`, e a prova seguiu com o `ADS_AGENT`, um usuário de sistema que não chama a porta;
- o agente editado (o dono) e suspenso pela ficha, conferido na `ZAIG_AGENTE` (estado S);
- o Investigador trocado para `claude-opus-5-5` e de volta para `claude-sonnet-5-5`;
- o "Testar conexão" respondendo que a conta ANTHROPIC não está cadastrada e apontando o `ZAIG_AG_CONTA`.

**O que falta**
- Um usuário técnico próprio para o `COPILOT-VENDAS`: criar o usuário na SU01 é passo do Basis. Até lá, o agente fica suspenso e com o `ADS_AGENT`.
- O "Testar conexão" com a conta cadastrada: depende de o Renato digitar a chave no `ZAIG_AG_CONTA`.
- A `ZCL_AIG_UI5_INDICE` ficou com uma escrita sem resultado confirmado no Speed Up, e o fonte novo não foi para o SAP. Ela fica sem uso; quem recalcula agora é a `ZCL_AIG_APPS_INDICE`.

## 6. O que falta e o que não foi provado

### O que depende do Renato

1. **Entrar no S/4 no Chrome** (o login de 20/11 expirou em 23/11), na aba que fica aberta com o endereço do app:
   `https://ndc-s4hana.opus-idc.com.br:8100/sap/bc/ui5_ui5/sap/zaig_central/index.html?sap-client=250`
   Com o login, a IA testa e corrige a edição pela tela.
2. **O usuário técnico de teste** para o cliente MCP de verdade: o passo a passo está no [MANUAL_CLIENTE_MCP_CENTRAL.md](MANUAL_CLIENTE_MCP_CENTRAL.md). O Renato autorizou em 23/11/2026; o `ZAIG_MCP_TST` (tipo sistema) foi criado já bloqueado, e o papel `ZAIG_MCP_CONSULTA` (perfil `ZAIG_MCP_C`, provado em `USR10` e `UST04`) foi montado e atribuído a ele na PFCG, pelo Speed Up, na mesma data. Falta, do Renato ou do Basis, só a senha e o desbloqueio na SU01.

### Não provado

- **A edição pela tela.** A lista e a página do agente abriram no Chrome em 20/11. Criar, editar e apagar agente e perfil, a tabela de permissões dentro do perfil, Suspender e Reativar pelos botões e mudar a Configuração ainda não foram feitos pela tela. As mesmas ações foram provadas pela API do app (seção 5.3), que é o mesmo business object que a tela usa.
- **Um cliente MCP de verdade** (Claude, Copilot) por HTTPS com usuário e senha: as chamadas foram feitas de dentro do SAP.
- **O bloqueio de verdade.** A trava (`BAPI_USER_LOCK`) nunca rodou, por decisão: neste S/4 só simulação.
- **`SEM_AUTORIZACAO_SAP` ao vivo, com um usuário de verdade.** O `RXTIEZZI` tem `SAP_ALL` e nunca cai nela. A recusa está provada no teste unitário (seção 5.7): o mesmo usuário, com as autorizações cortadas pelo dublê de `AUTHORITY-CHECK` do próprio ABAP Unit. A prova ao vivo vem com o usuário técnico do manual, que só lê as tabelas do perfil.

### Falta fazer

- **O tile no FLP**: o atalho `AigCentralAgentes-manage` e o tile entraram no catálogo "AI Governance" em 23/11 (classe `ZCL_AIG_FLP_INSTALAR`), e o launchpad resolve o atalho (`ZCL_AIG_FLP_PROVA`). Falta abrir na tela: `https://ndc-s4hana.opus-idc.com.br:8100/sap/bc/ui2/flp?sap-client=250#AigCentralAgentes-manage`. O detalhe está em [o app do Raio-X, seção "O tile resolvido"](RAIOX_APP_FIORI.md).
- **A licença própria.** A Central usa a conferência do Raio-X (`ZCL_RIEVO_RAIOX_LICENCA=>conferir`). [A ESCLARECER: a Central entra na mesma chave do Raio-X, ou tem chave própria?]
- **As ferramentas de escrita**, com a aprovação humana do protótipo do Portão: ficaram fora da versão 1, por decisão.
- **Agendar a ronda** quando o cliente ligar o aviso ou o bloqueio.
- **As anotações das três views só de leitura** (`ZC_AIG_FERRAM`, `ZC_AIG_CHAMADA`, `ZC_AIG_FORA`) seguem dentro das views; as quatro de edição já têm metadata extension.
- **O teste unitário dos comportamentos do app** (as validações e as ações de `ZBP_AIG_*`). A porta já tem o dela.

## 7. As escolhas desta construção

| Escolha | Por quê |
|---|---|
| O endereço é `/sap/bc/zaig/mcp`, não `/sap/zaig/mcp` | Debaixo de `/sap/bc` o serviço herda o logon padrão do SAP e fica onde o Basis espera achar serviço de cliente |
| O modo do bloqueio é um só, do sistema, e não por agente | É um interruptor só para o cliente: "desligado por padrão, o cliente liga" |
| A chave do agente e do perfil é o id que o cliente digita | O id aparece no registro, no Raio-X e no `mcp.json`: precisa ser legível |
| As anotações de tela das entidades de edição estão nas metadata extensions; as das três views só de leitura seguem nas views | A régua do Fiori pede a metadata extension. As três views de leitura não têm projeção transacional e mudam pouco; passam na próxima volta |
| A ajuda de valores do modo é uma view com os três valores, sem domínio | O Speed Up não cria domínio neste S/4 sem tropeçar no idioma; a view dá a mesma lista fixa |
| A licença tem uma `TEST-SEAM` na porta | É a única forma de o teste unitário passar pelos dois lados da licença sem mexer na chave instalada |
| Alterar pede `S_ADMI_FCD` = `AUDA` | Não dá para criar objeto de autorização próprio pelo Speed Up, e quem administra a auditoria é o dono natural da Central |
| Nunca existe "sem limite" de linhas ou de chamadas | Zero vale o padrão do produto. Quem quer mais escreve o número |
| O erro de quem não pode entrar vale para todo método, inclusive o `initialize` | O agente suspenso não descobre nem a lista de ferramentas |

## Histórico de versões

| Versão | Data | O que mudou |
|---|---|---|
| 1.0 | 20/11/2026 | O desenho e a primeira versão construída e provada no S/4 de teste |
| 1.1 | 23/11/2026 | O modo do bloqueio como lista de escolha; as metadata extensions das entidades de edição; o teste unitário da porta (10 conferências, cada uma com um caso que passa e um que barra); as provas ao vivo de `SEM_LICENCA` e do modo "avisar"; o manual do cliente MCP de verdade; o que depende do Renato |
| 1.2 | 25/11/2026 | A Central 3.0 (a seção 5b): os cartões, a ficha 360, o assistente "Novo agente (guiado)", os agentes do produto como objeto RAP com "Trocar a IA" e "Testar conexão", e a limpeza dos caches |
