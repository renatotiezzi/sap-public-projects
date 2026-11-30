# Auditoria de produto: como cheguei em cada nota

Entregável: A013

Este documento explica cada nota da [auditoria de produto](AUDITORIA_DE_PRODUTO.md): a régua, a prova de cada célula e o que ficou fora porque é decisão do Renato. Quem constrói pode refazer a conta e contestar qualquer nota com prova.

Feita em 25/11/2026 pela sessão revisora. A licença fica fora da nota ([a decisão](decisoes/2026-11-25-a-licenca-fica-fora-da-nota-do-produto-por-agora.md)).

## Como foi feito: a conferência tripla

Cada achado só entrou depois de passar pelas três conferências:
1. **O código:** li o arquivo e a linha no repositório. Achado de subagente só entrou depois que eu mesmo abri a linha.
2. **O S/4:** onde dava, conferi no S/4 da RIEVO pelo Speed Up. Os `evidenceId` estão no fim.
3. **As decisões:** cruzei com as 33 decisões em `docs/decisoes/`. O achado que pede para mudar algo que o Renato decidiu saiu da lista de correções e foi para a seção "Fora por decisão do Renato".

**O que a conferência tripla derrubou da primeira versão** (25/11, commit fd073cb0):
- **"Nada é instalável":** errado. O pacote ZAIG é transportável (camada ZS4H, unidade HOME, evidência `evi_a714a1f3…`), e o trabalho sobe por ordem de transporte (S4HK914348 e S4HK914283). Dos objetos com "AIG" no `$TMP`, só 3 são nossos: ZCL_AIG_PACOTE, ZCL_AIG_TMP_FONTES e ZCL_AIG_TMP_ATIV. Os outros 7 (ZCDS_SPFLI_MVAIGNACIO, ZVSPFLI_AIGNACIO e afins) são de outra pessoa (evidência `evi_96700273…`).
- **"A chave da IA em secure store ou SM59":** saiu. Pela decisão de 25/11, os agentes rodam no nosso servidor, então a chave não deve morar no SAP do cliente.
- **"Os agentes no ISLM":** saiu da correção. Contradiz a mesma decisão (os agentes rodam fora). Virou pergunta ao Renato.
- **"O registro que falha fecha a porta":** saiu. A decisão de 10/11 diz que o portão não barra por padrão.
- **"Um objeto de autorização Z novo":** trocado. A Central (RAP) já separa ver (`S_ADMI_FCD AUDD`) de mudar (`AUDA`); basta os apps novos seguirem a mesma regra.
- **"A lista de tipos de IA numa tabela de configuração":** tinha saído pela decisão de 12/11, mas **volta**. Em 25/11 o Renato esclareceu que não há restrição a criar tabela Z ("não existe nenhuma restrição a criar tabela Z, ou qualquer coisa assim!"; [a decisão](decisoes/2026-11-25-criar-tabela-z-nao-tem-restricao.md)). A lista sai do controller e vai para a configuração na EF da IA & Agentes.
- **"O teto de linhas sem máximo":** rebaixado a ideia. O teto vem do perfil, que o administrador define; a IA só consegue pedir menos (`zcl_aig_ferramentas`, método `limite`).
- **A licença:** saiu da nota, por decisão.

## A régua

Cada camada vai de 0 a 10:

| Nota | O que significa |
|---|---|
| 0 | Não existe, ou existe sem rodar |
| 2 | Existe, mas é casca: tela ou lista fixa sem a lógica por trás |
| 4 | Funciona no caminho feliz, fora do padrão SAP ou sem prova |
| 6 | Funciona com prova no S/4, com lacunas conhecidas |
| 8 | Padrão SAP, extensível, testado e com prova |
| 10 | Um cliente instala, estende e audita sem falar com a gente |

**As camadas:**
- **Front end:** o app no FLP. Mede o padrão UI5, o i18n, o modelo de dados e os testes de tela.
- **API:** como a tela e a IA falam com o SAP. Mede o OData/RAP ou o handler próprio, o CSRF e a autorização.
- **Back end:** a lógica ABAP. Mede se ela faz o que diz e se é extensível sem mexer no nosso código.
- **Dados:** as tabelas e os CDS. Mede a modelagem: uma tabela por conceito, campos em vez de texto, a standard quando ela serve.
- **Segurança:** a do próprio produto. Mede quem pode ver, quem pode mudar e o que a IA consegue contornar.
- **Testes:** ABAP Unit, QUnit e OPA, verdes e cobrindo o que importa.
- **Instalação:** se sobe por transporte, sem passo manual e sem sobra.

