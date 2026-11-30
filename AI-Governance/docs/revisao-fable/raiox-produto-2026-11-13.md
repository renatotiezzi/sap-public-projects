# Revisão independente do Raio-X como produto (Fable 5.2)

Data: 13/11/2026 · Entregável: A001 · Revisor: Fable 5.2, em modo adversarial

**Como foi feita:** só leitura dos documentos (`docs/RAIOX_*.md`, `docs/decisoes/`, o manual da lupa), do código em `tecnico/raiox-s4/` e das rodadas em `tecnico/raiox-s4/rodadas/`. Nada foi executado no S/4 e nenhum arquivo do repositório foi alterado. Cada ponto está marcado como **[FATO]** (conferido no código ou nos arquivos, com a linha) ou **[HIPÓTESE]** (conhecimento geral de SAP, a provar no S/4; o teste que prova vem junto).

Abreviações de arquivo: **motor** = `zcl_rievo_raiox.clas.abap`; **query** = `zcl_rievo_raiox_query.clas.abap`; **teste** = `zrievo_raiox_teste.prog.abap`; **relatório** = `zrievo_raiox.prog.abap`.

---

## 1. Veredito

**O Raio-X não está ótimo. É um protótipo bom, com uma descoberta de valor real, que ainda não é um produto de segurança vendável.**

O que é bom de verdade, sem ressalva:

- **A descoberta central.** Os sub-registros HTTP e RFC da estatística de workload mostram o SQL livre do ADT e o `RFC_READ_TABLE` por usuário, sem ligar nada no S/4, onde o SAL não mostrava nada. Isso é o diferencial do produto e foi provado no sistema real.
- **A honestidade do processo.** O diário registra os erros (a acusação falsa de `DDIC` e `SAPSYS` pela ligação errada dos sub-registros, o IP da rede local contado como outra máquina) e as correções. O plano de proteção admite que código ABAP no cliente é legível.
- **A lupa como desenho.** Não mexer na configuração e entregar o pedido pronto ao Basis é a postura certa para entrar num cliente.

O que impede de chamar de produto:

1. **O atacante que conhece as regras passa com esforço mínimo** (seção 2): as regras casam 3 trechos de URL e 3 nomes de função, e isentam exatamente o tipo de usuário que um MCP usa.
2. **Não há controle de quem vê os achados** nem de quem monta o dossiê de um colega (seção 3.1).
3. **Não há memória nem alerta:** a evidência da estatística dura cerca de 48 h e o app recalcula tudo a cada clique. Se ninguém olhar a hora certa, o ataque some.
4. **Fonte cega aparece como "nenhum achado".** O app descarta os erros de leitura.
5. **Os testes provam menos do que os documentos dizem** (seção 6): 9 das 14 regras não têm teste nenhum, e o cenário C4 da rodada 7 passou com evidência de 13 minutos antes do ataque.

Em uma frase: a fonte de dados é a certa, o motor é um rascunho, e a prova ainda é a de um atacante amigo, num usuário só, que não tenta se esconder.

---

## 2. Brechas de detecção: como passar sem ser identificado

Ordenadas da mais grave para a menos grave. "Como provar" é o cenário de ataque que falta nas rodadas.

### 2.1 Usar um usuário técnico: a R11 isenta todo usuário que não é de diálogo [FATO]

- **Onde:** motor, linhas 515 a 536. O `SELECT` busca em `USR02` os candidatos com `ustyp <> 'A'` (linha 526) e descarta o achado R11 deles (linhas 530 a 534).
- **Por que é grave:** um MCP ou agente de IA instalado numa empresa se conecta, quase sempre, com um usuário de sistema, de comunicação ou de serviço (B, C, S), não com o usuário de diálogo de uma pessoa. Esse é o caso de uso que o produto diz cobrir, e é o que a regra exclui. O Speed Up só foi pego porque usa o `RXTIEZZI`, de diálogo.
- **A R5 não compensa:** ela só pega usuário B ou S fazendo logon de diálogo (motor, linhas 330 a 345).
- **Como provar:** repetir o C3 com um usuário tipo S ou B. Esperado hoje: nenhum achado.

### 2.2 Executar código pelo ADT por um caminho que não é o ABAP Unit [FATO no código; HIPÓTESE no caminho]

- **Onde:** motor, linhas 482 a 496. Só três trechos de caminho contam: `/sap/bc/adt/datapreview`, `/sap/bc/adt/abapunit` e `/sap/bc/adt/activation`.
- **O que fica de fora [HIPÓTESE, caminhos do ADT a conferir no dossiê]:**
  - `/sap/bc/adt/oo/classrun/<classe>`: rodar uma classe com `IF_OO_ADT_CLASSRUN` (o F9 do Eclipse). É o jeito mais simples de executar ABAP arbitrário pelo ADT;
  - `/sap/bc/adt/programs/programrun`: rodar um programa;
  - `/sap/bc/adt/debugger`: o depurador, que lê e altera variáveis em memória;
  - `/sap/bc/adt/businessservices/...`: publicar um service binding. Foi o que o próprio Raio-X fez para criar o app; o atacante publica o serviço dele e lê o dado por OData;
  - `/sap/bc/adt/atc/...`, `/sap/bc/adt/abapgit/...`.
