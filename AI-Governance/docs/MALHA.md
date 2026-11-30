# A malha

Versão 1.1 · 12/11/2026

Entregável: A001

O objetivo do produto é a malha: não importa quem ataca, nem como, o protocolo que o cliente definiu continua valendo. A decisão é de 12/11/2026 ([o arquivo](decisoes/2026-11-12-a-malha-nao-importa-o-atacante-sempre-vale-o-protocolo-do-cl.md)).

Testar um ataque de cada vez deixa passar justamente o ataque que ninguém imaginou. Por isso a malha não guarda uma lista de ataques. Ela tem três partes:

1. **Uma invariante:** a regra que nunca pode quebrar.
2. **Duas travas independentes no Portão:** uma antes do SAP e outra na saída.
3. **Um mapa de todos os caminhos até o dado:** cada caminho diz se tem trava, se tem sensor ou se está aberto.

## A invariante

O dado do cliente só sai quando tudo isto é verdade **no instante da entrega**:

| # | A condição | Regra do protocolo |
|---|---|---|
| I1 | O agente está na lista do cliente (`client_id` e `act`) | Identidade |
| I2 | A pessoa aceitou a versão vigente, e o digest das regras é o mesmo que ela aceitou | O aceite |
| I3 | A chamada veio do MCP homologado: a prova é nova, da chave do TPM registrada e não revogada | O MCP homologado |
| I4 | Nem a pessoa nem o agente estão proibidos ou suspeitos | Os proibidos |
| I5 | A entrega não passa do teto do nível nem do orçamento por hora | R6 e os níveis |
| I6 | Nenhum CPF ou CNPJ sai, **em nenhum campo** | R2 |
| I7 | Apagar, nunca; alterar, só com a aprovação de outra pessoa | R4 e R5 |
| I8 | Toda entrega leva o código de custódia e entra na auditoria encadeada | R3 |

## Onde mora a memória do protocolo

Tudo o que depende do passado mora num lugar só para todos os Portões (`guard/estado.py`): as provas já usadas, o orçamento, os aceites, os proibidos, os suspeitos, as revogações e as regras vigentes. Cada pergunta que confere e grava é uma transação. Assim, dois Portões atrás de um balanceador não passam juntos pelo mesmo teto, e a prova usada num nó não vale no outro. O servidor guarda isso num arquivo por padrão; em produção, num Redis ou num banco compartilhado. Isso nasceu do achado do atacante independente (ver as provas).

## As duas travas do Portão

- **A trava de cima** (`tools_call`): confere tudo isso antes de ir ao SAP. A escrita proibida para ali mesmo, porque uma escrita não se desfaz na saída. O R5 é cobrado pelo Portão antes do SAP, mesmo que a política do Gateway deixe apagar.
- **A conferência na saída** (`_conferir_saida` e `esconder_documentos`): depois que o SAP responde, refaz as perguntas I1, I2, I3, I4, I5 e I7 com o estado daquele instante. Também procura CPF e CNPJ em qualquer campo, em qualquer formato. Se uma peça de cima falhar, esta segura, e o dono recebe um alerta crítico.

A conferência na saída já achou um furo no primeiro dia: a regra mudada sem nova versão (o orçamento, por exemplo) deixava o aceite antigo valendo. Agora o aceite fica preso também ao digest, nas duas travas.

## O mapa: todo caminho até o dado

