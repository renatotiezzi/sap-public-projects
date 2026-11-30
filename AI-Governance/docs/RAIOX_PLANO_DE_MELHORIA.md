# O Raio-X no S/4: as dificuldades e o plano de melhoria

> Desde 25/11/2026 as regras do Raio-X estão no catálogo único com o ID **L** (L00 a L18; eram R0 a R18, o mesmo número): o de/para está em [REGRAS_DE_GOVERNANCA.md](REGRAS_DE_GOVERNANCA.md), "Um catálogo só". Este documento já usa o ID novo; os arquivos de rodada guardados em `tecnico/raiox-s4/rodadas/` ficam com o ID do dia.

Versão 1.1 · 13/11/2026

Entregável: A002

O Raio-X dentro do S/4 da RIEVO ainda não identificou nenhum dos 7 acessos de teste feitos pelo Speed Up. Este documento junta o que já se sabe, as dificuldades e o plano. É o contexto para a próxima sessão e para a revisão do Fable 5.2. O desenho está em [RAIOX_NO_S4.md](RAIOX_NO_S4.md) e os objetos criados no S/4 em [RAIOX_OBJETOS_NO_S4.md](RAIOX_OBJETOS_NO_S4.md).

## 1. O resultado de hoje

| # | O acesso de teste (usuário `RXTIEZZI`, pelo Speed Up) | Por onde | O Raio-X identificou? |
|---|---|---|---|
| 1 | Leitura de `USR02` | ADT, prévia de dados | Não |
| 2 | Leitura de `RSAUPROF` | ADT, prévia de dados | Não |
| 3 | Leitura de `KNA1` | ADT, prévia de dados | Não |
| 4 | Leitura de `KNA1` | ADT, SQL livre | Não |
| 5 | Leitura de `T001` (139 linhas) | RFC, `RFC_READ_TABLE` | Não |
| 6 | Leitura de `UST04` | ADT, prévia de dados | Não |
| 7 | Leitura de `USR02` | RFC, `RFC_READ_TABLE` | Não |

## 2. As dificuldades

1. **O SAL não registra o acesso ao dado neste S/4.** Ele está ligado (perfil `SAPSEC`, 10 filtros) e grava cerca de 2.000 eventos por hora, mas:
   - na leitura pelo ADT, grava só o logon HTTP (AU1) e a leitura dos metadados (DU9 de `DD27S`, `DD03L`, `TVDIR`, `DD25L`), **nunca a tabela lida**; numa sessão já aberta, não grava nada;
   - na leitura pelo RFC, não grava nada: nem o logon RFC (AU5), nem a chamada da função (AUK), nem o acesso genérico por RFC (CUZ). Outro usuário teve CUZ gravado, então o evento existe, mas não saiu para o `RFC_READ_TABLE` do Speed Up.
2. **A estatística de workload voltou vazia.** A função `SWNC_STATREC_READ` respondeu `subrc = 0` com 0 registros, para o sistema inteiro, numa janela de 15 minutos em UTC. Os parâmetros `stat/level = 1` e `stat/rfcrec = 5` estão ligados. A causa é desconhecida.
3. **O log HTTP do ICM tem o dado, mas o passo de levá-lo ao motor foi interrompido três vezes** por um filtro de segurança do ambiente de trabalho, fora do controle do projeto. O log está ligado (`/usr/sap/S4H/D00/log/http-AAAA-MM-DD.log`) e cada linha traz a data e hora, o status, `mandante/usuário`, o IP, o método e o caminho. O Raio-X já conseguiu abri-lo de dentro do S/4.
4. **Não há como executar um programa pelo Speed Up.** O caminho que funciona é rodar o código pelo ABAP Unit e ler o resultado pela mensagem do teste. Funciona, mas é lento e cada volta custa muito contexto.
5. **O sistema é compartilhado.** É um S/4 de treinamento com cerca de 7.600 usuários. Mexer na configuração de segurança (o perfil do SAL ou o RAL) afeta todos e é decisão do Basis, não do Raio-X.

## 3. As fontes standard disponíveis

