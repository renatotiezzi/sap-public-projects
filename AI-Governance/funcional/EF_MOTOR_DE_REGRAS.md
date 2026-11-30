# EF: o motor de regras por classe

Entregável: A014

Versão 1.5 · 25/11/2026

A especificação funcional e de arquitetura do motor de regras. Escreve: a conversa de funcional e arquitetura. Constrói: a AI Governance DEV. Valida no S/4: a conversa de funcional e arquitetura ([os papéis](../AGENTS.md)).

## Por que existe

O Renato abriu "Criar uma regra" e viu que ela só aceitava tabela: *"tem que aceitar uma classe estilo BAdI, que você implementa com base... e ele deveria ter criado as regras com base nelas... isso é PRODUTO"*. Hoje o motor é um `CASE` por ID ([auditoria](../docs/AUDITORIA_DE_PRODUTO.md), item 2). Esta EF diz como a regra passa a ser uma classe, igual para o produto e para o cliente, e como saber que ficou certo.

A regra também é o elo de quase todo o [mapa](../docs/ROADMAP.md): "simular no histórico", "observar", "saúde do controle", "versão aprovada" e "uma evidência, várias normas" dependem dela ([fit-gap](FIT_GAP_DO_MAPA.md), ponto 2). Por isso a interface é decidida agora, enquanto a DEV a escreve, e não depois.

## O que já existe (25/11, no repositório)

A DEV já criou a interface `ZIF_AIG_REGRA` (DESCREVER e AVALIAR), o contexto `ZCL_AIG_RG_CONTEXTO`, as classes `ZCL_AIG_REGRA_P01` a `P18` e o instalador do spot (`tecnico/regras/badi/`). O desenho está certo na base:
- a classe diz o que achou, e quem decide o efeito é o estado da regra na empresa;
- a exceção vale para todas;
- a regra do cliente nasce desligada.

Esta EF mantém esse desenho e acrescenta o que falta.

## As decisões que valem aqui

- O portão não barra por padrão ([10/11](../docs/decisoes/2026-11-10-o-portao-nao-barra-por-padrao-identifica-alerta-e-manda-e-ma.md)): nada nesta EF faz a porta barrar sozinha.
- As regras ficam separadas das IAs, com modelos ([25/11](../docs/decisoes/2026-11-25-as-regras-de-governanca-ficam-separadas-das-ias-e-dos-agente.md)).
- A tabela standard quando ela serve, como critério de desenho e não como proibição: não há restrição a criar tabela Z ([a decisão](../docs/decisoes/2026-11-25-criar-tabela-z-nao-tem-restricao.md)).
- O que vai ao cliente é app no FLP, freestyle e visual.
- Onde rodam os agentes está em aberto e não entra aqui.

## Os requisitos

### Fase 1: a porta (agora)