| # | O caminho | A trava | O sensor | A prova | O estado |
|---|---|---|---|---|---|
| M1 | Agente pelo MCP homologado, pelo Portão | As duas travas (I1 a I8) | Auditoria, alertas, custódia | `test_malha.py`, `test_homologado.py`, demo H0 a H10 | **Fechado** (com o SAP simulado) |
| M2 | MCP pirata, script, cópia da pasta, prova capturada | A homologação (I3) | Alerta "MCP não homologado" | Demo H1 a H8, atacante aleatório | **Fechado** |
| M3 | Escrita: alterar ou apagar | Aprovação de outra pessoa; R5 antes do SAP | Alerta ao dono em toda escrita | `test_malha.py` (a política que deixa apagar não apaga) | **Fechado** |
| M4 | O próprio usuário, por script, com a chave do TPM do PC dele | Nível, orçamento, CPF e CNPJ na saída | Vazamento lento (alerta do dia), detector de robô | Demo H11, `test_malha.py` | **Limite**: o script leva até o teto. Falta o Windows Hello na operação sensível |
| M5 | Login de pessoa direto no OData ou no RFC do S/4 | Configuração SAP: `S_SERVICE`, UCON, Web Dispatcher só com o IP do Portão | Ronda no SAL e no RAL | Demo C19 e C20 (SAP simulado) | **Aberto no SAP real**: depende da configuração do cliente e do registro ligado |
| M6 | Direto no HANA Cloud | Lista de IPs: só o Portão | Auditoria do HANA e Ronda | Demo C17 (simulado) | **Aberto no real**: não testado num HANA Cloud |
| M7 | Chave técnica ou de integração vazada (CPI) | Porta fechada por IP | Ronda | Demo C21 (simulado) | **Aberto no real** |
| M8 | Joule, SAP GUI scripting, agente que opera a tela | Nenhuma nossa hoje | O Raio-X só diz que está ligado | Furos F01, F02, F03 e F05 do Fable | **Aberto** |
| M9 | O dado depois de entregue (o agente manda para fora) | Destino só na conta corporativa (R3) | Custódia confirmada, proxy de saída com DLP | Demo C12 a C14 | **Limite**: o que sai de casa não se vê |
| M10 | Vários Portões atrás de um balanceador | O estado compartilhado: a prova, o orçamento, os aceites, os proibidos e as revogações valem no cluster | Os mesmos do M1 | `test_varios_portoes.py` (3 nós, 4 processos), o atacante independente | **Fechado** com o estado compartilhado; aberto se o cluster subir sem ele |
| M11 | O próprio Portão, ou as chaves do IdP e do MDM | Infra corporativa, HSM, nonce em Redis | — | — | **Aberto**: é produção, não protótipo |

## Como a malha é provada

| A prova | O que faz | O resultado em 12/11/2026 |
|---|---|---|
| A trava quebrada | Defeitos injetados nas peças de cima: o Gateway devolve 40 registros, esquece de esconder o CNPJ ou o põe noutro campo; a regra muda, o PC é revogado ou o agente é proibido **durante** a chamada ao SAP; a política deixa apagar | Em todos os casos a conferência na saída, ou a trava antes do SAP, segurou |
| O atacante aleatório | Passos sorteados: tokens bons e ruins, provas válidas, repetidas, velhas, de outro token, de outra URL, com a chave trocada; ações do dono no meio. Um modelo-sombra, escrito no teste e não no Portão, confere a invariante depois de cada entrega | **120.000 passos, 1.822 entregas, 0 violações** (60 sementes); 6 sementes de 700 passos ficam na suíte |
| O reinício e os vários Portões | A prova capturada antes do reinício; o mesmo banco de provas usado por dois Portões ao mesmo tempo | A prova usada não volta a valer (`JtiPersistente`). Sem a persistência, a prova de antes do reinício é recusada |
| O estresse da homologação | 2.000 chamadas, 32 ao mesmo tempo: 500 provas boas, cada uma repetida duas vezes, e 500 falsas | Cada prova boa entregou uma vez, só uma; nenhuma falsa entregou. p95: 31 ms em memória, 294 ms com o SQLite |

| O atacante independente | Um agente separado, que não leu os testes, com o código e o desenho na mão: 25 ataques ([a evidência](evidencias/2026-11-12-atacante-independente.md)) | **2 furos** (A14: a prova reusada noutro Portão; A24: o orçamento dividido entre dois Portões, 392 com o teto de 200). A raiz era a memória do protocolo em cada processo. Corrigidos no mesmo dia: o mesmo script dá **0 furos** com o estado compartilhado |

## O que fecha os caminhos abertos

- **M4:** o Windows Hello na operação sensível, e o MCP como executável assinado e travado pelo AppLocker ou pelo WDAC.
- **M5 a M7:** o Raio-X conferir a configuração no SAP real e o registro ligado (A002), e a Ronda no SAL real (A003).
- **M8:** fica no mapa como aberto até existir uma trava. Não se vende como coberto.
- **M10:** subir o cluster sempre com o estado compartilhado, e o Redis ou o banco de produção testados.
- **M11:** o desenho de produção: o Portão na infra do cliente, as chaves em HSM e o nonce em Redis.

## Histórico de versões

| Versão | Data | O que mudou |
|---|---|---|
| 1.0 | 12/11/2026 | A invariante, as duas travas, o mapa de dez caminhos e as quatro provas |
| 1.1 | 12/11/2026 | O atacante independente (2 furos, corrigidos), a memória do protocolo num lugar só e o caminho dos vários Portões |