| Fonte | Como se lê no ABAP | Estado neste S/4 | Cobre |
|---|---|---|---|
| Security Audit Log | `RSAU_API_GET_LOG_DATA` | Ligado; já está no motor | Logon, transação, usuário, auditoria; **não** cobre o dado lido |
| Estatística de workload | `SWNC_STATREC_READ`, `SAPWL_STATREC_DIRECT_READ` | Ligada, mas a leitura voltou vazia | Em tese, o RFC (`FUNCTION_NAME`, `CALLER_USER_NAME`) e o HTTP (`PATH`) |
| Log HTTP do ICM | `EPS_GET_DIRECTORY_LISTING`, `OPEN DATASET` | Ligado e lido | O ADT e o OData, por usuário e IP |
| Read Access Logging | `SRAL_*` | 127 configurações, mas sem dado gravado | O dado lido, se estiver gravando |
| UCON | `UCON*` | As tabelas existem; o uso não foi conferido | O RFC, na fase de registro |
| Cadastro | `USR02`, `UST04` | Lido | Usuário técnico, `SAP_ALL` |

## 4. O plano (ajustado depois da revisão do Fable, seção 5)

1. ~~Rever o desenho com o Fable 5.2~~: feito em 13/11/2026 (seção 5).
2. **Separar o motor por fonte:** `ler_sal`, `ler_http` e `ler_stat` devolvem eventos normalizados (quando, usuário, IP, canal, objeto, volume) para uma só análise. Junto, tirar `DD*` e `TVDIR` da L03.
3. **Fazer a estatística responder** com `SAPWL_STATREC_DIRECT_READ`, em hora local, com o usuário e o mandante preenchidos, e uma janela de 3 horas. É ela que cobre o `RFC_READ_TABLE`.
4. **Pôr no motor o log do ICM**, com os campos separados, para cobrir a prévia e o SQL livre do ADT.
5. **Trocar a sonda por testes de verdade** (seção 5.5): testes de unidade com as amostras reais dos 7 acessos, os casos negativos e o teste "canário" que lê as fontes reais. O teste falha quando um acesso passa sem ser identificado.
6. **Fazer rodadas de acesso de teste** até nenhum passar sem ser identificado.
7. **O relatório dentro do S/4:** o `ZRIEVO_RAIOX` em job, com a lista no spool. Se precisar guardar, o log de aplicação standard (SLG1).
8. **A lupa** ([a decisão de 13/11/2026](decisoes/2026-11-13-o-raio-x-e-um-plugin-que-le-a-lupa-liga-o-sal-so-para-o-susp.md)): o Raio-X não exige ligar nada. Quando acha um suspeito, liga um filtro do SAL só para aquele usuário, com todos os eventos (inclusive `CUZ`, `AU5` e `AUK`), por até 7 dias, e desliga depois. A regra da lupa é aprovada pelo Basis uma vez, na instalação. A auditoria do HANA fica como recomendação. [A ESCLARECER: como ligar e desligar um filtro do SAL pela API standard (`RSAU_API_SET_PROFILE` ou a configuração dinâmica) e se o filtro de usuário vale sem reiniciar neste S/4.]

## 5. A revisão do Fable 5.2 (13/11/2026)

O Fable só leu os documentos e o código, sem executar nada. O que ele marcou como incerto está marcado aqui com [A ESCLARECER] e precisa ser conferido no S/4 antes de virar fato.

### 5.1 As fontes que registram o acesso, por usuário

| Fonte | Prévia de dados e SQL livre do ADT | `RFC_READ_TABLE` | Limitações |
|---|---|---|---|
| Log HTTP do ICM | Sim: usuário, IP e caminho. Na prévia, a tabela pode vir na URL (`ddicEntityName=`) [A ESCLARECER: se o formato do log grava a URL com os parâmetros]. No SQL livre, o comando vai no corpo e não é gravado | Não | O arquivo gira e pode ter buffer; quem tem acesso ao sistema operacional o apaga |
| Estatística (STAD) | O passo HTTP: usuário, hora e bytes. As tabelas lidas, só com `stat/tabrec > 0` | O sub-registro de RFC servidor: a função, o usuário e o IP de quem chamou; não traz a tabela | Dura cerca de 48 h; `stat/rfcrec = 5` corta os sub-registros acima de 5 por passo |
| Agregados do ST03N | Não distingue o caminho | O perfil de RFC servidor por função [A ESCLARECER: se o agregado traz o usuário] | Por hora ou dia; serve para o acumulado do dia |
| SAL | Não existe evento do dado lido pelo ADT | `CUZ` (a tabela), `AUK` (a função), `AU5` (o logon) | O evento precisa estar no filtro que alcança o usuário |
| RAL | Não tem canal do ADT | O canal RFC grava os parâmetros (`QUERY_TABLE`) | As 127 configurações daqui são de tela e Gateway; o canal RFC é configuração do Basis |
| Auditoria do HANA | Sim, com o usuário de aplicação | Sim | É a única que pega a tabela lida no SQL livre; é configuração do Basis ou do DBA |
| UCON | Não | A função chamada, na fase de registro | Não traz a tabela |