| ID | O requisito | O detalhe |
|---|---|---|
| RF01 | Toda regra da porta é uma classe Z que implementa a interface `ZIF_AIG_REGRA` | As P01 a P18 são classes do produto; a regra do cliente é uma classe dele, no namespace dele. O motor acha todas as classes que implementam a interface e não sabe a diferença. **Sem BAdI, exit nem enhancement:** nada aqui adapta o standard ([a decisão](../docs/decisoes/2026-11-25-a-regra-do-cliente-e-uma-classe-z-nunca-chamada-de-badi.md)) |
| RF02 | O `CASE` sai | `zcl_aig_regras` só lê o estado, chama a interface de regra, aplica o efeito e a exceção. Nenhum `WHEN 'P..'` |
| RF03 | O DESCREVER diz tudo o que a tela precisa | O que já está no `ty_descricao` (ID, grupo, título, porquê, como, gravidade, efeitos, efeito padrão, momento, parâmetros). Acrescentar: **versão** (um número que a classe sobe quando muda o que a regra pega) e **normas** (a lista de controles e normas que ela atende: LGPD art. 46, ISO 27001 A.8.16…), para a saúde do controle e "uma evidência, várias normas" |
| RF04 | O AVALIAR é puro | A classe só lê, e só pelo contexto. Não grava, não chama função que muda o SAP e não lê o banco por fora do contexto. O mesmo contexto dá sempre o mesmo achado. É o que deixa a regra rodar sobre o histórico (RF07) e ser refeita na frente do auditor |
| RF05 | O contexto é uma interface | `ZIF_AIG_RG_CONTEXTO`, implementada por `ZCL_AIG_RG_CONTEXTO`, para que cada classe de regra tenha ABAP Unit com um contexto falso. Hoje o contexto é uma classe FINAL, o que impede o dublê |
| RF06 | Os efeitos, mais o "observar" | Barrar, alertar, esconder, suspender e **observar** (`O`): registra o achado e não avisa nem barra. É o estado "Observando" do mapa e o jeito de ligar uma regra nova sem ruído |
| RF07 | Simular no histórico | O motor roda o AVALIAR de uma regra sobre as chamadas dos últimos N dias da `ZAIG_CHAMADA`, com o contexto montado do registro, sem aplicar efeito e sem gravar. A tela mostra "teria pegado X chamadas de Y IAs", com a lista. A regra do momento DEPOIS não simula, porque a resposta não é guardada, e a tela diz isso |
| RF08 | A regra do cliente que falha não derruba nada | Uma exceção na implementação do cliente é capturada. A porta segue, e a chamada é registrada com o achado "a regra X deu erro", efeito alertar. A regra aparece como "com erro" na tela. Não barra (decisão de 10/11) |
| RF09 | O achado leva o que o resto do produto precisa | No registro: a regra, a **versão** dela, o efeito aplicado, o texto, a quantidade e os objetos que causaram o achado. É o que a EF do modelo dos objetos vai transformar em Caso e Evidência |
| RF10 | A versão ligada fica guardada | Quando a empresa liga uma regra, guarda a versão. Se a classe subir de versão, a tela mostra "mudou desde que foi ligada" (o "conteúdo atualizado com revisão" do mapa). O aviso é a fase 1; pedir nova aprovação fica para a fase 2 |
| RF11 | A tela Regras lê o DESCREVER | A regra do cliente aparece sozinha, desligada, marcada "da empresa, por código", com a classe. "Criar uma regra" ganha a opção **"Regra por código"**, que mostra o spot, a interface e um modelo de classe para copiar, com um exemplo |
| RF12 | O desempenho | A lista das classes de regra e o estado lidos uma vez por chamada, e não por momento |
| RF13 | O motor acha as regras pela interface, sem enhancement | Trocar o spot `ZAIG_REGRAS` e o `GET BADI` pela lista das classes que implementam a `ZIF_AIG_REGRA`, lida do dicionário do próprio SAP (a relação classe e interface, `SEOMETAREL`, ou o `CL_OO_INTERFACE`), sem tabela Z nova. Saem o spot, a definição `ZAIG_BADI_REGRA`, o instalador `ZCL_AIG_BADI_INSTALAR` (que hoje está preso na reserva) e o nome "BADI" dos objetos (ex.: `ZCL_AIG_TESTE_BADI` vira `ZCL_AIG_TESTE_REGRAS`). O teste do CA08 passa a ler as classes pela mesma lista |

### Fase 2: o log (depois da fase 1 aceita)

| ID | O requisito |
|---|---|
| RF20 | As regras L do Raio-X (`zcl_aig_rx_regras`) passam à mesma interface, com o momento `L`, e um contexto montado do evento do log de segurança. Só assim "a mesma regra vale na porta e no log" é verdade |
| RF21 | A F01 (a IA por fora) passa à mesma interface |

## Os critérios de aceite

A revisora valida cada um no S/4, pelo Speed Up. A DEV marca a prova na seção "A entrega".

| ID | O critério | Como se prova |
|---|---|---|
| CA01 | O comportamento não muda | Antes e depois da troca: a ABAP Unit da `ZCL_AIG_PORTA` em 29 de 29, o atacante em 24 de 24 e o modo REGRAS em 14 de 14 |
| CA02 | O `CASE` saiu | O fonte de `zcl_aig_regras` no S/4 sem `WHEN 'P` |
| CA03 | Cada regra P tem teste | Uma ABAP Unit por classe P, com o contexto falso (RF05), todas verdes |
| CA04 | A regra do cliente funciona só por classe | Uma implementação de exemplo no namespace do cliente (ex.: `ZCL_CLI_RG_PEDIDO_FDS`, pedido de venda no fim de semana), sem tocar no nosso código. Ela aparece na tela, desligada. Ligada em "alertar", uma chamada real pela porta fica na `ZAIG_CHAMADA` com o ID dela. Em "barrar", a mesma chamada é barrada |
| CA05 | A regra que falha não derruba | Uma implementação de exemplo que levanta exceção: a porta responde, a chamada é registrada e o achado "deu erro" aparece |
| CA06 | Simular confere com o banco | "Teria pegado X" numa regra de exemplo, e o mesmo X por uma consulta direta na `ZAIG_CHAMADA` |
| CA07 | Observar não incomoda | Com o efeito `O`, o achado é registrado, sem alerta e sem barrar |
| CA08 | O AVALIAR é puro | Nenhuma das classes P tem INSERT, UPDATE, MODIFY, DELETE, COMMIT ou CALL FUNCTION que mude o SAP. A conferência é automática (um teste que lê o fonte, ou o ATC) |
| CA09 | Nenhuma decisão contrariada | A revisora cruza com `docs/decisoes/` |

