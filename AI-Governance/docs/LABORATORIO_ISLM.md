# Laboratório ISLM: o agente no S/4 pelo ABAP AI SDK

O setup do caminho 2 da [decisão de 25/11](decisoes/2026-11-25-o-agente-roda-dos-dois-jeitos-fora-com-a-llm-pela-api-e-no-s.md): o agente roda dentro do S/4 pelo ISLM, com o modelo no SAP AI Core. Aqui ficam as notas, o que foi feito no S/4 da RIEVO, o que falta e as premissas que o cliente precisa cumprir. A pesquisa do caminho está em [IA & Agentes por dentro](apps/IA_E_AGENTES.md), seção 1.6.

**Onde estamos (25/11/2026):** a nota pré-requisito 3491432 está implementada; as notas 3490653 e 3513374 estão **paradas no pacote TCI**, que o S/4 não consegue baixar sozinho. O próximo passo é do Renato (seção 3).

## 1. As notas, lidas no SNOTE do S/4 da RIEVO

O S/4 de teste: `S4H`, mandante 250, S4CORE 108 (S/4HANA 2023), SAP_BASIS 758 **SP00**, SAP_UI 758 **SP00** (a CVERS, evi_63e622ad4df5495faaab0bdd0ba84b07). A leitura é das tabelas do Note Assistant (CWBNTHEAD, CWBNTCI, CWBCIHEAD, CWBCIVALID, CWBCIDPNDC, CWBCIOBJ, CWBDEHEAD) e do texto da nota no SNOTE (evi_13bf2e4c7f394c1798e104f7111db81d, evi_349d0401283f4a90b006884971472773).

| Nota | Versão | Componente | O que é | Instrução para o 758 | TCI? |
|---|---|---|---|---|---|
| 3491432 | 1 | BC-UPG-NA | Correção do próprio SNOTE: erro "Object cannot be created again..." quando o objeto nasce na mesma nota | 2 instruções comuns (CL_CWB_DWB_OBJECT_TLOG, CL_CWB_OBJECT_TLOG, CL_SVRS_CONFIG_TLOGO, IF_CWB_DWB_OBJECT) | Não |
| 3490653 | 2 | BC-ISM | ISLM support for custom Gen AI scenario | SAP_BASIS: pacote `SAPK75800PCPSAPBASIS`; SAP_UI: pacote `SAPK758001CPUIBAS001` | **Sim** (2 pacotes) |
| 3513374 | 3 | BC-AI-GEN-SDK | Generative AI SDK for On-Premise and Private Edition (o ABAP AI SDK) | SAP_BASIS: pacote `SAPK75800XCPSAPBASIS` | **Sim** |

**Os pré-requisitos e as dependências (a ordem):**
1. **3491432** (pré-requisito das instruções da 3490653 no SAP_BASIS 758);
2. **3490653** (o texto da 3513374 manda implementá-la antes: "ISLM Note 3490653 is a prerequisite for the AI SDK");
3. **3513374** (a instrução 1526491 depende da 1615700, da 3490653).

O SNOTE monta essa fila sozinho ao implementar a 3513374. No 756 e no 757 entra também a 3117071, que no 758 não se aplica.

**Validade:** as instruções valem para o SAP_BASIS 756, 757 e 758; no 758, do SP00 ao **SP02** (`SAPK-75802INSAPBASIS`); no SAP_UI 758, até o SP02 (`SAPK-75802INUIBAS001`). Do SP03 em diante o SDK vem de série. **Servem para o S4CORE 108 sem SP**: o 108 roda no SAP_BASIS 758, e o SP00 está dentro da faixa. Não há SP mínimo: o mínimo é o SP00 do 758 (ou o do 756/757).

**TCI:** as duas são TCI (Transport-Based Correction Instruction). O texto da 3513374 manda habilitar o SNOTE para TCI pela nota 2187425 (o guia de habilitar o SNOTE para notas assinadas e TCI). Este S/4 já importou um TCI antes (`SAPK10700HCPS4CORE`, em 23/02/2024, na PAT03), então o TCI está habilitado; o que falta é o arquivo do pacote.