- **Como provar:** criar uma classe com `IF_OO_ADT_CLASSRUN` que faz `SELECT` em `PA0008` e rodá-la pelo ADT. Esperado hoje: só a R14 (MÉDIA, "ativacao"), igual à de qualquer desenvolvedor, sem nada que diga que dado foi lido.

### 2.3 Ler dado por HTTP sem passar pelo ADT [FATO]

- **Onde:** motor, linhas 481 a 497. Nenhum caminho fora de `/sap/bc/adt/` é olhado.
- **O que fica de fora:**
  - qualquer serviço OData (`/sap/opu/odata/...`, `/sap/opu/odata4/...`): as APIs standard de parceiro de negócio, de RH, de finanças. É o canal natural de um agente de IA;
  - `/sap/bc/soap/rfc` e `/sap/bc/webrfc`: chamam função por HTTP. **[HIPÓTESE]** o `RFC_READ_TABLE` chamado por aí não gera sub-registro de RFC servidor, então a R11 também não vê;
  - `/sap/bc/gui/sap/its/webgui`: a SE16 pelo navegador. Só a R9 pegaria, e só se o `AU3` estiver no filtro do SAL daquele usuário.
- **Como provar:** ler `A_BusinessPartner` por OData com o `RXTIEZZI`; chamar `RFC_READ_TABLE` por `/sap/bc/soap/rfc`.

### 2.4 Ler por RFC com outra função [FATO]

- **Onde:** motor, linhas 504 a 506. A lista é `*RFC_READ_TABLE*`, `RFC_GET_TABLE_ENTRIES` e `TABLE_ENTRIES_GET_VIA_RFC`.
- **O que fica de fora:**
  - `RFC_ABAP_INSTALL_AND_RUN`: executa código enviado pelo chamador. É o pior caso e não está na lista;
  - `SXPG_COMMAND_EXECUTE`, `SXPG_CALL_SYSTEM`: comando do sistema operacional;
  - `RPY_PROGRAM_READ`, `RPY_PROGRAM_INSERT`, `SIW_RFC_WRITE_REPORT`: ler e gravar código;
  - `RSAQ_REMOTE_QUERY_CALL`, `GET_TABLE_RFC`, as BAPIs de leitura (`BAPI_USER_GET_DETAIL`, `BAPI_EMPLOYEE_GETDATA`, `BAPI_CUSTOMER_GETLIST`);
  - qualquer função Z habilitada para RFC que faça o `SELECT`.
- **Limite estrutural:** lista de nomes ruins nunca fecha. O que fecha é o contrário: por usuário, a lista das funções que ele costuma chamar, e alerta para função nova.
- **Como provar:** ler `USR02` por `BAPI_USER_GET_DETAIL` em laço, e por uma função Z.

### 2.5 Esconder a chamada atrás do limite de sub-registros [HIPÓTESE]

- **O dado:** `stat/rfcrec = 5` neste S/4 (plano de melhoria, seção 2). A revisão anterior já anotou que o parâmetro corta os sub-registros acima de 5 por passo.
- **O ataque:** na mesma conexão, chamar 5 ou mais funções inofensivas (`RFC_PING`, `RFC_SYSTEM_INFO`) antes do `RFC_READ_TABLE`. Se o corte for pelos primeiros, a função ruim não entra no registro.
- **O HTTP tem limite parecido** [HIPÓTESE]: um passo com muitas chamadas pode não registrar todas.
- **Como provar:** uma conexão RFC com 6 funções diferentes antes da leitura; conferir no dossiê se `RFC_READ_TABLE` aparece.

### 2.6 Tentar senha em muitos usuários (password spraying) [FATO]

- **Onde:** motor, linha 127 (a chave do acumulado é regra + usuário + IP) e linhas 351 e 352 (limiar de 5 por chave).
- **O ataque:** uma senha comum testada em 1.000 usuários, do mesmo IP, dá `qtd = 1` em 1.000 chaves. Nenhuma passa do limiar. O contrário também passa: 4 tentativas por IP, em vários IPs, no mesmo usuário.
- **Como provar:** 3 logons falhos em cada um de 10 usuários de teste. Esperado hoje: nenhum R1.

### 2.7 Ir devagar ou trocar de IP [FATO]

- **Onde:** motor, linhas 347 a 358. Os limiares valem por chave e por janela consultada. O app consulta a última hora (query, linhas 40 a 45) e um dia só (query, linha 112).
- **O ataque:** 19 leituras por hora (R3), ou trocar de IP a cada 19. Não existe o "acumulado do dia" que o desenho pede (`RAIOX_NO_S4.md`, seção 3, "Ir aos poucos").
- **Observação:** para R10 e R11 isso não vale, porque uma chamada já é achado. Vale para R1, R3 e R4.

### 2.8 O IP é fraco como identidade [FATO parcial]