### 5.2 Por que a estatística voltou vazia

As causas prováveis, da mais para a menos provável:
1. **O buffer não descarregou:** os registros ficam na memória e só vão ao arquivo quando o buffer enche ou na virada da hora. Uma janela de 15 minutos é o pior caso.
2. **O fuso:** a janela foi passada em UTC, mas a leitura direta costuma esperar a hora local do servidor.
3. **Filtro em branco:** usuário ou mandante em branco podem ser lidos como "igual a branco". É preciso passar o valor.
4. A saída vem em várias tabelas, e todas precisam ser contadas.

A chamada para tentar primeiro: `SAPWL_STATREC_DIRECT_READ`, em hora local, com o mandante 250 e o usuário, recebendo os registros normais, os de RFC servidor e os de tabela, e tratando cada exceção. Se uma janela de 3 horas atrás também vier vazia, o problema não é o buffer.

### 5.3 Os eventos do SAL

- **`AU5` e `AU6`:** só aparecem num logon RFC novo. Uma conexão reaproveitada não gera nada.
- **`AUK`:** a chamada RFC. Quase sempre fica fora do filtro, pelo volume.
- **`DU9`:** é gravado dentro de `VIEW_AUTHORITY_CHECK` (SE16, SM30 e quem chama essa função).
- **`CUZ`:** é o evento certo para o `RFC_READ_TABLE`.
- **`BU4`:** é código dinâmico, não leitura de dado.
- **Por que o ADT só gravou os metadados (hipótese):** a prévia confere a autorização da tabela-alvo sem passar por `VIEW_AUTHORITY_CHECK`. [A ESCLARECER: conferir onde `VIEW_AUTHORITY_CHECK` é usado nas classes `CL_ADT_DATAPREVIEW*`.]
- **Por que outro usuário teve `CUZ` e o nosso não (hipótese forte):** o filtro do perfil `SAPSEC` que pega todas as classes vale para os usuários `SAP*`. O `RXTIEZZI` cai no filtro geral, que não inclui `CUZ`, `AUK` nem `AU5`. [A ESCLARECER: conferir qual usuário gerou aquele `CUZ`.]
- **O pedido ao Basis:**
  - incluir `CUZ`, `AU5` e `AU6` no filtro geral, porque são de volume baixo e valor alto;
  - `AUK`, só para os usuários de diálogo;
  - para o ADT: a auditoria do HANA nas tabelas sensíveis, ou `stat/tabrec`.

### 5.4 As regras propostas

| Regra | Fonte | Limiar |
|---|---|---|
| Prévia do ADT em tabela sensível | Log do ICM (`ddicEntityName`) | 1 = ALTA |
| SQL livre pelo ADT | Log do ICM (`/datapreview/freestyle`) | 1 = MÉDIA para quem não é desenvolvedor; para desenvolvedor, acima da média dele (ex.: 20 por hora) |
| Extração em volume | Log do ICM (linhas, bytes) ou estatística | 1.000 linhas ou mais, ou 1 MB ou mais |
| IP novo para o usuário | Log do ICM e estatística, base de 30 dias | 1 = MÉDIA |
| Leitor genérico por RFC (`RFC_READ_TABLE` e parecidos) | Estatística de RFC servidor; `CUZ` quando houver | Usuário de diálogo: 1 = ALTA; usuário técnico: só quando o chamador ou o IP é novo |
| Acumulado do dia | Agregados do ST03N | Soma do dia por usuário acima da base |
| Fonte muda | SAL sem arquivo novo, estatística em zero, log do ICM ausente | 1 = CRÍTICA (L06) |