**A dependência de fora:** o CA01 e qualquer critério que mexa na `ZCL_AIG_PORTA`, na `ZCL_AIG_RG_API`, na `ZCL_AIG_GR_API` ou na `ZCL_AIG_FERRAMENTAS`, ou que rode o instalador da interface de regra, esperam o Speed Up. Esses 5 objetos estão presos em reservas que o `sap_reconcile` não resolve, e a correção está sendo posta no main pela sessão Speedup - DEV (25/11). Os critérios que não tocam esses objetos (o contexto como interface, o DESCREVER com versão e normas, as classes P com o teste) seguem antes. Nenhuma reserva se contorna por outra capacidade.

## Fora do escopo

- O modelo dos oito objetos (Caso, Evidência, Controle…): é a próxima EF. Aqui o achado só leva os campos que ela vai precisar (RF09).
- Trocar a tela por Fiori elements, a aprovação de nova versão (fase 2), as regras L (fase 2) e onde rodam os agentes.

## As decisões técnicas desta EF

- **O achado na `ZAIG_RG_RISCO` (RF09), 25/11:** sim, acrescentar a versão, o efeito aplicado (inclusive o `O` de observar, no lugar da marca no texto), a quantidade e os objetos (os da última ocorrência, até 255 caracteres). Não é tabela nova, então não contraria a decisão de 12/11. A tabela soma por dia, IA e regra: estes campos guardam a última ocorrência, e a `chamada_id` liga ao registro completo. Quando a EF do modelo dos objetos definir o Caso e a Evidência, o detalhe de cada ocorrência passa para lá, e a `ZAIG_RG_RISCO` fica como o resumo do dia.

## A entrega

A DEV marca cada critério com a data e a prova; a revisora marca o "validado".

- [x] CA01, o comportamento não muda: feito pela DEV em 25/11, com o motor por classe no ar.
  - **O atacante, antes e depois da troca:** antes, 24 de 24 no modo DIA e 14 de 14 no modo REGRAS (`evi_a32bf091acf64499b3db50fe8e708308`); depois, também 24 de 24 e 14 de 14 (`evi_ac1f170de5f94488a7e0c11dc06dc32d`).
  - **Os 29 testes da porta, com os IDs P:** 29 de 29 sobre o motor novo, na `ZCL_AIG_TESTE_PORTA` (`evi_cfd20b5b38b342a69d9339099414f119`). É o include do repositório numa classe de teste global, porque o include está preso numa reserva do Speed Up. Sem TEST-INJECTION fora do include, o caso "sem licença" fica no include.
  - **O include preso no S/4:** ainda usa os IDs R e dá 21 de 29 (antes, 24 de 29). Os 3 testes a mais ligam a R06 com a função de credencial: o motor antigo avaliava qualquer regra do catálogo com função, e o novo tem uma classe por regra. No catálogo real, só a P06, a P08, a P09 e a P10 têm função, por isso o atacante não mudou. O include novo sobe quando a reserva sair.
- [x] CA02, o `CASE` saiu: feito pela DEV em 25/11. O fonte da `ZCL_AIG_REGRAS` no S/4 não tem `WHEN 'P` nem `GET BADI` e acha as regras pela `SEOMETAREL` (`evi_7cfab9fbaca1426ca6e8859c1bb9ac1c`).
- [x] CA03, cada regra P tem teste: feito pela DEV em 25/11.
  - A `ZCL_AIG_TESTE_BADI` testa uma por uma, com o contexto falso `ZCL_AIG_RG_CONTEXTO_FALSO` (a `ZIF_AIG_RG_CONTEXTO`, RF05): P01, P02 (o usuário compartilhado e o de pessoa), P03, P04, P05, P06, P08, P09, P10 (pela função), P11, P16 (o teto do dia e o da hora), P17, P18, a regra da empresa, a C01 e a C99. A P07 e a P12 estão na `ZCL_AIG_TESTE_DOCUMENTOS`.
  - Os textos são os do `CASE` antigo.
  - Prova: 19 de 19 verdes no S/4 (`evi_d21a406a526c4ea9a28ddad0f1ac512e`) e 9 de 9 (`evi_0253ffb7c38e4025840b8590fc7b6d40`).
  - **Validado pela revisora em 25/11:** rodei a `ZCL_AIG_TESTE_BADI` no S/4, 19 de 19 (`evi_3ec7b08f53764159b848209e71772506`). Cada classe P tem um teste do caso que pega e, onde importa, do que não pega. O contexto falso implementa a `ZIF_AIG_RG_CONTEXTO`, então o RF05 também está cumprido.