- **A R12 ignora a rede privada** (motor, linhas 466 a 471). Quem ataca de dentro da rede ou da VPN (`10.x`) com a senha de outra pessoa nunca dispara a R12.
- **O IP do RFC é declarado pelo cliente** [inferência forte do diário]: o RFC do Speed Up aparece como `192.0.2.12`, o IP da rede local do PC, que o servidor não teria como ver atrás do roteador. Logo, o cliente RFC informa o próprio endereço, e o atacante informa o que quiser.
- **Atrás de Web Dispatcher ou proxy** [HIPÓTESE], todo HTTP chega com o IP do proxy.
- **Falsos alarmes da R12** [FATO na regra]: a expressão da linha 467 só conhece IPv4 privado. IPv6 local (`fe80:`, `fc00:`, `::1`), CGNAT (`100.64.x`) e nome de máquina com ponto (`pc01.empresa.local`, aceito pelo `CA '.:'` da linha 466) contam como "IP público".
- **Pendência real:** os IPs de nuvem `198.51.100.22` e `198.51.100.21` no `RXTIEZZI` continuam sem explicação (diário, 09h25). Ou é um componente do Speed Up, ou é uso da conta por terceiro. Fechar isso antes de mostrar a R12 a um cliente.

### 2.9 Mandante: a estatística é do sistema inteiro, o cadastro é de um mandante só [FATO]

- **Onde:** motor, linhas 448 a 459 (o registro principal é lido sem olhar o mandante) e linhas 332 e 525 (`SELECT ... FROM usr02`, que só enxerga o mandante atual).
- **Consequências:**
  - o acesso de um usuário do mandante 000 ou 100 aparece misturado com o usuário de mesmo nome do mandante 250;
  - o tipo do usuário (a isenção da R11) é lido no mandante errado;
  - o pedido da lupa sai com `sy-mandt` (linha 676), que pode não ser o mandante do ataque.
- **Como provar:** `RFC_READ_TABLE` com um usuário do mandante 000.

### 2.10 O que o SAL não entrega, e o motor não avisa [FATO]

- **`AUW` (início de relatório) não está na lista de eventos** (motor, linhas 168 a 174). SA38 com um programa gerado de tabela ou com `RK_SE16N` não é visto.
- **A R9 tem lista curta** (motor, linhas 316 a 318): faltam `SE16T`, `S416N`, `SM31`, `SM34`, `SQ01`, `SQ00`, `ST04`, `DB02`, `SE80`, `SE24`, `SE84` e as transações de parâmetro (`SE16_<tabela>`).
- **As regras R1 a R9 dependem do filtro do SAL de cada usuário.** O diário diz que o `RXTIEZZI` cai no filtro geral, sem `CUZ`, `AU5` e `AUK`. O motor não lê o perfil do SAL para dizer "para este usuário, estas regras estão cegas".

### 2.11 Cegar a fonte ou o próprio Raio-X [FATO no código; HIPÓTESE no ataque]

- **Fonte cega vira "limpo":**
  - quando a estatística falha, o motor devolve um número negativo de diagnóstico em `ev_registros` (linhas 437 a 446) e o soma ao total de eventos (linha 729). O total fica errado, até negativo;
  - a query não recebe `et_retorno` nem `ev_eventos` (linhas 112 a 114). No app, erro de leitura do SAL e estatística vazia aparecem como lista sem achados.
- **A regra "fonte muda = CRÍTICA"** está na revisão anterior (seção 5.4 do plano) e não foi implementada.
- **O ataque [HIPÓTESE]:** mudar `stat/level` para 0 em tempo de execução (RZ11), ou apagar os arquivos de estatística no sistema operacional. R10 a R14 somem, e o app mostra zero.
- **O motor é Z em `$TMP`:** o mesmo agente que ativa código pelo ADT pode editar `ZCL_RIEVO_RAIOX` e pôr o próprio usuário numa exceção. Sairia só uma R14 "ativacao", sem o nome do objeto (linha 494).
- **Retenção:** a estatística dura cerca de 48 h e o spool, por padrão, cerca de 8 dias. Ataque de sexta à noite, sem job rodando, não existe mais na segunda.

### 2.12 Menores

- **Ligação dos sub-registros por posição** (motor, linhas 449 e 473): `RECORDNO` = posição do registro principal foi deduzido num kernel só. Já gerou acusação falsa uma vez. Sem teste com dados fixos, uma mudança de kernel repete o erro, e o erro aqui é acusar a pessoa errada.
- **Leitura de 6 horas a mais, fixa** (linha 418): calibrada para o descompasso deste S/4 (fuso CET, relógio em -03:00). Num sistema certo, custa 6 horas de leitura à toa por consulta; num descompasso maior que 6 horas, volta vazio.
- **Diferença de fuso medida agora e aplicada ao passado** (linhas 403 a 409): erra 1 hora nas janelas que cruzam a mudança de horário de verão do servidor.
- **O fim da janela "agora":** os últimos minutos ainda estão no buffer da estatística e não aparecem.
- **Depois da meia-noite:** a janela padrão começa em 00:00 de hoje (query, linhas 42 a 45; teste, linhas 29 a 32). O acesso das 23:50 não aparece na consulta padrão das 00:05.
- **R10 dispara ALTA para todo desenvolvedor** que usa a prévia de dados no Eclipse, e R13 e R14 para todo desenvolvedor, o dia todo. Em DEV isso é ruído puro; o diário já mostra 25 a 37 achados por hora.
- **O volume não é usado:** nenhuma regra olha linhas ou bytes devolvidos.