**As atividades manuais:** nenhuma instrução tem atividade manual marcada (CWBCIHEAD-MANUAL_ACTIVITY vazio). O que vem depois das notas é configuração, não atividade da nota (seção 4): o bgRFC, o conteúdo Fiori, o OAuth com o AI Core e o cenário.

**Notas que o tutorial da SAP cita e o S/4 não tem baixadas:** 3668194, 3682148 e 3700379 (o [tutorial de preparação](https://developers.sap.com/tutorials/abap-islm-setup-prepare.html)). Elas não estão no SNOTE deste S/4 e entram depois da fila acima.

## 2. O que foi feito no S/4 da RIEVO

- **Ordem de transporte:** `S4HK914365` "AI Governance: laboratório ISLM, notas 3513374 e 3490653" (tarefa `S4HK914366`), criada no SNOTE em 25/11/2026 pelo RXTIEZZI.
- **3491432: implementada** (CWBNTCUST: NTSTATUS A, PRSTATUS **E**), com os objetos ativados (evi_6665ecf70bc84f34a4258aac532d4a1c).
- **3490653 e 3513374: paradas** (NTSTATUS I, PRSTATUS **N**). O SNOTE respondeu: "SAPK75800PCPSAPBASIS von Hinweis 0003490653 ist nicht verfügbar" e "Failed to execute current sub-queue". As notas e as instruções já estão gravadas na tarefa S4HK914366, à espera do pacote.
- **Por quê:** a conexão do S/4 com a SAP não funciona. O SNOTE avisou "O envio HTTP falhou para: COMM_FAILURE" e "Conexão ao SAP Backbone impossível". Os destinos existem (`SAP-SUPPORT_NOTE_DOWNLOAD`, `SAP-SUPPORT_PARCELBOX`, `SAP-SUPPORT_PORTAL`), mas não alcançam a SAP. Sem o backbone, o SNOTE não baixa o TCI.

**A prova, hoje:**

| O que | Esperado | Hoje |
|---|---|---|
| CWBNTCUST 3490653 | PRSTATUS E | N (parada no TCI) |
| CWBNTCUST 3513374 | PRSTATUS E | N (parada no TCI) |
| TADIR `CL_AIC_ISLM_COMPL_API_FACTORY` e cia. | existem | não existem |
| As transações do ISLM | abrem | `F4469` (Intelligent Scenarios) e `F4470` (Intelligent Scenario Management) existem na TSTC; a SNOTE e a SBGRFCCONF também |

## 3. O passo do Renato: os três pacotes TCI

> **[PASSO DO RENATO]** Baixar os pacotes exige o S-user. A IA não entra no SAP for Me.

1. Abra cada nota no SAP for Me e, na seção "Correction Instructions" (ou "Support Packages & Patches"), baixe o arquivo `.SAR` do TCI do SAP_BASIS 758 e do SAP_UI 758:
   - https://me.sap.com/notes/3490653 → `SAPK75800PCPSAPBASIS` (SAP_BASIS 758) e `SAPK758001CPUIBAS001` (SAP_UI 758);
   - https://me.sap.com/notes/3513374 → `SAPK75800XCPSAPBASIS` (SAP_BASIS 758).

   Se a página da nota não der o link, procure o nome do pacote em https://me.sap.com/softwarecenter (Software Downloads).
2. Ponha os três `.SAR` numa pasta do PC (por exemplo `%USERPROFILE%\Downloads\TCI-ISLM`) e me diga onde estão.
3. A partir daí é comigo: no SNOTE, o botão **Carregar ICT** (Upload TCI) sobe cada pacote; depois implemento a 3513374 de novo na ordem `S4HK914365`, e o SNOTE importa os TCI pela fila (3490653 e depois 3513374). Se o upload pedir o diálogo de arquivo do Windows, vou pelo SAP GUI desktop do Speed Up com o mouse.
4. Na mesma visita ao SAP for Me, baixe também as notas 3668194, 3682148 e 3700379 (o botão "Download" da nota dá o arquivo para o SNOTE "Carregar nota SAP"), para fechar a lista do tutorial.

**O caminho que dispensa o download à mão:** consertar o backbone (a nota 2836302, os passos guiados para o SNOTE com notas assinadas). Ela pede o usuário técnico de comunicação do S-user nos destinos `SAP-SUPPORT_*` e a saída HTTPS do servidor para a SAP. É passo do Basis do servidor da RIEVO, com o S-user do Renato.

## 4. As premissas do cliente (o que o cliente precisa para o caminho 2)

| # | Premissa | O que é | De quem |
|---|---|---|---|
| 1 | **A versão** | S/4HANA 2021 (SAP_BASIS 756) em diante. No 2021, 2022 e 2023 até o SP02 do SAP_BASIS, por TCI; do 2023 SP03 e no 2025, de série. No S/4HANA Cloud Private Edition, igual. | Cliente (Basis) |
| 2 | **As notas** | 3491432 (no 756 a 758, a correção do SNOTE), 3490653 (ISLM) e 3513374 (o SDK), nessa ordem; depois 3668194, 3682148 e 3700379. O SNOTE habilitado para TCI (nota 2187425) e o backbone funcionando (nota 2836302), ou os `.SAR` baixados à mão do SAP for Me. | Cliente (Basis, com o S-user dele) |
| 3 | **A conta BTP com o AI Core** | Uma subconta BTP com o SAP AI Core no plano **extended** (o plano gratuito não traz o Generative AI Hub), cobrado por token pelos créditos do BTPEA. Uma *resource group* para o S/4. | Cliente (dono do contrato BTP) |
| 4 | **A destination S/4 → AI Core** | A *service key* do AI Core (a URL da API, a URL do token, o client id e o segredo) vira a conexão OAuth 2.0 *client credentials* do S/4 com o AI Core, pelo tutorial `abap-islm-setup-oauth`; o certificado da SAP na STRUST; a saída HTTPS do servidor liberada. | Cliente (Basis + dono do BTP) |
| 5 | **O bgRFC** | Na SBGRFCCONF: o supervisor `BGRFC_SUPERVISOR` e o destino de entrada `ISLM_QBGRFC_INBOUND_DEST`, com o prefixo `ISLM_`. | Cliente (Basis) |
| 6 | **O cenário no ISLM** | No app Intelligent Scenarios (F4469): um cenário *Side-by-Side* de *Generative AI* por agente nosso, com o modelo do cenário (o provedor e o modelo da lista do SDK). No Intelligent Scenario Management (F4470): implantar (cria a implantação no AI Core) e ativar "For All". O cenário é objeto ABAP e vai no nosso pacote ZAIG. | Nós criamos o cenário; o administrador do cliente implanta e ativa |
| 7 | **As autorizações** | O conteúdo Fiori ativado (STC01, task list `SAP_FIORI_CONTENT_ACTIVATION`); o papel `SAP_BR_ANALYTICS_SPECIALIST` para quem administra os cenários; o objeto `S_INTSCN_LM_API` para quem chama o cenário (o usuário técnico do nosso agente); o `S_RFC`/bgRFC para o processamento. | Cliente (segurança) |

**No laboratório da RIEVO, o que cabe ao Renato:**
- **[PASSO DO RENATO]** os três TCI (seção 3);
- **[PASSO DO RENATO]** a conta BTP com o AI Core *extended* e a *service key* (é custo; a [decisão](decisoes/2026-11-25-o-agente-roda-dos-dois-jeitos-fora-com-a-llm-pela-api-e-no-s.md) já diz que o setup é feito). A chave nunca passa pelo chat: ela vai direto na conexão do S/4 ou no cofre do Speed Up;
- **[PASSO DO RENATO]** o papel `SAP_BR_ANALYTICS_SPECIALIST` e o `S_INTSCN_LM_API` no usuário: mexer em papel é dele (a IA não mexe em usuário, papel nem autorização).

O resto (o bgRFC, o conteúdo Fiori, o cenário, o teste de chamada) faço eu no S/4 da RIEVO, depois dos TCI.