## As notas, com a prova

### Porta MCP: média 5,7

| Camada | Nota | Por quê | Prova |
|---|---|---|---|
| API | 7 | Fala JSON-RPC do MCP de verdade e lista só as ferramentas do perfil. Para a porta, o JSON-RPC é o protocolo certo | `zcl_aig_porta` (`tools/call`, linha 243); ROADMAP: Claude Code real pela porta em 24/11 |
| Back end | 6 | Confere a autorização do usuário (`VIEW_AUTHORITY_CHECK`), tira o campo mascarado do SELECT e não aceita SQL livre. Perde porque a `BUSCAR_OBJETO` confere a `S_DEVELOP` com tudo `DUMMY`: isso fura a proteção do pacote ZAIG pela `S_DEVELOP` que a decisão de 25/11 escolheu | `zcl_aig_ferramentas`, linhas 433 a 438 |
| Dados | 6 | `ZAIG_CHAMADA` com o registro de cada chamada; os números batem com o log | AUDITORIA_DOS_NUMEROS.md |
| Segurança | 4 | O INSERT do registro não confere o `sy-subrc`, e se o UUID falha a chamada não é registrada. Isso quebra o "Provar" (decisão de 24/11), em silêncio | `zcl_aig_porta`, linhas 148 a 161 |
| Testes | 6 | São 29 testes isolados, e 24 passam no S/4. Os 5 que falham ligam as regras pelo ID antigo (R07, R11, R16, R17) | ABAP Unit, `evi_1e78befb…` |
| Instalação | 5 | Está no pacote ZAIG, transportável | `evi_a714a1f3…` |

### Regras (app e motor): média 3,3

| Camada | Nota | Por quê | Prova |
|---|---|---|---|
| Front end | 4 | Visual bom (cartões, wizard, "Por que existe"), mas o "Criar uma regra" só aceita ferramenta, objeto, sistema, hora e volume. 70 textos fixos no XML, nenhum `{i18n>}` | `regras/app/webapp/view`; o print do Renato de 25/11 |
| API | 3 | Handler ICF próprio, com `fetch()` e JSON à mão, fora do OData/RAP. O CSRF é só o cabeçalho `X-Requested-With` | `zcl_aig_rg_http`, linha 38 |
| Back end | 3 | O motor é um `CASE` por ID (`WHEN 'P01'`…). A regra da empresa compara 6 campos fixos. Não há interface nem interface de regra: o cliente não consegue escrever uma regra | `zcl_aig_regras` (fonte no S/4, `evi_bd1b6954…`); TADIR sem ENHS |
| Dados | 4 | Os parâmetros ficam num texto `CHAVE=valor;CHAVE=valor`, e não em campos. A `ZAIG_RG_EST` guarda 19 linhas R01 a R19 mortas ao lado das P01 a P18 | `zcl_aig_regras` (`ler_params`); ZAIG_RG_EST, `evi_6d9257d6…` |
| Segurança | 2 | Ligar, desligar, criar e apagar regra e exceção pedem só `S_ADMI_FCD AUDD`, a mesma autorização de ver. A Central (RAP) pede `AUDA` para mudar: os apps novos regrediram | `zcl_aig_rg_api` (`pode_ler`, o único `AUTHORITY-CHECK`); `zbp_aig_perfil`, linha 11 |
| Testes | 3 | Nenhum teste na pasta das regras. Elas só são cobertas pelos testes da porta, e 5 deles estão quebrados | contagem de `FOR TESTING` |
| Instalação | 4 | Pacote ZAIG; perde pelo papel do FLP (veja Painel e Monitor) | — |

### Categorias de dado: média 6,4

| Camada | Nota | Por quê | Prova |
|---|---|---|---|
| Back end | 7 | Classifica pelo que o SAP já sabe (TDDAT, componente, domínio, campo, DD26S, fonte do CDS), sem lista de tabelas | `zcl_aig_categoria`, linhas 124 a 193 |
| Dados | 7 | Os critérios ficam na `ZAIG_CAT_CRIT`, com prioridade e o porquê; o cliente corrige a exceção | `zcl_aig_categoria` |
| Segurança | 6 | Credencial e RH com a prioridade mais alta | linhas 128 a 141 |
| Testes | 7 | 11 testes isolados; amostra de 30 objetos no S/4, 30 na categoria certa | `evidencias/2026-11-25-categorias` |
| Instalação | 5 | Pacote ZAIG | — |