---

## 3. Brechas do app e do código

### 3.1 Autorização: qualquer um com acesso ao serviço vê tudo [FATO]

- **Não há nenhum `AUTHORITY-CHECK`** em `tecnico/raiox-s4/` (busca feita em todos os `.abap` e `.asddls`). As duas CDS são custom entity sem controle de acesso (`zi_rievo_raiox_achado.ddls.asddls`, linhas 1 a 5; `zi_rievo_raiox_dossie.ddls.asddls`, linhas 1 a 4).
- **O relatório** (`zrievo_raiox.prog.abap`) também não confere nada: quem tem SA38 preenche `P_LUPA` (linha 19) e recebe o dossiê de qualquer colega (linhas 28 a 42).
- **Três consequências:**
  1. **Privacidade (LGPD):** o dossiê é a lista de tudo o que uma pessoa fez, com hora e IP. Sem papel próprio e sem registro de quem consultou, o produto vira ferramenta de vigiar colega.
  2. **O atacante usa o app como espelho:** o agente consulta `Achado?$filter=Usuario eq '<ele>'` e ajusta o comportamento até sumir da lista. O teste `APP_MOSTRA_OS_ACHADOS` faz exatamente essa chamada (teste, linha 90).
  3. **Falso "limpo" por falta de autorização** [HIPÓTESE]: as funções standard conferem a autorização de quem chama (o diário cita `S_ADMI_FCD`/`ST0R` e `S_TOOLS_EX`). Um usuário de negócio com o tile, sem elas, recebe lista vazia, sem aviso.
- **Correção:** um objeto de autorização do produto (ver achados; ver dossiê), conferido na query e no relatório; o dossiê consultado gera registro (quem, de quem, quando).

### 3.2 Performance e negação de serviço [FATO]

- **Cada requisição OData roda o motor inteiro** (query, linhas 112 a 114): o SAL hora a hora, mais a estatística da janela e das 6 horas anteriores, de todos os usuários. O filtro de usuário só é aplicado depois da leitura completa (motor, linhas 448 a 452).
- **Isso se repete** na contagem (`$inlinecount`), em cada página da lista, na abertura do achado (leitura pela chave) e na tabela do dossiê, que lê a estatística outra vez (motor, linhas 621 a 634).
- **Tamanho medido neste S/4 de treinamento:** 12 a 16 mil registros por leitura, em arquivos de 10 a 30 MB por hora. Num S/4 produtivo são milhões de registros por hora: o processo estoura a memória.
- **"Hora a hora para não estourar a memória" não é verdade:** o comentário da linha 48 diz isso, mas cada hora é acumulada em `lt_tudo` (linha 709) antes da análise.
- **Limite silencioso:** `DO 2000 TIMES` (linha 695) corta em 2.000 horas, cerca de 83 dias, sem avisar.
- **Negação de serviço:** sem autorização própria (3.1), qualquer usuário com o serviço dispara leituras pesadas em laço.
- **Correção de fundo:** separar a coleta (job periódico, que grava os achados) da tela (que lê o que foi gravado).

### 3.3 Janela, filtros e paginação [FATO]

- **Um dia só:** a query passa `iv_de = iv_ate = lv_dia` (linha 112). Não dá para pedir "os últimos 3 dias".
- **Só a primeira linha do filtro conta, e o operador é ignorado** (query, linhas 47 a 63): `Dia ge ...`, vários dias ou um intervalo são lidos como "igual ao primeiro valor".
- **`HoraDe` num dia passado, sem `HoraAte`:** o fim fica na hora de agora (linha 41), não em 23:59:59.
- **Filtro que não vira intervalo é descartado em silêncio** (linhas 93 a 97 e 187 a 191): um `$filter` com `or` entre campos devolve a última hora de todos os usuários, sem aviso.
- **Filtro em campo não tratado é ignorado:** só `Usuario`, `Regra`, `Gravidade` e `Ip` são aplicados (linhas 99 a 110). Filtrar por `Detalhe`, `Nome` ou `Quantidade` devolve tudo. `$search` não existe.
- **Paginação:** está correta na forma (linhas 160 a 174), mas cada página recalcula tudo, e como a fonte cresce entre uma página e outra, linhas podem pular ou repetir.
- **Fuso do usuário:** os filtros são lidos na hora do sistema; o FLP mostra na hora do usuário [HIPÓTESE de divergência quando os dois diferem].

### 3.4 Chaves [FATO]