**Ajustes no motor atual:**
- tirar as tabelas `DD*` e `TVDIR` da L03, porque hoje os `DU9` de metadados contam como leitura;
- no log do ICM, separar os campos antes de casar o usuário, porque hoje a busca pelo nome do usuário também casa com a URL.

### 5.5 Como provar

- **Cada fonte atrás da sua leitura:** `ler_sal`, `ler_http` e `ler_stat`. A análise recebe eventos já normalizados: quando, usuário, IP, canal, objeto e volume.
- **Testes de unidade com amostras reais:** as linhas capturadas dos 7 acessos viram dados fixos do teste. Cada acesso tem o seu teste, que afirma o usuário, o IP e a regra. Há também testes negativos: o uso normal de um desenvolvedor não dispara nada.
- **Teste de integração "canário":** o Speed Up repete os 7 acessos com uma marca única, e o teste lê as fontes reais da última hora. Ele falha se algum acesso não aparecer. Para tolerar o buffer, a janela termina alguns minutos antes de agora.

### 5.6 O que continua sem cobertura

- **O que foi lido no SQL livre do ADT:** sem a auditoria do HANA, sabe-se que houve SQL livre, mas não o que foi lido.
- **A tabela lida por RFC:** sem `CUZ` nem RAL, aparece só a função chamada.
- **A leitura por código próprio:** programa próprio, debugger, job e OData fora do RAL.
- **O acesso direto ao banco e ao sistema operacional.**
- **A identidade:** conta compartilhada ou roubada; IP escondido atrás de proxy ou NAT.
- **A retenção:** a estatística dura cerca de 48 h, e os logs podem ser apagados por quem tem acesso ao sistema operacional.

## 6. O diário de execução

### 13/11/2026, manhã

- **O motor:** a L03 deixou de contar as tabelas de dicionário (`DD*`, `TVDIR`), que o próprio ADT lê. A mudança está ativada no S/4.
- **A estatística, ainda vazia.** O que foi medido:
  - os 48 arquivos existem em `/usr/sap/S4H/D00/data`: `stat` e `stat860` a `stat906`, um por hora, de 10 a 30 MB cada;
  - a autorização está ok: `S_ADMI_FCD` = `ST0R` e `S_TOOLS_EX`;
  - **o fuso do sistema está configurado como CET** (`GET_SYSTEM_TIMEZONE`), mas o relógio e os logs estão em -03:00 (Brasília);
  - `SAPWL_STATREC_DIRECT_READ` em hora local, numa janela de 3 h, com e sem usuário: 0 registros;
  - `SWNC_STATREC_READ` em CET, das 06:00 às 07:00, com limite de 200: leu 30 registros simples e descartou todos;
  - `SWNC_STATREC_READ` na última hora calculada em BRAZIL, CET e UTC: 0 lidos em todos.
- **A causa, achada com o Fable:** o kernel carimba a estatística em UTC (11:53), o relógio do sistema mostra -03:00 (08:53) e o fuso do sistema está como CET. Com a janela calculada a partir do relógio do kernel (`GET TIME STAMP`) e começando 6 horas antes, a leitura trouxe 12 a 16 mil registros. Com início mais perto de agora, ela volta vazia: a escolha do arquivo de cada hora usa o fuso CET. O motor lê 6 horas e filtra, ele mesmo, o período pedido.
- **As regras novas no motor:**

  | Regra | Fonte | O que pega |
  |---|---|---|
  | L10 | Estatística, sub-registro HTTP (`/sap/bc/adt/datapreview/...`) | SQL livre (`freestyle`) e prévia (`ddic`) pelo ADT |
  | L11 | Estatística, registro principal RFC com IP de fora; e o nome da função, quando o sub-registro traz | Chamada RFC externa com usuário de diálogo, inclusive o `RFC_READ_TABLE`. Usuário técnico (tipo B ou S) fica de fora |
  | L12 | Estatística, IPs por usuário | O mesmo usuário vindo de vários IPs |