### IAs e agentes (as telas Guardrails e Central): média 3,3

| Camada | Nota | Por quê | Prova |
|---|---|---|---|
| Front end | 4 | Freestyle, visual bom, mas 149 textos fixos no XML do Guardrails e 76 na Central | contagem nas views |
| API | 3 | Guardrails por handler próprio (`zcl_aig_gr_http`); a Central tem RAP, que é o caminho certo | `zcl_aig_gr_http`; `zbp_aig_agente` |
| Back end | 5 | A política e a máscara de CPF existem. O CPF só é pego com pontos ou com os 11 dígitos juntos: "123 456 789 09" escapa, contra a decisão de 24/11 ("em qualquer campo, em qualquer formato") | `zcl_aig_politica`, linha 137 |
| Dados | 5 | Perfil, permissão e agente em tabelas próprias | — |
| Segurança | 2 | Mudar a política pede só `AUDD`, como nas Regras | `zcl_aig_gr_api` (`pode_ler`) |
| Testes | 0 | Nenhum teste no Guardrails (1233 linhas de API) | contagem |
| Instalação | 4 | Pacote ZAIG; papel do FLP | — |

### Agentes de IA (o Investigador e os outros): média 2,7

| Camada | Nota | Por quê | Prova |
|---|---|---|---|
| API | 3 | O adaptador da Anthropic e o da SAP existem (`zif_aig_ia`) | `agentes/zcl_aig_ia_anthropic`, `zcl_aig_ia_saphub` |
| Back end | 2 | 1 de 6 agentes tem classe (o Investigador); nenhum rodou com modelo. O motor roda no ABAP, e a decisão de 25/11 diz que os agentes rodam no nosso servidor | `agentes/`; ZAIG_CHAMADA, `evi_d624237d…` |
| Dados | 4 | Fila, execução, passo e relatório modelados | `zaig_ag_*` |
| Segurança | 2 | A chave fica em texto na `ZAIG_AG_CHAVE` do SAP. A saída é a decisão (agente fora), não um cofre | `zaig_ag_chave` |
| Testes | 0 | Nenhum | contagem |
| Instalação | 5 | Pacote ZAIG | — |

### Investigação: média 3,3

| Camada | Nota | Por quê | Prova |
|---|---|---|---|
| Front end | 4 | Freestyle, 10 textos fixos no XML (o resto no JS) | contagem |
| API | 3 | Handler próprio (`zcl_aig_inv_http`, 379 linhas) | — |
| Back end | 3 | O texto do "o que está construindo" sai de fórmula. As tabelas sensíveis são uma lista fixa (KNA1, LFA1, LFBK, BUT0*…), quando as categorias de dado já existem | `zcl_aig_inv_tema`, linha 645 |
| Dados | 5 | Lê o registro real | — |
| Segurança | 4 | Só leitura, com `S_ADMI_FCD AUDD`, que é o certo para ler | `zcl_aig_inv_http` |
| Testes | 0 | Nenhum | contagem |
| Instalação | 4 | Pacote ZAIG; papel do FLP | — |

### Raio-X: média 5,6

| Camada | Nota | Por quê | Prova |
|---|---|---|---|
| Front end | 6 | Fiori elements sobre OData (List Report e Object Page), o padrão | `raiox-s4/app-analise/webapp/manifest.json` |
| API | 6 | OData sobre CDS | — |
| Back end | 7 | Lê o log pela API standard (`RSAU_API_GET_LOG_DATA`), como plugin que só lê (decisão de 13/11); 22 regras L | `zcl_aig_rx_regras` |
| Dados | 6 | Achados com 30 dias e a limpeza pela própria coleta, como decidido em 13/11 | decisão de 13/11 |
| Segurança | 5 | Só lê | — |
| Testes | 4 | 8 testes isolados no vigia; as 22 regras L sem nenhum; o resto é canário sobre dado real | contagem; `zcl_aig_rx_vigia` |
| Instalação | 5 | Pacote ZAIG | — |

### Painel e Monitor: média 3,7