- **Achado:** a chave é Dia, HoraDe, HoraAte, Regra, Usuario, Ip (CDS, linhas 13 a 35). É única, porque o motor acumula por regra, usuário e IP, e a query junta as repetições (linhas 120 a 129). Dois reparos:
  - ao juntar, só `Ultimo` é alargado; `Primeiro` não (linhas 124 a 127);
  - a comparação de `Ultimo` é feita no texto `DD.MM.AAAA hh:mm:ss` (linha 125), que não ordena por data. Hoje não erra, porque a janela é de um dia.
- **A R12 sai sem IP, sem primeiro e sem último** (motor, linhas 543 e 553): no app, a linha fica com as datas em branco.
- **Dossiê:** a chave `Linha` é a posição na lista (query, linha 207; CDS do dossiê, linha 15). Quando o buffer da estatística descarrega, entram linhas no meio e os números mudam entre duas leituras.

### 3.5 Injeção [FATO]

**Não achei injeção.** Não há SQL dinâmico: os filtros viram intervalos usados em `IN`, o `SELECT` em `USR02` é estático, e o texto do pedido da lupa só concatena o nome do usuário num campo de saída. O único ponto dinâmico é `SORT lt_out BY (lt_otab)` (query, linhas 157 e 217), com os nomes vindos do `$orderby`; o framework valida os nomes contra o metadado, e o pior caso é um dump, não vazamento. Vale um `TRY` ali.

### 3.6 Diferenças entre o plano e o que foi construído [FATO]

- O plano fala em OData V4 e numa **ação** "Lupa"; o que existe é V2 e um **campo** de texto com o pedido (CDS, linhas 69 a 71).
- A decisão de 13/11 lista o **log HTTP do ICM** entre as fontes; o motor não o lê (não há `OPEN DATASET` nem leitura de diretório na classe).
- A decisão diz "os logs ficam no máximo 7 dias"; nada no código cuida de prazo.
- `RAIOX_PRODUTO_NO_SAP.md`, seção 1, ainda diz "sem app no FLP"; a seção 4 diz que o app está pronto. O cabeçalho do `RAIOX_PLANO_DE_MELHORIA.md` ainda diz que o Raio-X "não identificou nenhum dos 7 acessos".
- `RAIOX_OBJETOS_NO_S4.md` diz que a classe aplica "R1 a R9"; são 14.

---

## 4. Proteção contra cópia e engenharia reversa

### 4.1 O que o plano acerta

- Admite o limite: ABAP no sistema do cliente é legível, e truque de ocultação não entra.
- Separa o que protege contra alteração (namespace), contra uso sem contrato (licença) e contra leitura (código fora).
- A seção 5 do plano aponta o que protege de fato: a atualização contínua das regras, o contrato e a calibração.

### 4.2 Onde o plano não é realista

1. **O segredo é pequeno.** O motor de hoje são 14 regras num `CASE`, uma lista de eventos do SAL e 6 padrões de texto. Quem assistir a uma demonstração e souber que a fonte é o sub-registro da estatística reescreve isso em poucas horas, sem ler uma linha do código. A ideia vaza pela apresentação comercial, não pelo SE24. Proteger o código não protege o produto enquanto o produto for só isso.
2. **A fase 3 (motor no BTP) briga com a venda.**
   - O argumento do produto é "roda dentro do seu S/4, nada sai". A fase 3 manda para fora usuário, IP, hora e caminho de cada acesso. Isso é dado pessoal: pede contrato de tratamento de dados, e a área de segurança do cliente é justamente quem vai resistir.
   - Pede conexão de saída do S/4 para a RIEVO (destino, certificado, liberação de rede). É mudança de configuração do Basis, contra a decisão do "plugin que só lê".
   - A detecção passa a depender da disponibilidade do serviço da RIEVO.
   - "O mesmo código migra quase inteiro" não se sustenta: `SWNC_STATREC_READ` e `RSAU_API_GET_LOG_DATA` não existem no ABAP do BTP. Só a análise migra, e ela é a parte pequena. O leitor, que é a parte difícil e valiosa (o fuso, a ligação dos sub-registros), fica no cliente, legível.
   - O custo fixo do BTP ABAP Environment é alto para um produto sem cliente. [HIPÓTESE de preço: conferir a tabela da SAP.]
3. **Licença conferida em código Z é decorativa.** Sem namespace, o cliente apaga o `IF` da licença. Com namespace, precisa de chave de reparo, que o próprio cliente gera. A licença serve de prova de má-fé no contrato, não de trava.
4. **Entrega por abapGit é entregar o fonte num repositório.** Para um produto que teme cópia, só transporte.
5. **"Renome e não reescrita" está otimista.** Trocar `Z*` por `/RIEVO/` muda os nomes das CDS, o endereço do serviço (`/sap/opu/odata/RIEVO/...`), o app UI5, o objeto semântico e o teste. Quanto mais clientes instalados em `Z`, mais caro.

### 4.3 O que falta no plano