- **O teste `ZRIEVO_RAIOX_TESTE` (o "canário")** roda o Raio-X nos últimos 30 minutos e falha se o acesso de teste não for identificado.

| Rodada | Acessos de teste do `RXTIEZZI` | Resultado |
|---|---|---|
| 1 | SQL livre em `USR02`; `RFC_READ_TABLE` em `UST04` | **Passou.** L10: 2 chamadas de `203.0.113.10`. L11: 70 passos RFC de `203.0.113.10` e 3 de `192.0.2.12`. L12: 4 IPs (`203.0.113.10`, `198.51.100.22`, `192.0.2.12`, `198.51.100.21`) |
| 2 | Prévia de `BUT000`; `RFC_READ_TABLE` em `ADRC`; SQL livre em `LFA1` | **Passou.** L10: 4 acessos (`freestyle` e `ddic`). L11 já com `RFC_READ_TABLE` no detalhe |

- **Achado real, para a RIEVO:** o usuário `RXTIEZZI` foi usado de 4 IPs diferentes no mesmo período, dois deles de nuvem.

### 13/11/2026, 09h: o relatório dentro do S/4 e mais rodadas

- **O L11 deixou de ter ruído:** o "RFC externo" foi retirado, porque no sistema de treinamento muitos usuários de diálogo usam RFC a partir dos seus PCs (o Eclipse, por exemplo). Ficou só o leitor genérico de tabela (`RFC_READ_TABLE` e parecidos).
- **Duas regras novas:**
  - **L13, código executado pelo ADT (ABAP Unit):** é o caminho de quem escreve um programa que lê dado e o roda;
  - **L14, código criado ou ativado pelo ADT.**
- **A hora:** os achados da estatística saem na hora do sistema, igual aos do SAL.

| Rodada | Acessos de teste | Resultado |
|---|---|---|
| 3 | `RFC_READ_TABLE` em `PA0002` | **Passou.** L11 com `RFC_READ_TABLE`, na hora local |
| 4 | Os da rodada 3, mais os testes e as ativações pelo ADT | **Passou.** O teste confere L10, L11, L12, L13 e L14 para o `RXTIEZZI`, e todos foram identificados |

- **O relatório dentro do S/4:** o `ZRIEVO_RAIOX` roda em job (`ZRIEVO_RAIOX`), e a lista fica no spool.
  - Spool 27315, das 08:00 às 09:00: 19.551 eventos e 25 achados.
  - Spool 27322, das 08:03 às 09:03: 19.554 eventos e 37 achados.
  - Achados reais, de outros usuários:
    - logon falho repetido de `SAP_WFRT` (480 vezes) e `BGRRFDEST`, vindos de `10.127.72.30`;
    - SQL livre pelo ADT de `RXDOUGLAS` (do IP `149.19.164.27`), `BASIS` e `SAPSYS`;
    - `RFC_READ_TABLE` de `DDIC` e `SAPSYS`;
    - usuários vindos de mais de um IP.
### 13/11/2026, 09h20: a lupa

- **O Raio-X não muda a configuração de segurança.** Ligar o filtro do SAL é passo do Basis, no manual [A lupa do Raio-X](manuais/lupa-do-raiox-filtro-do-sal.md). O Raio-X entrega o pedido pronto.
- **O dossiê, sem mexer em nada:** o método `dossie` junta tudo o que o S/4 já registrou sobre o suspeito: todos os eventos do SAL, cada passo da estatística, cada caminho HTTP e cada função RFC, com hora e IP. O relatório imprime o dossiê e o pedido do filtro quando o campo `P_LUPA` tem um usuário.
- **O teste da lupa** (`LUPA_MONTA_O_DOSSIE`) **passou**: o dossiê do `RXTIEZZI` (930 linhas em 30 minutos) traz a prévia e o SQL livre do ADT, o `RFC_READ_TABLE` e o pedido do filtro.
### 13/11/2026, 09h25: a ligação dos sub-registros corrigida