- [ ] CA04, a regra do cliente só por classe: a chamada real foi refeita pela DEV em 25/11, pelo ajuste da revisora; falta a tela.
  - **O exemplo é por função, sem lista de tabelas:** a `ZCL_CLI_RG_PEDIDO_FDS` (versão 2) pega a chamada que exerce "Ler comercial", função que vem da categoria do objeto pelo que o SAP sabe dele, no dia escolhido.
  - **O objeto é de vendas mesmo:** a VBAK, "dado comercial (grupo de autorização VA)".
  - **A chamada real da PROVA-DENTRO pela porta:**
    - em "alertar", passou com a regra C01 na `ZAIG_CHAMADA` e, no risco, a versão 2 e o objeto VBAK;
    - em "barrar", foi barrada com `REGRA_DE_GOVERNANCA` C01;
    - a T001, que não é comercial, não foi pega.
  - **A preparação, desfeita no fim:** a PROVA-DENTRO usou o acesso COPILOT-DE-VENDAS-CA, que tem a função, e ele ficou sem horário. O cadastro e o acesso voltaram como estavam.
  - Prova: `evi_5743dcbde17f4b9db9c66b2ca52130af`.
  - Falta: a tela, pela `ZCL_AIG_RG_API`, presa numa reserva.
- [x] CA05, a regra que falha não derruba: feito pela DEV em 25/11.
  - A C99 (`ZCL_AIG_REGRA_EXEMPLO`, que divide por zero) foi ligada em barrar.
  - A porta respondeu 200, a chamada passou e foi registrada, e o risco tem "A regra C99 deu erro e não foi aplicada: CX_SY_ZERODIVIDE" em alerta.
  - Prova: `evi_a8b9d9d5e97a48caa49d786a96798405`.
- [ ] CA06, simular confere com o banco: o número foi provado pela DEV em 25/11; falta a tela.
  - O `simular_historico` da P11, com teto de 3 linhas em 7 dias: "teria pegado 94 de 326 chamadas, de 4 IAs". A consulta direta na `ZAIG_CHAMADA` dá as mesmas 94, de 4 IAs.
  - A P07 (momento DEPOIS) diz que não simula.
  - Prova: `evi_a915d32941764916bfcea5ad42b3a0a8`.
  - Falta: a tela, pela `ZCL_AIG_RG_API`, presa numa reserva.
- [x] CA07, observar não incomoda: feito pela DEV em 25/11.
  - A C01 em "observar": a chamada real passou, e o achado ficou na `ZAIG_RG_RISCO` com o efeito O, no campo (RF09), sem barrar.
  - Prova: `evi_a8b9d9d5e97a48caa49d786a96798405`.
  - **Ajuste da revisora, feito em 25/11:** no observar, a `ZAIG_CHAMADA` não marca mais a regra. O motor não entrega o achado em observar à porta e o grava só no risco. Na chamada real, a C01 em observar ficou só no risco, com o efeito O. A chamada mostra a E01, a regra da empresa que também alertou (`evi_5743dcbde17f4b9db9c66b2ca52130af`).
- [x] CA08, o AVALIAR é puro: feito pela DEV em 25/11.
  - O teste `ca08_avaliar_puro` lê no S/4 o fonte de cada método das 18 classes de regra (fora o DESCREVER, que lê o catálogo para a tela) e falha em INSERT, UPDATE, MODIFY, DELETE, COMMIT, ROLLBACK, CALL FUNCTION, SELECT, OPEN CURSOR ou EXEC SQL.
  - A P02 e a P18 saíram do banco: o usuário compartilhado e o tipo do usuário vêm do contexto, e quem suspende a IA é o motor.
  - Prova: verde no mesmo `evi_d21a406a…`.
  - **Validado pela revisora em 25/11, com dois limites:**
    - O teste lê o fonte de verdade no S/4 e é mais rígido que a EF (proíbe até o SELECT). A P02 e a P18 tiradas do banco é o desenho certo.
    - **Limite 1:** ele vê o comando direto, não a chamada a outra classe que grave (ex.: `zcl_x=>gravar( )`). Para isso, a regra de revisão: uma classe de regra só chama o contexto e as classes puras do produto (`zcl_aig_politica`, `zcl_aig_ferramentas=>na_lista`). A revisora confere isso a cada classe nova.
    - **Limite 2:** a lista de classes é fixa no teste. Ao subir o spot, o teste deve ler as implementações do spot (todas as classes da interface de regra), para a regra nova do cliente entrar sozinha na conferência.