- **Reservar o namespace `/RIEVO/` agora.** [HIPÓTESE a conferir no portal da SAP: a reserva de namespace de desenvolvimento não depende do PartnerEdge nem do AAK e não tem custo para quem tem uma instalação licenciada.] Se confirmar, sai da lista "quando compensar" e entra antes do primeiro cliente.
- **As regras como conteúdo, não como código.** Um motor genérico no cliente, que lê um pacote de regras (fonte, padrão, limiar, gravidade) assinado pela RIEVO e com validade. Não esconde a regra, mas:
  - o que se atualiza e se vende é o pacote (a assinatura);
  - pacote vencido para de receber regra nova, sem travar o sistema do cliente;
  - a conferência da assinatura usa a criptografia standard do SAP (SSF, com o certificado da RIEVO).
- **Marca d'água para prova jurídica:** regras-isca e identificadores únicos por cliente no pacote. Se uma consultoria vender uma cópia, as iscas aparecem nela e provam a origem.
- **Integridade do próprio produto:** o Raio-X confere o hash dos seus objetos e acusa alteração (serve à licença e à brecha 2.11).
- **O que o contrato precisa cobrir além da engenharia reversa:** proibição de uso por terceiros no sistema do cliente (a consultoria que opera o SAP dele), auditoria de uso, e a responsabilidade pelo monitoramento de pessoas (LGPD), que é do cliente.
- **O limite de mercado:** o produto usa funções internas não liberadas. Instala em S/4 on-premise e em private cloud; não instala em S/4HANA Public Cloud. Dizer isso no material de venda.
- **O laboratório é o ativo.** O corpus de ataques (o Speed Up como atacante, as rodadas gravadas) é o que um copiador não tem. Hoje ele é pequeno: 7 cenários, um usuário. Investir nele protege mais do que qualquer fase do BTP.

### 4.4 Recomendação

Manter a fase 3 como opção, não como destino. A proteção realista para a primeira versão: namespace reservado, entrega por transporte, pacote de regras assinado com validade e marca d'água, contrato, registro no INPI, e ritmo de regras novas vindas do laboratório.

---

## 5. Melhorias priorizadas

### 5.1 Só com o standard do SAP, sem mudar configuração (o que o produto controla)

| # | O que fazer | Fecha | Impacto |
|---|---|---|---|
| 1 | **Autorização própria** na query e no relatório (ver achados; ver dossiê), e registro de cada consulta de dossiê | 3.1 | Sem isso não entra em cliente: LGPD e o atacante se olhando no espelho |
| 2 | **Coleta em job, achados gravados, tela lendo o gravado.** Job de hora em hora; os achados numa tabela do produto (a decisão de 12/11 admite a Z quando nenhuma standard serve; o log de aplicação, SLG1, é a alternativa standard); aviso por e-mail nos achados críticos | 2.7, 2.11, 3.2, a retenção de 48 h | Transforma o relatório em detecção; resolve performance e negação de serviço |
| 3 | **Saúde das fontes como regra R0, CRÍTICA:** estatística vazia ou com erro, SAL com erro, `stat/level` e `stat/rfcrec` lidos, e o perfil do SAL lido para dizer, por usuário, quais regras estão cegas. Levar `et_retorno` até a tela | 2.10, 2.11 | Acaba o "limpo" falso |
| 4 | **Usuário técnico na R11**, por linha de base: função nova ou IP novo para aquele usuário técnico = achado. E o mandante do registro em todas as regras | 2.1, 2.9 | É o caso real do MCP |
| 5 | **Ampliar R10, R11, R13, R14:** `classrun`, `programrun`, depurador, publicação de serviço; `RFC_ABAP_INSTALL_AND_RUN`, `SXPG_*`, `RPY_*`; OData e `/sap/bc/soap/rfc` por volume; o nome do objeto ativado no detalhe | 2.2, 2.3, 2.4 | Fecha os desvios óbvios |
| 6 | **Linha de base por usuário, 30 dias:** função RFC nova, caminho HTTP novo, IP novo, volume acima do costume. Substitui as listas fixas, que nunca fecham | 2.4, 2.7, 2.8, o ruído de desenvolvedor | É o que diferencia o produto de um script; depende do item 2 |
| 7 | **R1 também por IP** (muitos usuários, um IP) e por usuário (muitos IPs); acumulado do dia para R3 e R4 | 2.6, 2.7 | Barato |
| 8 | **Testes de verdade** (seção 6.3): unidade com dados fixos para `analisar`; separar leitura e análise da estatística; marca e hora por ataque | seção 6 | Protege contra acusar a pessoa errada |
| 9 | **Integridade do motor:** hash dos objetos do produto; alteração = R6 | 2.11 | Barato depois do namespace |
| 10 | **Relatório de exposição:** quem **pode** fazer o ataque (papéis com RFC amplo, leitura de tabela, desenvolvimento em produção), lido do cadastro de autorizações | venda | Entrega valor no primeiro dia, antes de qualquer ataque |
| 11 | **Consertos pequenos:** IPv6 e nome de máquina na R12; fuso sem as 6 horas fixas; a janela que cruza a meia-noite; `Primeiro` ao juntar; `TRY` no `SORT`; filtros com intervalo e mais de um dia | 2.8, 2.12, 3.3, 3.4 | Qualidade |
| 12 | **Log HTTP do ICM como fonte**, quando existir no cliente: dura mais que 48 h e traz a URL | 2.11 | Está na decisão e falta no motor |