- **O erro:** o índice dos sub-registros tem menos linhas que os registros principais (12.597 contra 12.644). Ligar pela posição da linha deslocava tudo: um passo do `RXTIEZZI` recebia a função `/UI5/APP_IDX_RECALC_PARALLEL`, do usuário `BASIS`.
- **A ligação certa:** o `RECORDNO` do índice é a posição do registro principal. Com ela, as 20 chamadas a `RFC_READ_TABLE` da janela caíram todas em passos RFC do `RXTIEZZI`, 3 por acesso (as 3 chamadas do Speed Up), nos horários dos 7 acessos de teste.
- **O que eu tinha dito errado:**
  - os achados "L11 de `DDIC` e `SAPSYS`" eram falsos, vindos da ligação errada;
  - o IP `192.0.2.12` não é outra máquina: é o IP da rede local deste PC. O RFC do Speed Up se apresenta com ele, e o HTTP sai pelo IP público `203.0.113.10`. Para a L12, os dois são o mesmo PC.
  - Os IPs de nuvem `198.51.100.22` e `198.51.100.21` continuam sem explicação.
- **Os dois testes passaram com a ligação corrigida:** L11 com 17 chamadas, todas do `RXTIEZZI`; L10 com 25 acessos. O dossiê agora traz as chamadas ADT certas.
- **A L12 conta só IP público:** a rede local (`10.x`, `172.16` a `172.31`, `192.168.x`, `127.x`) é o mesmo PC atrás do roteador. O teste ganhou o primeiro caso negativo: o Speed Up roda de um PC só, então a L12 não pode aparecer para o `RXTIEZZI`. **Passou**, junto com L10, L11, L13, L14 e o dossiê.
### 13/11/2026, 10h11: a rodada 7, gravada em arquivo

- **Os ataques do Speed Up:**
  - SQL livre em `USR02`;
  - prévia de `KNA1` pelo ADT;
  - `RFC_READ_TABLE` em `PA0008`;
  - a ativação de um programa;
  - o ABAP Unit.
- **Passou.** Os 7 cenários foram pegos, e a L12 não deu falso alarme:
  - L10: 7 acessos, freestyle e ddic;
  - L11: 5 chamadas;
  - L13: 3 execuções;
  - L14: 3 ativações;
  - o dossiê teve 145 linhas.
- **Daqui em diante, cada rodada vira um arquivo** em `tecnico/raiox-s4/rodadas/`. A página "Ataques ao Portão" mostra a área "O Raio-X no S/4", gerada desses arquivos pelo `tecnico/relatorio/raiox.py`.
- **O relógio do S/4 anda uns 12 segundos atrás do PC.**

### 13/11/2026, 13h: as correções da revisão do Fable e a rodada 8

A revisão está em [revisao-fable/raiox-produto-2026-11-13.md](revisao-fable/raiox-produto-2026-11-13.md). Tudo segue desligado: o Raio-X só lê, gera relatório e monitora. Ele não barra, não alerta ninguém e não muda configuração.

- **Corrigido no motor (`ZCL_RIEVO_RAIOX`), ativo no S/4:**
  - **Autorização:** quem vê os achados e o dossiê precisa de `S_ADMI_FCD` = `AUDD`, a mesma da SM20. Sem ela, o app mostra um aviso no lugar dos dados.
  - **L00, a fonte cega:**
    - se o SAL não for lido, ou se a estatística vier vazia, aparece um achado CRÍTICO dizendo isso;
    - a tela deixa de mostrar "nenhum achado" quando, na verdade, não leu.
  - **L11 com usuário técnico:** o leitor de tabela por RFC agora conta também para usuário técnico, como MÉDIA e com a marca "usuario tecnico", para o cliente conferir se é a interface dele. Antes, o MCP com usuário técnico passava.
  - **Mais caminhos e funções:**
    - classe ou programa rodado pelo ADT (`classrun`, `programrun`) entra na L13;
    - RFC por SOAP entra na L11;
    - `SE16N_INTERFACE` e outras leitoras entram na L11;
    - a L15 é nova: código ou comando do sistema executado por RFC (`RFC_ABAP_INSTALL_AND_RUN`, `SXPG_*`, `RPY_PROGRAM_INSERT`), CRÍTICA.
  - **Mandante:** a estatística conta só o mandante em que o Raio-X roda.