- **Validação da revisora em 25/11, no S/4, depois do motor por classe:**
  - **CA01 validado:** a `ZCL_AIG_TESTE_PORTA` está em 29 de 29 (`evi_9f508e00…`). O include antigo da `ZCL_AIG_PORTA` (os IDs R) sai quando a reserva soltar, para a classe da porta também ficar verde.
  - **CA02 e RF13 validados:** li o fonte da `ZCL_AIG_REGRAS` no S/4. Não tem `WHEN 'P` nem `GET BADI`, e acha as regras pela `SEOMETAREL` (`evi_7f19f2aa…`, `evi_a73fb0d2…`).
  - **CA05 validado:** a C99 deu `CX_SY_ZERODIVIDE`, a chamada passou e o achado "deu erro" ficou em alerta (`ZAIG_RG_RISCO`, `evi_1bd94e79…`).
  - **CA07 validado, com um ajuste:** o efeito `O` está no campo, e a chamada passou. Mas a `ZAIG_CHAMADA` marca a C01 na chamada permitida, e a Investigação a mostra como "permitida: C01…". Ajuste: a regra em observar não marca a `ZAIG_CHAMADA.REGRA`; o detalhe fica no achado (a `ZAIG_CH_ACHADO` da [EF dos objetos](EF_OS_OITO_OBJETOS.md)).
  - **CA04, o mecanismo validado; o exemplo, não.** As chamadas reais estão na `ZAIG_CHAMADA` (a C01 passou em alertar e barrou em barrar, `evi_3679ae96…`). Mas o exemplo de regra do cliente **checa uma lista de tabelas** (`VBAK,VBAP,VBEP,VBKD,VBPA`). É exatamente o que o Renato rejeitou. O texto gravado ainda diz "T001 é do pedido de venda", e a T001 é a tabela das empresas. Ajuste: o exemplo usa a função ou a categoria do objeto que o contexto já entrega (ex.: a função "vendas"), sem lista de tabelas. A prova é refeita com um objeto que seja de fato de vendas.
  - **CA06:** o número 94 foi provado pela DEV; falta a tela (a `ZCL_AIG_RG_API` presa).
- **Validação da revisora em 25/11, depois dos dois ajustes:**
  - **CA07 validado:** na chamada real, a C01 em observar ficou só na `ZAIG_RG_RISCO` (efeito `O`, versão 2, `evi_17688e28…`). A `ZAIG_CHAMADA` dessa chamada mostra a E01, que também alertou, e não a C01 (`evi_9a7a3634…`).
  - **CA04 validado no motor e no exemplo; falta a tela:**
    - Li no S/4 o AVALIAR da `ZCL_CLI_RG_PEDIDO_FDS`. Não há lista de tabelas: ela usa a função ("Ler comercial") que o contexto entrega pela categoria do objeto, e o dia (`evi_7a2e9024…`, `evi_81a4638e…`).
    - As chamadas reais: em alertar passou com a C01, em barrar deu `B` com a C01, e a T001 não foi pega.
    - A regra aparecer na tela Regras ainda espera a `ZCL_AIG_RG_API` soltar.
- [ ] CA09, nenhuma decisão contrariada

## Histórico de versões

| Versão | Data | O que mudou |
|---|---|---|
| 1.0 | 25/11/2026 | A primeira versão: a fase 1 na porta, a fase 2 no log, nove critérios de aceite |
| 1.1 | 25/11/2026 | A dependência do Speed Up: os 5 objetos presos em reserva e o que segue antes |
| 1.5 | 25/11/2026 | CA07 validado; CA04 validado no motor e no exemplo (pela função, sem lista de tabelas), falta a tela |
| 1.4 | 25/11/2026 | A validação da revisora do motor por classe: CA01, CA02, CA05, RF13 validados; CA07 com um ajuste (o observar não marca a chamada); CA04 com o exemplo a refazer (sem lista de tabelas) |
| 1.3 | 25/11/2026 | Sem BAdI: a regra é uma classe Z que implementa a interface, e o motor a acha pelo dicionário do SAP (RF13); sai o spot e o instalador; o nome BAdI sai dos documentos |
| 1.2 | 25/11/2026 | A decisão técnica do achado na ZAIG_RG_RISCO; o CA03 e o CA08 validados pela revisora, com os dois limites do CA08 |