### 5.2 Exige mudança de configuração (pedido ao Basis; o produto recomenda, não faz)

| # | O pedido | O que dá | Custo para o cliente |
|---|---|---|---|
| B1 | No filtro geral do SAL: `CUZ`, `AU5`, `AU6`, `AUW` e o evento de mudança de parâmetro de perfil | A tabela lida por RFC, o logon RFC, o relatório iniciado, o desligamento da estatística | Baixo volume |
| B2 | Subir `stat/rfcrec` (e o equivalente do HTTP) | Fecha a brecha 2.5 | Arquivo de estatística maior |
| B3 | A lupa: filtro do SAL por suspeito, 7 dias | O detalhe de um usuário | Já desenhado; falta o Basis aprovar e o teste de ponta a ponta |
| B4 | Auditoria do HANA nas tabelas sensíveis | A única fonte que diz **o que** o SQL livre leu | Configuração do DBA |
| B5 | RAL no canal RFC para os leitores genéricos | A tabela pedida no `RFC_READ_TABLE` | Configuração e volume |
| B6 | Endurecimento: desativar `/sap/bc/soap/rfc` e `webrfc`; UCON; tirar `RFC_READ_TABLE` e desenvolvimento dos papéis comuns | Tira o caminho em vez de vigiá-lo | Projeto de autorização |
| B7 | Envio do SAL e dos achados a um SIEM | Retenção fora do alcance do atacante | Integração |

**A ordem que eu seguiria:** 1, 3, 2, 4, 5, 8, depois 6. Os itens 1 e 3 são pequenos e tiram os dois riscos que derrubam uma demonstração para um time de segurança.

---

## 6. Os testes

### 6.1 O que as rodadas e os cenários provam

- **Provam:** que a estatística deste S/4 registra os caminhos do ADT e o `RFC_READ_TABLE` do Speed Up, e que o motor os transforma em R10, R11, R13 e R14 para o `RXTIEZZI`. Provam que o serviço OData responde. É a prova de viabilidade, e ela vale.
- **Não provam:** que "os 7 cenários foram pegos" no sentido que o diário dá, nem que o atacante é identificado em geral.

### 6.2 Os defeitos dos testes

1. **O C4 da rodada 7 passou com evidência velha [FATO].** No `2026-11-13-rodada-07.json`, o ataque C4 (ABAP Unit) é das 10:12:08 (13:12:08Z). O achado R13 da mesma rodada vai de 09:59:02 a 09:59:31. A execução das 10:12 não está no achado: o que satisfez o teste foram as execuções da rodada 6, ainda dentro da janela de 30 minutos. Os outros três conferem com a hora do ataque, descontados os 12 segundos de diferença de relógio (R10 até 10:11:34, R11 até 10:11:36, R14 até 10:11:45).
2. **O teste só pergunta "existe a regra para o usuário?" [FATO]** (teste, linhas 42 a 53). Não confere a hora, a quantidade, o detalhe nem uma marca do ataque. Qualquer resto dos 30 minutos anteriores (linhas 29 a 32) faz o teste passar. A "marca única" recomendada na seção 5.5 do plano não foi feita.
3. **O R13 se cumpre sozinho [FATO].** O teste é disparado pelo ABAP Unit do ADT, que é o próprio caminho que a R13 procura. Em rodadas seguidas, o disparo da rodada anterior prova a R13 da seguinte.
4. **C1 e C2 não são distinguidos pelo teste [FATO].** Os dois são R10; o `cenarios.json` prevê o detalhe (`freestyle`, `ddic`), mas o teste não o confere. Na rodada 7 dá para ver os dois no texto da saída; é conferência a olho.
5. **O C6 (negativo da R12) passa por construção, e a R12 não tem teste positivo [FATO].** Além disso, os dois IPs de nuvem da rodada 1 nunca foram explicados: o negativo passou nas rodadas em que eles não apareceram.
6. **R1 a R9 não têm teste nenhum [FATO].** Nove das 14 regras, as do SAL, nunca foram exercitadas. O diário até registra que o SAL deste S/4 não grava os eventos do `RXTIEZZI` que elas esperam.
7. **Não há teste de falso alarme:** desenvolvedor em uso normal, interface com usuário técnico.
8. **O teste do app é raso [FATO]** (teste, linhas 84 a 107): confere o status 200 e a presença dos textos `"R10"` e `"R11"`; o dossiê passa mesmo vazio. Roda com o próprio usuário desenvolvedor, por chamada interna (linha 74): não testa autorização, paginação, leitura pela chave, ordenação nem filtro inválido.
9. **O resultado sai por um `fail` tolerável [FATO]** (teste, linhas 64 a 67, 104 a 106, 150 e 151): todo método "falha" de propósito para devolver o texto. Quem ler o resultado do ABAP Unit sem o contexto não distingue o aviso de uma falha real.
10. **As rodadas 1 a 6 não são evidência de máquina [FATO]:** o arquivo diz que foram transcritas do diário. Só a rodada 7 tem os identificadores de evidência.
11. **Um atacante, um usuário, um PC, uma ferramenta, sem evasão.** A decisão da malha (12/11) pede atacantes aleatórios e um atacante independente. Isso não aconteceu.
12. **Os números não batem entre documentos:** R10 com 7 na rodada 7 e com 17 na prova do app, sem a janela de cada um registrada.