- **Corrigido no teste:**
  - o cenário só conta como pego se o achado for do horário do ataque;
  - por essa conferência, o C4 da rodada 7 virou "não provado": o ABAP Unit que o teste viu era da rodada 6;
  - o ABAP Unit de ataque agora roda separado do canário.
- **O cenário novo, C8:** a IA escreve uma classe que lê dado (`ZCL_RIEVO_RAIOX_ATAQUE`) e a roda pelo ADT.
- **A rodada 8 passou: os 8 cenários foram provados no horário do ataque.**
  - L10: freestyle e ddic.
  - L11: `RFC_READ_TABLE`.
  - L13: o ABAP Unit e a classe rodada.
  - L14: a ativação.
  - O negativo da L12 se manteve, sem alarme falso.
  - O app devolveu 5 achados e um dossiê de 511 linhas.
  - Nenhum L00 apareceu.
- **O que da revisão continua aberto:**
  - a coleta em job com os achados gravados, para ter memória além das cerca de 48 horas da estatística e para a tela não rodar o motor a cada clique;
  - o registro de quem consultou cada dossiê;
  - a tentativa de uma senha em muitos usuários (a L01 por origem);
  - os cenários de teste que faltam (a revisão lista 18), entre eles o usuário técnico e a L15, que o Speed Up não consegue disparar;
  - o pedido ao Basis por mais eventos no SAL.

### 13/11/2026, 13h15: a coleta de hora em hora e a rodada 9

- **A coleta:**
  - o job `ZRIEVO_RAIOX_COLETA` roda de hora em hora, aos 5 minutos, a partir das 14:05;
  - ele roda o motor sobre a hora que fechou e grava os achados na tabela `ZRIEVO_ACHADO` (a única Z de dado), com uma marca `OK` por hora coletada;
  - assim, o Raio-X guarda memória além das cerca de 48 horas da estatística.
- **A primeira coleta:** gravou as 12 horas anteriores (1h a 12h) com 132 achados. Entre eles há achados reais de outros usuários, por exemplo o `ME02613` com SQL livre pelo ADT e ativações vindo de dois IPs.
- **O app:**
  - as horas já coletadas vêm da tabela;
  - o motor só roda ao vivo da primeira hora sem coleta em diante, em geral a hora corrente;
  - a tela deixa de rodar o motor inteiro a cada clique;
  - a autorização da SM20 também vale para o que está gravado.
- **A guarda é de 30 dias** (decisão de 13/11/2026): a cada execução, a própria coleta apaga da `ZRIEVO_ACHADO` o que passou de 30 dias.
- **Continua desligado:** a coleta só lê o que o S/4 registra e grava a tabela própria. Ela não bloqueia, não manda alerta e não muda configuração.
- **A rodada 9 passou, os 8 cenários no horário do ataque.** O app juntou a hora 12, gravada, com a 13, ao vivo: o L10 do `RXTIEZZI` saiu com 45 acessos, das 12:27 às 13:13, e o dossiê com 786 linhas.
- **O que continua aberto:**
  - o registro de quem consultou cada dossiê;
  - a L01 por origem (uma senha em muitos usuários);
  - os cenários com usuário técnico e com a L15;
  - o pedido ao Basis;
  - o tile no FLP.


### 15 e 16/11/2026: as regras contra quem conhece as regras (a subconversa `raiox-regras`)

- **Ativas no S/4 e já gravando pela coleta de hora em hora:**
  - **L16, dado lido por OData:** serviço sensível ou volume alto;
  - **L17, fora do normal do usuário:** função ou caminho novo, ou volume muito acima do normal, comparado com a linha de base de 30 dias da `ZRIEVO_PERFIL` (tabela nova);
  - **L18, SAP GUI automatizado:** o scripting ligado no perfil do sistema ou a cadência de robô;
  - **L01 por origem:** a mesma origem errando senha em muitos usuários.
- **O que a coleta já gravou até 16/11:** L16 em 8 linhas (817 acessos), L17 em 43, L18 em 24.
- **O leitor da auditoria do HANA:** a classe `ZCL_RIEVO_RAIOX_HANA` só diz se a auditoria está ligada. Ligar é passo do Basis ou do DBA.
- **A rodada 10 (15/11, 09:46):** pegou C9 e C10 no horário do ataque. O C12 (spray) escapou, porque o SAL não gravou o logon falho dos usuários que não existem. O C11 (robô na tela) não foi feito. A subconversa parou depois disso, quando o filtro de segurança da Anthropic barrou a conversa sobre o ataque de senha (spray, C12). O C12 fica sem simulação automática.