| Camada | Nota | Por quê | Prova |
|---|---|---|---|
| Front end | 4 | Freestyle; 36 (Painel) e 42 (Monitor) textos fixos; parte da conta é feita no navegador | contagem; AUDITORIA_DOS_NUMEROS.md |
| API | 3 | Handler próprio (`zcl_aig_mon_http`) | — |
| Back end | 5 | O KPI é agregado das tabelas reais | — |
| Dados | 6 | Os números batem com o log bruto | AUDITORIA_DOS_NUMEROS.md |
| Segurança | 4 | Só leitura, com `AUDD`, o certo | — |
| Testes | 0 | Nenhum | contagem |
| Instalação | 4 | O papel do FLP é gravado por `INSERT` direto na AGR_HIER, AGR_BUFFI e AGR_HIERT e se chama `ZRIEVO_RAIOX_FLP`, contra "RIEVO nunca em nome" | `zcl_aig_flp_area`, linhas 9 e 82 a 86 |

### A média da camada e a nota

| Camada | Média |
|---|---|
| Front end | 4,3 |
| API | 4,0 |
| Back end | 4,8 |
| Dados | 5,4 |
| Segurança | 3,6 |
| Testes | 2,5 |
| Instalação | 4,5 |

A nota do produto é a média das oito coisas construídas: (5,7 + 3,3 + 6,4 + 3,3 + 2,7 + 3,3 + 5,6 + 3,7) / 8 = **4,25, ou seja, 4 de 10**. Sem a licença e com as correções da conferência tripla, a nota não mudou.

**Por que o front end fica em 4, nos 6 apps freestyle:**
- **Sem tradução:** cada app tem 3 chaves no i18n e nenhum `{i18n>}` nas views. São 383 textos fixos no XML.
- **Dados fora do padrão:** os apps leem por `fetch()`, e não pelo modelo OData. O freestyle fica: o Renato quer o app visual e guiado (decisão de 12/11), e o modelo OData V4 funciona dentro do freestyle.
- **Nenhum teste de tela:** nenhum QUnit nem OPA.

## Fora por decisão do Renato (não corrigir)

| O que eu poderia ter pedido | A decisão que manda |
|---|---|
| A porta negar a leitura do pacote ZAIG (a R20) | 25/11: a R20 saiu; a proteção é a `S_DEVELOP` fechando o pacote ZAIG e o contrato |
| Os agentes rodando no ISLM, dentro do S/4 | 25/11: só os agentes rodam fora, no nosso servidor |
| A chave da IA num cofre no SAP | 25/11: nada de cofre; o agente roda fora |
| A porta barrar por padrão, ou barrar quando o registro falhar | 10/11: o portão não barra por padrão |
| Trocar os apps freestyle por Fiori elements | 12/11 e a revisão do Renato: o app visual e guiado |
| Mudar os 30 dias do Raio-X | 13/11 |
| Juntar ou separar apps | 24/11 e 25/11 |
| Estimar horas | 25/11: a complexidade no lugar |
| A licença | 25/11: fica para depois |

**[A ESCLARECER: a revisão do produto (passo 4) põe o Investigador como cenário do ISLM, dentro do S/4, e o Renato respondeu "Sim, começa" a ela. A decisão de 25/11 diz que os agentes rodam fora. Qual vale?]**

## As evidências do Speed Up (S/4 da RIEVO, 25/11)

| evidenceId | O que prova |
|---|---|
| `evi_1e78befbde9547a7998ebd470fc739d7` | ABAP Unit da `ZCL_AIG_PORTA`: 29 testes, 5 com falha |
| `evi_d624237db32549eb84caa42c652241ae` | ZAIG_CHAMADA por IA e resultado: 438 chamadas, nenhuma de IA real |
| `evi_6d9257d649254d27ab749d4c7f63acc5` | ZAIG_RG_EST: as linhas R ao lado das P |
| `evi_bd1b69543eb14f7684bb0fd411cf529f` | O fonte do motor no S/4: o `CASE` por ID |
| `evi_58f45f09a3114bad88c4b4e7d0a1557f` | TOBJ: nenhum objeto de autorização do produto |
| `evi_9670027393d84cd59714715d451d54b4` | `$TMP`: só 3 objetos nossos |
| `evi_a714a1f303a4471ebcd4ce9cd4beb27d` | O pacote ZAIG é transportável |