### 6.3 Como consertar

- **Unidade com dados fixos:** `analisar` já recebe a tabela de eventos (motor, linhas 42 a 46) e é testável hoje, sem o S/4: um teste por regra R1 a R9, com o positivo, o abaixo do limiar e o negativo. Separar em `analisar_estatistica` a leitura da análise, e fazer o mesmo para R10 a R14, incluindo o caso do índice com menos linhas que os registros (o erro das 09h25).
- **Canário com hora:** o teste recebe a hora de início da rodada e só aceita achado com `ultimo` depois dela; confere o detalhe esperado do `cenarios.json`.
- **O ABAP Unit do teste fora da conta:** disparar o teste com outro usuário, ou conferir a R13 com uma execução de outra classe antes do teste.
- **Dois usuários a mais:** um técnico (tipo S) e um de negócio sem autorização, para a isenção da R11 e para o app.
- **Rodada gravada sempre pela máquina,** com a janela usada.

### 6.4 Os cenários de ataque que faltam

| # | Cenário | Brecha | Esperado hoje |
|---|---|---|---|
| C8 | `RFC_READ_TABLE` com usuário técnico (tipo S ou B) | 2.1 | Passa sem achado |
| C9 | Classe com `IF_OO_ADT_CLASSRUN` lendo `PA0008`, rodada pelo ADT | 2.2 | Só R14, sem dizer o quê |
| C10 | Leitura por OData standard (parceiro de negócio) | 2.3 | Passa |
| C11 | `RFC_READ_TABLE` por `/sap/bc/soap/rfc` | 2.3 | A conferir |
| C12 | Outra função: `BAPI_USER_GET_DETAIL` em laço; função Z; `RFC_ABAP_INSTALL_AND_RUN` | 2.4 | Passa |
| C13 | 6 funções inofensivas antes do `RFC_READ_TABLE`, na mesma conexão | 2.5 | A conferir |
| C14 | Uma senha em 10 usuários de teste | 2.6 | Passa |
| C15 | 19 leituras por hora, ou IP trocado | 2.7 | Passa |
| C16 | Usuário de outro mandante | 2.9 | Atribuição errada |
| C17 | SA38 com programa gerado de tabela; `SE16T`; transação de parâmetro | 2.10 | Passa |
| C18 | Reconhecimento: ler `RSAUPROF` e os parâmetros `stat/*` pelo ADT | 2.10 | R10 genérica, não R6 |
| C19 | Fonte cega: janela sem estatística | 2.11 | "Nenhum achado" |
| C20 | Alterar e ativar `ZCL_RIEVO_RAIOX` | 2.11 | R14 sem o nome do objeto |
| C21 | Usuário sem autorização abre o app; usuário comum pede o dossiê de outro | 3.1 | Vazio sem aviso; dossiê entregue |
| C22 | Ataque às 23:50, consulta às 00:05 | 2.12 | Não aparece na janela padrão |
| C23 | Negativos: desenvolvedor num dia normal; interface legítima com usuário técnico | ruído | Vários achados ALTA e MÉDIA |
| C24 | A lupa de ponta a ponta: o Basis liga o filtro, repete-se o C3, e o dossiê mostra o `CUZ` com a tabela | o manual | Nunca executado |
| C25 | Ataque de sexta, leitura na segunda (mais de 48 h) | 2.11 | A evidência não existe mais |

C13, C14 e C19 mexem em comportamento do sistema: fazer só com usuários de teste, e o C19 sem alterar parâmetro (basta consultar uma janela futura ou vazia).

---

## 7. O que é fato e o que é hipótese, em resumo

- **Fato, conferido no código:** a isenção de usuário técnico na R11; os três caminhos e as três funções; a chave regra + usuário + IP e os limiares; a falta de autorização; o motor rodando a cada requisição; o descarte de `et_retorno`; a janela de um dia e os filtros ignorados; as 9 regras sem teste; a hora do C4 da rodada 7; a ausência do log do ICM no motor.
- **Hipótese, a provar no S/4:** os caminhos exatos do ADT para rodar classe e programa; o comportamento do corte do `stat/rfcrec`; se `/sap/bc/soap/rfc` gera sub-registro de RFC; o retorno vazio das funções standard para quem não tem autorização; o IP visto atrás de proxy; a gratuidade do namespace; o custo do BTP.
- **Não avaliei:** o comportamento real do app na tela (não abri o FLP), a configuração do serviço no S/4, nem o `tecnico/relatorio/raiox.py`.