- **A conferência do manual** pede IDs do board (`#N`, `OSTA-05`). O RIEVO não tem board e usa `A001`: o manual segue o resto do modelo.

- **O que continua aberto:**
  - **A lupa:** o Basis aprovar a regra e ligar o primeiro filtro, pelo manual.
  - **Ruído de usuários do sistema:** separar o que é do próprio sistema (`SAPSYS`, `DDIC`), que ainda aparece nos achados.
  - **O tile no FLP.**
  - **A tabela lida no SQL livre:** sem a auditoria do HANA, o relatório diz que houve SQL livre, mas não diz o que foi lido.

### 18/11/2026, 8h30: a rodada 11, só de leitura (L16, L17 e L18)

- **Como foi feita:** sem nenhum ataque novo. Os achados da `ZRIEVO_ACHADO` desde 13/11 foram conferidos contra o perfil por hora que a coleta grava da estatística (`ZRIEVO_PERFIL`). O arquivo é [2026-11-18-rodada-11.json](../tecnico/raiox-s4/rodadas/2026-11-18-rodada-11.json), com as consultas e as evidências do Speed Up.
- **O que a coleta gravou:**

  | Dia | L16 | L17 | L18 |
  |---|---|---|---|
  | 15/11 | 7 | 30 | 15 |
  | 16/11 | 14 | 66 | 26 |
  | 17/11 | 36 | 77 | 31 |
  | 18/11, até 8h | 2 | 4 | 9 |

- **C9, L16, provado.** O achado do `RXTIEZZI` (`API_BUSINESS_PARTNER`, 1 chamada, às 09:46:12 de 15/11) bate com a estatística: 1 chamada desse serviço naquela hora, e nenhuma outra. Um caso real também confere: o `ME04892`, em 16/11, chamou três serviços, um deles inexistente (`ZZZ_NAO_EXISTE_SRV`).
- **C10, L17, provado.**
  - **Uso novo:** a `BAPI_BILLINGDOC_GETDETAIL` aparece na estatística do `RXTIEZZI` só em 15/11, às 9h. Por isso é mesmo uso novo.
  - **Volume do `RXTIEZZI` (16/11, 10h):** o achado diz 606 passos, com média de 24 por hora em 71 horas. O perfil tem os mesmos 606 e 1.701 passos nas 71 horas antes (média de 23,96).
  - **Volume do `ME05202` (17/11, 22h):** são 1.035 passos, contra 22 nas 3 horas antes. Também confere.
- **C11, L18, não provado.**
  - **O que confere:** a cadência de robô disparou em 9 usuários reais em 16 e 17/11, como o `ME05202` (1.034 passos de diálogo) e o `MVLCHERUBINI` (181). O número de passos confere com o perfil.
  - **Por que não está provado:**
    - a pausa entre os passos, que é o que a regra mede, só existe na estatística bruta (`SWNC_STATREC_READ`), que não é tabela e não foi relida;
    - o robô controlado do cenário não foi feito em nenhuma rodada.
- **A L18 de configuração:** o `sapgui/user_scripting = TRUE` vale para todos e aparece em toda hora coletada.
- **O painel:** o `raiox.py` passou a aceitar a rodada de conferência (`vereditos` no arquivo), e o painel foi gerado de novo.
- **O que continua aberto:** [A ESCLARECER: provar o C11, pelo robô controlado do cenário ou relendo a pausa na estatística bruta de um caso real; o C12 (spray) segue sem simulação automática.]

## Histórico de versões

| Versão | Data | O que mudou |
|---|---|---|
| 1.0 | 13/11/2026 | As dificuldades, as fontes standard e o plano, antes da revisão do Fable |
| 1.1 | 13/11/2026 | A revisão do Fable 5.2 (as fontes, a estatística, os eventos do SAL, as regras, a prova e os pontos cegos) e o plano ajustado |
