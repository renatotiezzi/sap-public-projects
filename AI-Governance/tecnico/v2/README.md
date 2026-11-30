# A V2 das quatro telas

Entregável: A008

A V2 nasce ao lado da V1, sem tocar nela ([a decisão](../../docs/decisoes/2026-11-26-as-telas-mudam-por-versao-a-v1-fica-a-v2-nasce-ao-lado.md)). O que cada tela muda está na [aprovação das quatro telas](../../funcional/APROVACAO_DAS_QUATRO_TELAS.md) 1.1. A comparação V1 × V2 decide o que fica de cada uma, e o merge vem no fim.

## Onde mora cada coisa

| App V2 | BSP | Atalho | Pasta | Situação em 26/11/2026 |
|---|---|---|---|---|
| Raio-X V2 | `ZAIG_RAIOX_V2` | `#AigRaioXV2-display` | [raiox/](raiox/) | No ar e conferido na tela em 26/11 à noite: lê o `/sap/bc/zaig/investigacao` (as rotas `v2/*`), sem código no texto principal; as barradas do gráfico são neutras |
| Torre de Controle V2 | `ZAIG_TORRE_V2` | `#AigTorreV2-display` | [torre/](torre/) | No ar e conferido na tela em 26/11 à noite: largura cheia, os 4 números com o micrográfico (tile 2×1) e "Pedem você" pelos pontos |
| IA & Agentes V2 | `ZAIG_IAS_V2` | `#AigIasV2-display` | [ias/](ias/) | No ar e conferido na tela em 26/11 à noite: lê o `/sap/bc/zaig/guardrails` (as rotas `v2/*`), sem o ID da regra nem nome de tabela no texto principal |
| Guardrails V2 | `ZAIG_REGRAS_V2` | `#AigRegrasV2-display` | [guardrails/](guardrails/) | No ar e conferido na tela em 26/11 à noite: os números sem texto cortado, o painel da regra como coluna lateral e o texto da D4 |

- **O launchpad:** a [`ZCL_AIG_FLP_V2`](zcl_aig_flp_v2.clas.abap) põe o atalho e o tile no catálogo `ZAIG_GOVERNANCA` e cria a seção "Versão 2" na página `ZAIG_GOVERNANCA`, abaixo dos quatro tiles de hoje. Um app V2 novo entra como mais uma linha no método `APPS`, e a classe roda de novo: ela só grava o que falta.
- **A V1 não muda.** O back end só ganha coisas: o serviço `/sap/bc/zaig/investigacao` ganhou as rotas `v2/*`, que a V1 não chama.

**A conferência pelo servidor (26/11/2026, 18:45):** os três BSP estão servidos (`sap.ui5.app.check`: `aig.raioxv2`, `aig.torrev2` e `aig.iasv2`, com o `index.html`). Os três tiles estão na seção "Versão 2" (`/UI2/PGSECAIC`, posições 1 a 3), os três atalhos estão no índice (`/UI2/PB_C_TMM`) e o cache do launchpad foi invalidado. A `ZCL_AIG_IA2` responde com as 9 IAs e os 3 casos abertos da rodada D6: PROVA-CURIOSA (crítico, 75 pontos), PROVA-FORA-SIST (médio, 18) e PROVA-DENTRO (médio, 15). A conferência na tela (A1 a A7) e os prints esperam uma sessão no launchpad: nenhum dos quatro navegadores conectados (os três Chromes e o do app) estava logado no S/4, e a senha é passo do Renato.

**Os prints** estão em [`docs/evidencias/2026-11-26-telas-v2/`](../../docs/evidencias/2026-11-26-telas-v2/): os da V2 (`raiox-*`, `torre-*`, `ias-*`, `regras-*` e o `launchpad.jpg`) e os da V1 no mesmo dia, para o lado a lado (`v1-investigacao.jpg`, `v1-monitor.jpg`, `v1-ias.jpg` e `v1-regras.jpg`).

**A conferência na tela (26/11/2026, 22h30, no launchpad com o login do Renato, janela de 1366 × 768):**

- **O launchpad.** A seção "Versão 2" estava vazia: os quatro tiles foram criados sem o saco `tileProperties`, de onde o launchpad tira o título. Com o título gravado, a página inteira caiu ("no closing braces found"): os IDs que o `create_uuid_c22` gerou para a seção e os itens têm `{`, que o UI5 lê como binding. A [`ZCL_AIG_FLP_IDS`](zcl_aig_flp_ids.clas.abap) trocou os 3 IDs com chave (sobram 0) e invalidou o cache; as classes que criam tiles agora usam o `ZCL_AIG_FLP_IDS=>ID_LIMPO` e gravam o título e o subtítulo no `tileProperties`. Hoje a página mostra os 4 tiles da V1 e os 4 da V2, todos com título.
- **Raio-X V2 e IA & Agentes V2 davam 404.** A cópia da V1 trocou o nome do serviço junto com o do app (`/sap/bc/zaig/raioxv2` e `/sap/bc/zaig/iasv2`, que não existem). Voltaram para `/sap/bc/zaig/investigacao` e `/sap/bc/zaig/guardrails`, onde as rotas `v2/*` moram.
- **A2, zero código no texto principal.** Lido nó a nó em cada tela, só o que está visível. Raio-X: "Os dias" e o cartão "Dados lidos" mostravam o nome da tabela, o ID da regra e o nome da classe; agora mostram a descrição da tabela e o motivo sem o ID, e o código fica na dica da linha. IA & Agentes: saíram o "(regra P02)" da faixa, do aviso da ficha e do passo da pendência (`ZCL_AIG_IA2`), e o "ao pedir KNA1" dos cartões. Torre: nada. Guardrails: só o ID pequeno e cinza no fim do título, como a resposta 2 da aprovação pede. Sobram no texto visível só o nome do usuário técnico (`ZAIG_MCP_TST`, `RXTIEZZI`) e o número do caso, que são dados, não código.
- **A3, o vermelho.** As barradas do gráfico do Raio-X V2 eram vermelhas; agora são neutras. O vermelho que sobra nas quatro telas é o do caso crítico aberto da PROVA-CURIOSA.
- **A4, os números.** "Pedem você" = 3 casos abertos e 0 pendências, igual à `ZAIG_CASO`: PROVA-CURIOSA 75, PROVA-FORA-SIST 18 e PROVA-DENTRO 15 (a Torre agora põe o de 18 antes do de 15).
- **A6, a primeira tela.** A Torre ficava numa coluna estreita (faltava o `fullWidth`), com o micrográfico espremido num traço e o rodapé cortado; o Guardrails cortava subtítulos, o rodapé de "Barradas" e os filtros ("Na p…", "Pedem a…"), e o painel da regra espremia a lista. Corrigidos: tiles 2×1 onde há número e gráfico, os filtros com largura, o painel como coluna lateral.
- **Os ajustes das notas (Validação, 27/11/2026, §9 da aprovação 1.2):** Raio-X: o "sem histórico antes da foto" aparece uma vez, acima dos números; a idade da foto ("foto de há 22 h") fica ao lado de "Atualizar a investigação"; a tabela aparece pela categoria ("usuários e senhas"), nunca pelo texto cru do SAP. Torre: os 4 números em 4 colunas iguais na largura toda; o "−313 desde ontem" já era neutro (conferido na cor da tela). IA & Agentes: a faixa vermelha fala só do caso crítico, e os agentes parados vão numa faixa laranja à parte; a fila do Investigador é "itens na fila", porque "caso" é só o `ZAIG_CASO`. Guardrails: a norma em cinza, sem cara de link.
- **Não conferido aqui:** o A5 (os botões gravam), porque "É esperado" fecharia um dos 3 casos abertos, que ficam intactos; o A1 e o A7 são da Validação, com os prints lado a lado.

## O Raio-X V2

| O que é novo | Como | De onde vem |
|---|---|---|
| O nível pelo Caso | Crítico, Alto, Médio e Baixo vêm da gravidade do Caso aberto (estado N ou A). Sem caso aberto, o nível é "Normal", em cinza. A lista começa pelo maior caso | `GET v2/nivel` → `ZCL_AIG_RX2=>nivel`, sobre a `ZAIG_CASO` |
| "O normal dela" | Acima de cada número: a média por dia nos 14 dias antes da foto, e a média na foto. Sem nenhuma chamada nos 14 dias antes, diz "sem histórico antes da foto" | `GET v2/normal` → `ZCL_AIG_RX2=>normal`: a mesma janela de 14 dias do gatilho, sobre a `ZAIG_CHAMADA` (e, para a pessoa, os objetos da E070 e da E071) |
| O caminho | 4 nós: pessoa → IA → o que pediu → o dado. Só o nó do dado leva cor: azul quando tudo foi barrado, laranja quando passou | `GET v2/caminho` → `ZCL_AIG_RX2=>caminho`: `ZAIG_CHAMADA` (`HUMANO`, `USUARIO`, `AGENTE_ID`, `FERRAMENTA`, `ALVO`, `CATEGORIA`), `ZAIG_CATEG`, `DD02T` |
| Zero código no texto | O cartão diz a categoria do dado e o motivo em frase. O ID da regra, a tabela, o pacote e a ordem vão para "Ver detalhe técnico" | O controlador |
| "É esperado" e "Virar pendência" | Chamam a ação `fechar` do Caso, com a classificação E (mais a nota) ou P (mais o dono, o prazo e a nota). Só aparecem quando o sujeito tem caso aberto | OData V4 `ZUI_AIG_OBJETOS_O4`, `Caso(<id>)/…fechar` |
| Anterior e próximo | Os botões ao lado de "Atualizar a investigação" | A lista |
| A cor | A barrada é azul (o controle funcionou). O risco do tema e a tabela sensível ficam em laranja. O vermelho só aparece no nível Crítico, que é o caso crítico aberto | O controlador e o CSS |

**As escolhas técnicas (minhas):**
- **A lógica nova mora numa classe nova** (`ZCL_AIG_RX2`), e não na `ZCL_AIG_INV_HTTP`. A classe da V1 ganhou só as três linhas `WHEN` que chamam a nova. O merge no fim fica simples.
- **O caminho mostra uma linha só**, a mais importante, para a primeira tela caber em 5 blocos (A6). A nota diz quantos caminhos mais existem.
- **O `NetworkGraph` não entrou:** para 4 nós ele pesa mais do que ajuda. Os nós são cartões pequenos com ícone, como pede a aprovação.

**O que falta provar** [A ESCLARECER: os casos estão todos fechados no S/4 (9 de 9). Para provar o nível, os botões e o A5, é preciso uma rodada do atacante que abra um caso (D6).]

## A Torre de Controle V2

Um app novo e enxuto, e não a cópia do Painel V1 com remendos: saem "O que aconteceu", "Os casos", "Mostrar mais casos", o relato do dia e o diálogo (resposta 1: tudo isso mora no Raio-X).

| O que é novo | Como | De onde vem |
|---|---|---|
| A frase do dia, com a cor pela regra | Vermelho (`Error`) só com caso crítico aberto; laranja com caso ou pendência aberta; azul quando a porta barrou e nada pede ninguém; verde quando nada aconteceu. Sem nome de tabela e sem a linha que repetia os números | `ZAIG_CASO`, `ZAIG_PEND` e a mesma `ZAIG_KPI_DIA` |
| Os 4 números com o micrográfico | `LineMicroChart` por hora (um dia) ou por dia (7 e 30 dias). A variação vem em número ("−4 desde ontem"), e a cor diz bom (verde) ou neutro, nunca o sentido da seta. "Chamadas" é sempre neutra. O filete laranja só aparece no número anormal | `ZAIG_KPI_DIA` |
| "Casos abertos" no lugar de "Casos graves" | Conta o Caso novo nos estados N e A. O rodapé diz quantos abriram no período | OData V4 `ZUI_AIG_OBJETOS_O4`, `Caso` |
| "Pedem você" | Até 3 itens, pela gravidade e pelo prazo. O caso abre o Raio-X V2 naquela IA. A pendência abre o painel lateral (`FlexibleColumnLayout`) com iniciar, corrigir e fechar, as ações que a Pendência já tem. Sem nada pendente, uma linha "Nada pede você agora" | `Caso` e `Pendencia` |
| Clicar no número filtra a tela | Filtra as IAs (e "Pedem você", no número de casos), com uma faixa que diz o filtro e o tira. Não abre diálogo | A tela |
| As IAs no período | Até 5 e "5 de N · ver todas", sem rolagem interna. O selo é uma palavra: Caso aberto, Alerta (entrou por fora), Barrada (azul), Ativa, Sem uso. A IA que já está em "Pedem você" aparece só com o selo. O nome abre o Raio-X V2 | `ZAIG_KPI_DIA`, `Agentes` e o `Caso` |
| O gráfico | Permitidas em verde, a barrada em cinza e o caso aberto em laranja. Clicar num ponto diz os números daquela hora | `ZAIG_KPI_DIA` e `Caso` |

**As escolhas técnicas (minhas):**
- **O micrográfico de 24 horas vira um micrográfico de dias** nos períodos de 7 e 30 dias, para o desenho seguir o período escolhido.
- **"Pedem você" sem nada pendente** é uma linha com ícone, não o `IllustratedMessage`: ele ocupa altura demais para a primeira tela (A6).

## O Guardrails V2

Uma cópia do app V1 das regras (`ZAIG_REGRAS`), ajustada no que a aprovação manda (seção 2). O assistente "Criar uma regra", as abas Funções de IA e Categorias de dado, as exceções e as quebras continuam iguais.

| O que muda | Como | De onde vem |
|---|---|---|
| O título | "Guardrails", com "O que vale?". Sai a explicação de P, L e F. Os botões: "Criar uma regra" e "Ativar um modelo" | — |
| A frase | "31 de 40 regras ligadas. Nesta semana a porta barrou… e … passaram com alerta." Azul; laranja só quando alguma regra pede atenção | A rota `catalogo` da V1 e o `v2/atencao` |
| Os 4 números | **Ligadas** (com o `HarveyBallMicroChart`), **Barradas** (a coluna dos 7 dias em cor neutra), **Com alerta** e **Pedem atenção** (novo). Clicar filtra a lista. Saíram "Achados no log", "IA por fora" e "Em breve", que virou uma linha no fim da lista | `catalogo` e `GET v2/atencao` → `ZCL_AIG_RG2` |
| "Pede atenção" | A definição da 2.2: ligada em Alertar e quebrou na semana sem que nenhum achado entrasse num caso; ou uma exceção vencida; ou ligada num modelo ativo e desligada à mão. A tela abre nesse filtro | `ZAIG_RG_EST`, `ZAIG_RG_EXC`, `ZAIG_MODELO_RG`, `ZAIG_RG_MODELO`, `ZAIG_CH_ACHADO` e `ZAIG_CASO_ACH` |
| O gráfico | A barrada em cinza, o alerta em laranja | `catalogo` |
| Os modelos | Sem a lista de códigos: "18 de 18 ligadas" com o micrográfico, a frase, o estado e o botão | `catalogo` |
| Os filtros | "Na porta / No log / Por fora" por extenso e "Pedem atenção / Ligadas / Todas" | A tela |
| Os temas | "8 de 9 ligadas", o micrográfico e "1 pede atenção" | `catalogo` e `v2/atencao` |
| O cartão em 5 partes | (1) o ícone da função e o título, com o ID pequeno e cinza no fim; (2) "● Ligada · Barra" com o interruptor; (3) a coluna dos 7 dias, neutra, e o número; (4) "Por que existe" em até duas linhas, com a norma em cinza; (5) o menu "…" com Ajustes, Exceção e Quebras. A borda de cima segue o estado: azul barra, laranja alerta, cinza desligada | `catalogo` e `v2/atencao` (a série) |
| A P02 no cartão | Conta "IAs-dia" (as IAs diferentes por dia), não as chamadas: a calibração da D3 | `v2/atencao` |
| O painel lateral da regra | Abre no clique do cartão ou em "Ajustes" (`FlexibleColumnLayout`): o efeito, os parâmetros com "Gravar", como a porta confere, o porquê, a ficha (de fábrica, antes, gravidade, função, os modelos pelo nome e a última mudança), as exceções e o link das quebras | As rotas POST da V1: `efeito`, `parametros`, `excecao` |

**As escolhas técnicas (minhas):**
- **A lógica nova mora na `ZCL_AIG_RG2`**; a `ZCL_AIG_RG_HTTP` ganhou só a linha `WHEN` da rota `v2/atencao`. A `ZCL_AIG_RG_API` (a V1) não mudou.
- **O primeiro critério de "pede atenção" vale só para a porta** (P), porque só ela tem o efeito Alertar; as regras do log viram caso pelo Raio-X.
- **O tile entra pela `ZCL_AIG_FLP_GR2`**, uma cópia da `ZCL_AIG_FLP_V2` só com o Guardrails V2, porque a execução da `ZCL_AIG_FLP_V2` segue reservada no Speed Up (a intenção `int_eb55d458…`, sem reconciliação para a execução de classe). O que ela gravou foi conferido por leitura.
- **Testada fora do SAP antes do deploy:** `app/teste-local.html` abre o app com o UI5 do CDN e os dados de teste, sem ir ao SAP.

**O texto do catálogo (a D4, 26/11/2026):** o texto das 39 regras do [TEXTO_DAS_REGRAS.md](../../funcional/TEXTO_DAS_REGRAS.md) 1.0 mora na tabela nova [`ZAIG_RG_TXV2`](guardrails/zaig_rg_txv2.tabl.asddls) (título, "Por que existe" e "Como confere"), que só a V2 lê. A `ZAIG_REGRA`, que a V1 lê, não muda. No merge do fim, o texto escolhido vira o único.
- **Como entra:** a [`ZCL_AIG_RG_TXV2`](guardrails/zcl_aig_rg_txv2.clas.abap), gerada do .md, grava os 39; rodar de novo regrava os mesmos. A rota `v2/atencao` devolve o texto de cada regra, e a tela troca o título, o porquê e o "como" da V1 pelo da V2. O painel das regras do log abre com a linha fixa "Fonte: o registro de auditoria e a estatística do SAP, lidos de hora em hora".
- **A prova:**
  - os 39 relidos da `ZAIG_RG_TXV2` são iguais aos do .md;
  - a `ZAIG_REGRA` é igual ao [`zaig_regra.json`](../dados/regras/zaig_regra.json): 39 linhas, nenhuma diferença;
  - o A2 no texto: nenhum código no título nem no porquê, e nenhum porquê acima de 125 caracteres.
  
  A conferência do A2 na tela espera a sessão no launchpad.

## A IA & Agentes V2

Uma cópia do app V1 (`ZAIG_GUARDRAILS`), ajustada no que a aprovação manda. O "Conectar uma IA", a ficha, o acesso e a configuração continuam iguais.

| O que muda | Como | De onde vem |
|---|---|---|
| O título | "IA & Agentes", com a pergunta "O que existe e quem entra?". "Conectar uma IA" subiu para o cabeçalho | — |
| A frase | Uma linha só: as IAs ativas, quantas pedem você e os agentes parados | A rota `resumo` da V1 e o `v2/ias` |
| Os 4 números | IAs ativas, **Pedem você** (novo), Usuário de pessoa e Agentes do produto. Clicar põe as IAs daquele número no começo. Saíram "Chamadas em 7 dias" (é da Torre) e "Passaram de uma regra" | `GET v2/ias` → `ZCL_AIG_IA2` |
| O aviso do usuário compartilhado, uma vez | A faixa fica no topo da aba, com o botão **"Pedir os usuários técnicos"**: uma Pendência por IA com usuário de pessoa ou compartilhado. A pendência leva o dono (o dono da IA, quando ele é usuário SAP; senão, quem pediu), o prazo de 7 dias e o passo manual. A IA que já tem a pendência não ganha outra. O aviso saiu de dentro de cada cartão, e saiu a linha cinza "389 (+32…)" | `POST v2/pedir-usuarios` → `ZCL_AIG_IA2=>pedir_usuarios` → `ZCL_AIG_OBJETOS=>pend_criar` |
| O selo do cartão | Uma palavra: Caso aberto (vermelho só se crítico; senão laranja), Suspensa, Vencida, Barrada (azul), Ativa, Sem uso | `v2/ias` (o caso) e a rota `resumo` |
| Por onde entra | "Entra pela porta", "por fora" ou "pela porta e por fora" | `ZAIG_CHAMADA` e `ZAIG_FORA`, 7 dias |
| "Pode contra fez" | "Usou N de M ferramentas em 7 dias", com o `BulletMicroChart`, mais as tabelas diferentes lidas. A ferramenta usada que o acesso de hoje não libera aparece em laranja ("2 fora do acesso de hoje") | `ZAIG_PERMIS` (pode) e `ZAIG_CHAMADA` (fez) |
| O acesso no cartão | Saiu: o acesso inteiro mora no painel lateral | — |
| A ficha | Abre no **painel lateral** (`FlexibleColumnLayout`), com o botão de fechar. As ações suspender, reativar, editar e ajustar o acesso são as da V1 | A ficha da V1 |
| "Investigar" | Abre o Raio-X V2 | — |

**As escolhas técnicas (minhas):**
- **A V2 é cópia da V1, e não um app novo,** porque a V1 tem o assistente "Conectar uma IA", a ficha e a configuração, que a aprovação não muda. Reescrever arriscava perder funcionalidade.
- **A lógica nova mora na `ZCL_AIG_IA2`,** porque a `ZCL_AIG_GR_API` está reservada no Speed Up. O serviço `/sap/bc/zaig/guardrails` (`ZCL_AIG_GR_HTTP`) ganhou só as duas linhas `WHEN` das rotas `v2/*`.

**As lacunas do Speed Up nesta entrega:**
- **A execução de classe não tem reconciliação:** um HTTP 500 deixa a execução "partial", e a reserva segura a próxima rodada da mesma classe. A saída foi uma classe pequena e separada, a [`ZCL_AIG_FLP_CACHE`](zcl_aig_flp_cache.clas.abap), que só invalida o cache do launchpad.
- **O HTTP 500 da `ZCL_AIG_FLP_V2`** era um dump `DYNPRO_SEND_IN_BACKGROUND`: o `SUBMIT /UI5/APP_INDEX_CALCULATE` tenta abrir tela dentro da chamada do ADT. O catálogo e a página já tinham sido gravados antes do dump. O `SUBMIT` saiu da classe, porque o deploy do BSP já recalcula o índice UI5.
- **As reservas não eram do Speed Up que o Renato usa:** meus scripts falavam com o perfil antigo `SpeedUp-dev`, e o Speed Up do atalho é o perfil `SpeedUp`. Em 26/11, os scripts passaram para o perfil `SpeedUp`.

## O P6: o zero falso e o dia 1 (27/11/2026)

A ordem do produto ([aprovação 2.0, §9.4](../../funcional/APROVACAO_DAS_QUATRO_TELAS.md)) começa pelo P6. Nas quatro telas V2:

- **A rota principal caída** não vira zero nem "Normal": a tela troca o conteúdo por um `IllustratedMessage` "Não consegui ler…", com o que o SAP respondeu e o botão "Tentar de novo". A frase do topo diz que não leu. Na IA & Agentes, os números do cabeçalho somem junto.
- **A rota secundária caída** (as chamadas na Torre, o nível no Raio-X, o `v2/ias` na IA & Agentes, o `v2/atencao` no Guardrails) mostra uma faixa "Não consegui ler…" e o número dela vira "—", nunca 0. Na lista do Raio-X, quem não teve o nível lido aparece "Sem leitura", não "Normal". No Raio-X, o normal e o caminho que não vieram ganham a faixa no detalhe.
- **O dia 1** guia: na Torre e na IA & Agentes, "Conecte a primeira IA"; no Raio-X, "Ninguém para investigar", que leva às IAs; no Guardrails, "Ative o modelo Essencial", que ativa o modelo com confirmação.
- **Os ajustes do 9.1:** "Os dias" do Raio-X diz os 3 motivos que mais barraram, com a contagem, e o que pediu em até 4 categorias (a lista inteira fica na dica); o aviso da IA & Agentes perdeu "(as IAs de prova e o Investigador)"; o tipo de usuário da P02 virou três caixas de marcar (Sistema, Serviço, Diálogo); o efeito "Alertar" não fala mais de "risco no Painel"; e a confirmação do modelo diz quantas regras liga, sem a lista de códigos.

**A prova:** o Guardrails foi conferido no teste local (`guardrails/app/teste-local.html?modo=erro|parcial|vazio`), com os prints em [`docs/evidencias/2026-11-27-v2-p6/`](../../docs/evidencias/2026-11-27-v2-p6/). As quatro telas estão no S/4 (deploy com a releitura conferida). A conferência das outras três na tela espera o login no launchpad: os dois Chromes conectados estavam na tela de logon.

## O P1: a autorização própria (começo, 27/11/2026)

O desenho: o objeto `ZAIG_GOV` com o campo `ZAIG_ACAO`, de quatro valores (`VER` ver as telas e os números, `CASO` analisar e fechar caso, `PEND` criar e tratar pendência, `CONF` configurar regras, IAs e modelos), e três papéis modelo (quem olha: `VER`; quem investiga: `VER`, `CASO` e `PEND`; quem configura: `VER` e `CONF`). Enquanto o Renato não recebe o papel, a rota aceita o `ZAIG_GOV` **ou** o `S_ADMI_FCD` de hoje; depois, o `S_ADMI_FCD` sai. Nenhum papel é atribuído a ninguém sem o OK dele.

**O que já existe no S/4, na ordem S4HK914348** (criado pelo ADT, com TADIR no pacote `ZAIG`, ainda vazio e inativo): o objeto `ZAIG_GOV` (SUSO), o campo `ZAIG_ACAO` (AUTH), o domínio e o elemento de dados `ZAIG_ACAO`.

**Onde parou: as lacunas do Speed Up.**
- Gravar o domínio `ZAIG_ACAO` (`sap.abap.ddic.domain.write`): a primeira chamada levou o SAP a responder 400 ("erro na deserialização em ST SBD_DOMAIN"), com os valores fixos num formato que o Speed Up não documenta, e deixou a intenção `int_f513cd19…` parcial. A capacidade não tem reconciliação, e a reserva bloqueia toda nova gravação no domínio.
- O Speed Up cria o objeto e o campo de autorização (SUSO e AUTH), mas não grava o conteúdo deles (os campos do objeto, a classe e o elemento de dados do campo): o ADT guarda isso como formulário em `/sap/bc/adt/aps/iam/…`, e não há capacidade para gravar esse formulário.
- A classe de objeto (`SUSC`) não é criável pelo ADT.
- Não há capacidade para criar papel (PFCG); o Speed Up só lê papel e muda o catálogo dele.

O caminho que sobrava era a SU21, a SE11 e a PFCG no SAP GUI.

**Feito pelo SAP GUI (27/11/2026, com o OK do Renato).** O passo a passo e a prova de cada passo estão em [MANUAL_AUTORIZACAO_FAIXA_LAUNCHPAD_TECNICO.md](../../docs/MANUAL_AUTORIZACAO_FAIXA_LAUNCHPAD_TECNICO.md).

| O quê | Onde | A prova |
|---|---|---|
| O domínio e o elemento de dados `ZAIG_ACAO` (VER, CASO, PEND, CONF) | SE11, S4HK914349 | DD07L com os 4 valores; os dois ativos. A operação `int_f513cd19…` já estava conciliada. |
| A classe de objeto `ZAIG`; o `ZAIG_GOV` com o campo `ZAIG_ACAO`; o campo ligado ao elemento de dados | SU21, S4HK914349 | TOBC ZAIG; TOBJ ZAIG_GOV com OCLSS ZAIG e FIEL1 ZAIG_ACAO; AUTHX com ROLLNAME ZAIG_ACAO |
| Os papéis `ZAIG_GOV_OLHA` (VER), `ZAIG_GOV_INVESTIGA` (VER, CASO, PEND) e `ZAIG_GOV_CONFIGURA` (VER, CONF), com o catálogo e o espaço `ZAIG_GOVERNANCA`, **sem usuário** | PFCG; ordem de customizing nova S4HK914379 (tarefa S4HK914380) | AGR_1251, AGR_1016 (T-SH383171/2/3), AGR_BUFFI; AGR_USERS vazia para os três |
| As rotas: `ZCL_AIG_GOV=>pode( )`, com o ZAIG_GOV primeiro e o S_ADMI_FCD de antes como transição (AUDA para CONF, AUDD para o resto); ver pede VER, mudar pede CONF, investigar pede CASO | ADT, S4HK914348 | as 8 classes ativas e iguais ao repositório |
| A faixa do cliente Z* para `ZAIG_FUNCAO-FUNCAO_ID` e `ZAIG_CATEG-CATEGORIA_ID` | SM30 TRESC, que leva ao RDDKOR54; S4HK914349 | TRESC e E071K com as duas reservas |

**A `ZCL_AIG_TESTE_AUTORIZ` tem 9 testes:**
- Os 6 de antes passam, e isso prova a transição: quem tem o S_ADMI_FCD de hoje segue vendo e mudando como antes.
- Os 3 do ZAIG_GOV (OLHA vê e não muda, INVESTIGA decide caso, CONFIGURA muda) ficam "ignorados por pré-requisito". O duble de autorização do ABAP Unit só restringe o que o usuário que roda já tem, e o RXTIEZZI ainda não tem o ZAIG_GOV. Eles passam quando ele receber um dos papéis novos ou quando o SAP_ALL for gerado de novo, e as duas coisas são decisão do Renato.

**O que falta:**
- **O espaço, a página e o catálogo numa ordem, pelos apps standard.** Os apps são o "Manage Launchpad Spaces / Pages" e o FLP Designer. Hoje nenhum dos três está em ordem, e o app pede o login do Renato no launchpad. Daqui em diante, tile, página e espaço mudam só por esses apps, e as classes de console ZCL_AIG_FLP_* deixam de rodar.
- **Atribuir os papéis às pessoas** e, depois, tirar o S_ADMI_FCD da ZCL_AIG_GOV: decisão do Renato.
- **A PEND nas ações de pendência do RAP** (ZBP_AIG_PEND): a próxima volta.

## O item 3: a conta no banco e num lugar só (P3, P4 e a gravidade; 27/11/2026)

- **A gravidade do caso** sai da pior janela de 24 h corridas dos achados do caso, a mesma do gatilho (`CALC_PIOR_JANELA` na `ZCL_AIG_OBJETOS`, [MATRIZ 1.4](../../funcional/MATRIZ_FEITO_E_RADAR.md)). O acumulado fica no caso só como informação, na frase "N pontos na pior janela de 24 horas; M desde dd/mm". A `ZCL_AIG_GRAV_PROVA` prova 2 de 2 com dados fabricados (15 e 3 com 30 h entre eles dão 15; 18 e 12 com 15 h entre eles dão 30) e lê os 3 casos abertos sem gravar: PROVA-DENTRO 18 MÉDIA, PROVA-CURIOSA 102 CRÍTICA e PROVA-FORA-SIST 30 CRÍTICA. Nenhum muda.
- **A camada CDS** (pasta [`cds/`](cds/)), com o período em parâmetro em toda view de movimento:
  - `ZI_AIG_V2_KPI_DIA` e `ZI_AIG_V2_KPI_HORA` somam a `ZAIG_KPI_DIA` por dia (ou por hora), tipo e IA, sem o motivo;
  - `ZI_AIG_V2_CASO_ABERTO` é o lugar único de "casos abertos" (estado N ou A). A Torre, a IA & Agentes e o Raio-X contam dela.
- **A Torre** lê da `ZCL_AIG_TORRE2`, pelas rotas `v2/kpi` e `v2/casos` do `/sap/bc/zaig/monitor`. Antes, pedia até 200 mil linhas de KPI e 5.000 casos e somava no navegador. A lista de tabelas sensíveis saiu do JavaScript: o dado mais sensível barrado vem do banco, pela categoria que a porta grava na chamada e pela `ZAIG_CATEG` (hoje, "dado de RH", da PROVA-CURIOSA). A rota de chamadas linha a linha não é mais chamada.
- **A IA & Agentes** (`ZCL_AIG_IA2`) soma as chamadas de 7 dias por IA no banco e traz só as ferramentas e as tabelas distintas. As chamadas e as barradas batem, IA por IA, com a contagem SQL direta.
- **O Guardrails** (`ZCL_AIG_RG2`) lê as referências de caso só do período e conta a série no banco, com as IAs distintas por dia na P02. O resultado antes e depois é igual: 39 regras, 0 diferenças.
- **O Raio-X** (`ZCL_AIG_RX2`): o "normal dela" usa a janela do gatilho de uso anormal (`ZCL_AIG_INV_ANOMALIA=>C_DIAS_BASE`, a constante nova; o gatilho continua igual) e conta no banco; o nível vem da view de casos abertos. A saída antes e depois é idêntica.
- **Falta:** a Torre na tela, que espera o login no launchpad.

## O item 4: o ciclo fecha na tela (P8, 27/11/2026)

- **As classificações do caso no Raio-X:** além de "É esperado" e "Virar pendência", há o botão "Outra classificação", com "Falso positivo" (F), "Já foi tratado" (T) e "Escalar" (S). Todas pela mesma ação `fechar` do Caso (RAP), com o motivo obrigatório. No motor, o S é "escalado", não "suspensão": a tela segue o motor.
- **A evidência a validar:** a evidência nasce quando a pendência fecha, por isso ela entra no "Pedem você" da Torre ("Evidência para validar…"). O painel lateral mostra o que ela guarda e quem coletou, com "Validar" e "Reprovar", pelas ações da Evidência no RAP. O motor recusa quem coletou, e a validação é uma linha nova.
- **As pendências e as evidências vêm do servidor** (`ZCL_AIG_TORRE2=>PEDEM`, rota `v2/pedem` do `/sap/bc/zaig/monitor`). A Torre não pede mais `Pendencia?$top=5000`.
- **"Pedir os usuários técnicos" pelo objeto de negócio:** a Pendência ganhou a ação estática `pedirUsuario` (com o parâmetro `ZA_AIG_TEXTO`, a IA) e a criação interna. A ação devolve a pendência aberta que já existe e trava a IA (`ENQUEUE_E_TABLE`) até o fim da LUW. A `ZCL_AIG_IA2` chama a ação por EML, e o título, o dono e o passo saem de `ZCL_AIG_IA2=>PEDIDO`. **O bug que duplicava:** a origem era `USUARIO_TECNICO`, mas o campo tem 1 letra e gravava só o "U", então a conferência "já tem a pendência" nunca batia. Agora a origem é "U".
- **A prova** (`ZCL_AIG_PEDIR_PROVA`, `evi_181c1bec…`): o 1º pedido criou 7 pendências e o 2º criou 0 (7 já tinham); nenhuma IA ficou com mais de uma aberta. As 7 pendências ficam abertas, porque são o pedido de verdade.
- **Falta:** a conferência na tela (o login no launchpad), o A5 da Validação, e o OPA dos casos novos (item 8).

## O item 5: o laboratório fora do código (P7, 27/11/2026)

A busca por `RXTIEZZI`, `Renato`, `laboratório`, `CLAUDE-CODE-TESTE` e `PROVA-` no código e no i18n das quatro telas V2 e nas classes V2 achou quatro pontos. Os quatro saíram:
- o i18n da IA & Agentes dizia "Quem faz: o Renato" e agora diz "Quem faz: quem administra o SAP (quem tem acesso à configuração)", com a chave renomeada para `agentesQuemFazChave`, em pt e en;
- a simulação da IA & Agentes começava pela IA fixa `CLAUDE-CODE-TESTE` e agora começa pela primeira IA da lista;
- o motivo "sem licença" do Raio-X dizia "falha do laboratório" e agora diz "falha da instalação";
- a execução de console da `ZCL_AIG_RX2` usava `PROVA-CURIOSA` e `RXTIEZZI` fixos e agora usa a IA do maior caso aberto e quem roda a classe.

Ficam de fora, por serem de teste, e não do produto: as classes de prova (`ZCL_AIG_*_PROVA`), os testes OPA e o teste local. Os nomes de IA e de usuário que aparecem na tela vêm dos dados do sistema (o cadastro das IAs), e não do código.

## O item 6: a instalação por transporte e a configuração na request (P2) — o desenho, para conferir antes de mexer no S/4 (27/11/2026)

O ponto de partida é o [§9.5 da aprovação](../../funcional/APROVACAO_DAS_QUATRO_TELAS.md). O que o S/4 da RIEVO tem hoje, lido pelo Speed Up:
- **As 60 tabelas `ZAIG*`** estão quase todas com a classe de entrega **A** (dado de aplicação), também as de fábrica e as de configuração. Só a `ZAIG_AG_CAD` está em C, e a `ZAIG_MON_ATIV` em L.
- **O mandante 250** está na SCC4 como de teste (T), com mudança **sem gravação automática**.

### 1. As três camadas, tabela por tabela, e a classe de entrega de cada uma

| Camada | Classe de entrega | As tabelas | Como viaja |
|---|---|---|---|
| De fábrica | **S** (o produto entrega e o cliente não muda; as linhas viajam como `R3TR TABU` na request de workbench da instalação) | `ZAIG_REGRA`, o texto das regras (ver o item 3), `ZAIG_RG_PAR` (a definição do parâmetro: título, tipo, recomendado e ajuda), `ZAIG_RG_MODELO`, `ZAIG_MODELO_RG`, `ZAIG_RG_DEPARA`, `ZAIG_FUNCAO`, `ZAIG_FERRAM`, `ZAIG_CATEG`, `ZAIG_CAT_CRIT` (o padrão), `ZAIG_CONTROLE`, `ZAIG_CTRL_NORMA`, `ZAIG_CTRL_REGRA`, `ZAIG_RISCOS`, `ZAIG_RISCO_CTRL` | Na request de workbench do produto |
| Configuração do cliente | **C** | `ZAIG_RG_EST` (ligada, efeito e o valor dos parâmetros), `ZAIG_RG_EMP` (a regra da empresa), `ZAIG_RG_NBLOQ`, `ZAIG_CAT_EXC`, `ZAIG_PERFIL`, `ZAIG_PERMIS`, `ZAIG_PERF_FUN`, `ZAIG_CONFIG`, `ZAIG_RX_CFG` | Na request de customizing que a tela grava (o item 2) |
| Dado do sistema | **A** (fica como está) | as IAs (`ZAIG_AGENTE`, `ZAIG_AG_CAD`, `ZAIG_AG_CHAVE`), as exceções (`ZAIG_RG_EXC`, `ZAIG_RX_EXC`), o registro e o que sai dele (`ZAIG_CHAMADA`, `ZAIG_CH_*`, `ZAIG_FORA`, `ZAIG_KPI_DIA`, `ZAIG_MON_ATIV`, `ZAIG_RG_RISCO`, `ZAIG_RG_BLOQ`, `ZAIG_RG_LOG`, `ZAIG_RX_ACHADO`, `ZAIG_RX_ACESSO`, `ZAIG_RX_AVISO`, `ZAIG_RX_PERFIL`, `ZAIG_CAT_CACHE`), os objetos (`ZAIG_CASO*`, `ZAIG_PEND`, `ZAIG_EVID`), o Investigador e os agentes (`ZAIG_INV_*`, `ZAIG_AG_EXEC`, `ZAIG_AG_FILA`, `ZAIG_AG_PASSO`, `ZAIG_AG_RELAT`), os rascunhos do RAP (`*_D`) e a `ZAIG_LICENCA` | Não viaja |

**As três divergências do §9.5, para você decidir:**
- **A `ZAIG_RG_PAR` é de fábrica, não de configuração.** Ela guarda a definição do parâmetro; o valor que o cliente escolhe mora na `ZAIG_RG_EST`, no campo `PARAMETROS`.
- **A `ZAIG_AG_CAD` fica como dado do sistema, como você escreveu, mas hoje está em C.** Ela passa para A. O "ligado" de cada agente do produto é de cada ambiente.
- **O §9.5 não cita várias tabelas:** a `ZAIG_RG_BLOQ`, a `ZAIG_RG_RISCO`, a `ZAIG_RG_LOG`, as `ZAIG_RX_ACESSO`, `_AVISO` e `_PERFIL`, a `ZAIG_MON_ATIV`, a `ZAIG_CAT_CACHE` e os `*_D`. Todas são dado do sistema.

**A mudança de classe é de dicionário:** a anotação `@AbapCatalog.deliveryClass` no fonte da tabela, pela request de workbench. Ela não mexe nas linhas.

### 2. A tela grava a configuração na request, conforme a SCC4

**Um lugar só no back end:** a classe nova `ZCL_AIG_CUST`, que toda rota que grava tabela de configuração chama antes de gravar.
- **`MODO( )`** lê a SCC4 do mandante (`T000-CCCORACTIV`) e devolve `REQUEST` (gravação automática), `LIVRE` (sem gravação) ou `FECHADO` (mudança não permitida).
- **`REQUESTS( )`** lista as requests de customizing (tipo W) do usuário que ainda estão abertas: a request ou uma tarefa dele (`E070`/`E07T`).
- **`NOVA( descrição )`** cria a request de customizing com a tarefa do usuário (`TR_INSERT_REQUEST_WITH_TASKS`, sem diálogo).
- **`REGISTRAR( request, tabela, chaves )`** põe as chaves das linhas na request (`TR_APPEND_TO_COMM_OBJS_KEYS`, `R3TR TABU` com a `E071K`), sem diálogo e antes do `COMMIT`. Assim, a linha e a chave dela entram juntas ou nenhuma entra.

**As rotas.** Nos serviços do Guardrails, da IA & Agentes e do Raio-X, as rotas que gravam configuração passam a aceitar o parâmetro `request`, e cada serviço ganha `GET v2/cust` (o modo e as requests do usuário) e `POST v2/cust/nova`.

**Os três modos:**
- **`REQUEST`** sem o parâmetro `request`: a rota recusa e pede a request.
- **`LIVRE`:** grava direto e devolve o aviso "Gravado só neste sistema, sem request".
- **`FECHADO`:** a rota recusa com a frase "Este sistema não aceita mudança de configuração. Ajuste no DEV e suba por request." A tela deixa só de leitura os campos de configuração.

**A tela:** o diálogo da request é igual nas três telas que gravam configuração. Ele propõe "criar uma request nova", com a descrição sugerida, por exemplo "AI Governance: P02 em Barrar", ou "incluir numa existente", com a lista das requests do usuário. Só grava depois da escolha. Os casos, as pendências, as evidências e as exceções continuam sem request.

**A escolha técnica: a API de CTS clássica, e não a Business Configuration do RAP.** O 2023 on-premise tem a Business Configuration, mas ela pede que a manutenção seja um objeto RAP com tela Fiori elements, e as quatro telas V2 são freestyle e gravam pelos serviços HTTP da V1. A API clássica é a mesma que a SM30 usa. Ela serve às três telas sem reescrever a gravação, e a prova que o §9.5 pede (a E071K) é direta.

### 3. O texto das regras como conteúdo de fábrica com idioma

A `ZAIG_RG_TXV2` não tem idioma, e pôr o idioma como chave numa tabela que já tem linhas pede conversão.

**A proposta:**
- uma tabela de texto nova, a `ZAIG_REGRA_T`, com a chave `regra_id` + `langu`, a classe S e a ligação de texto com a `ZAIG_REGRA`;
- as 39 linhas em português migram para ela com o idioma P;
- a V2 passa a ler no `sy-langu`, com o português como reserva;
- o inglês entra no item 7 (P5);
- a `ZAIG_RG_TXV2` fica até o merge, sem uso.

### 4. A instalação sem classe à mão

| O que hoje roda à mão | O caminho standard |
|---|---|
| O catálogo, o tile, o atalho, a página e a seção (`ZCL_AIG_FLP_V2`, `ZCL_AIG_FLP_GR2`, que gravam nas `/UI2/*`) | O conteúdo do launchpad pelas transações standard e cross-client: o catálogo e o atalho na `/UI2/FLPD_CONF` ou na `/UI2/FLPCM_CONF`, e o space e a página na `/UI2/FLP_CONF_SPACE` e na `/UI2/FLP_CONF_PAGE`. Tudo na request de workbench. O papel modelo da PFCG leva o catálogo e o space |
| Os jobs (`ZAIG_KPI_HORA`, `ZAIG_KPI_DIA`, `ZAIG_RX_COLETA`, `ZAIG_AG_MOTOR`, `ZAIG_INV_ANOMALIA`, a retenção) agendados pela classe de cada um | O repositório de jobs técnicos (a `SJOBREPO`, objeto `JOBD` na request): o sistema agenda os jobs sozinho depois da importação |
| O conteúdo de fábrica gravado por classe de instalação (`ZCL_AIG_RG_TXV2` e as `*_INSTALAR`) | As linhas na request de workbench (`R3TR TABU`), com a classe S |

### 5. O que depende do Renato (e não começa sem ele)

- **A prova do modo `REQUEST`:** o mandante 250 está sem gravação automática. Para provar o diálogo e a E071K, ou se muda a SCC4 do 250 para gravação automática (um parâmetro de sistema, que pede o OK dele), ou se prova num outro mandante com gravação. O modo `LIVRE` se prova no 250 como ele está.
- **O launchpad pelas transações standard:** o Speed Up não cria catálogo, space nem página (a SU-WI-319 está no board). O caminho é o SAP GUI ou essa capacidade.
- **A transposição para outro mandante ou sistema** (o aceite "a request transportada leva a mudança" e "a instalação limpa sobe"): pede um mandante ou sistema de destino e a liberação da request (`sap.abap.transport.release`).

### 6. A ordem proposta, depois da sua conferência

1. A `ZCL_AIG_CUST` e o modo `LIVRE` no Guardrails, provado no 250. Os outros modos ficam no código, com o teste da classe.
2. O diálogo da request nas três telas.
3. A classe de entrega das tabelas, conforme a tabela do item 1.
4. A `ZAIG_REGRA_T`, com o idioma.
5. Os jobs na `SJOBREPO`.
6. O launchpad standard e a prova com transporte, quando os itens do bloco 5 tiverem dono.

### O que foi feito no item 6 (27/11/2026, aprovação 2.8)

- **(a) A `ZCL_AIG_CUST`** está no S/4 e é o lugar único da regra da SCC4.
  - O modo vem da `T000-CCCORACTIV`.
  - O estado traz o modo, a frase, o "pode criar" pela `S_TRANSPRT` (sem a autorização: "Você não pode criar request: peça ao Basis.") e as requests W abertas em que o usuário tem tarefa.
  - A request nova sai pela `TR_INSERT_REQUEST_WITH_TASKS`, e a conferência e o registro pela `TR_APPEND_TO_COMM_OBJS_KEYS`, com a E071K e chave genérica.
  - Os serviços `/regras` e `/guardrails` chamam o `ANTES` e o `DEPOIS`, só quando chega o cabeçalho `x-aig-v2`; a V1 segue igual.
- **A correção da 2.8, a chave antes da gravação:** no modo REQUEST, o `ANTES` confere a request, registra a chave da linha e faz o `COMMIT` disso. Só então a API V1 grava (e faz o `COMMIT` dela). Se a gravação falhar, a request fica com uma chave sem mudança, o que não faz mal; a mudança sem a chave nunca acontece.
- **(b) O diálogo "Em qual request?"** está no Guardrails e na IA & Agentes (o Raio-X V2 não grava configuração).
  - No FECHADO, a faixa aparece com a frase, e a configuração fica só de leitura.
  - **Provas:** o LIVRE, nos dois serviços de verdade, no 250 (`ZCL_AIG_CUST_PROVA`; a última rodada, depois da correção, é a `evi_10270588…`); o REQUEST e o FECHADO, no teste local (`guardrails/app/teste-local.html?cust=REQUEST|FECHADO`). Os prints estão em `docs/evidencias/2026-11-27-v2-p2/`.
- **O "ativo" do modelo saiu da tabela de fábrica.**
  - Ele mora na `ZAIG_MODELO_EST` (classe C, nova): chave `modelo_id`, mais `ativo`, `ativado_por` e `ativado_em`.
  - A `ZCL_AIG_RG_API` lê e grava ali, e a `ZAIG_RG_MODELO` não é mais gravada. A `ZCL_AIG_RG2` também lê ali.
  - A `ZCL_AIG_MODELO_MIGRAR` copiou o estado de hoje: os 4 modelos, com o Essencial ativo.
  - Na request vão a linha do modelo e as linhas da `ZAIG_RG_EST` das regras daquele modelo, que ele liga ou desliga, e não a tabela inteira.
  - **Os testes:** a `ZCL_AIG_TESTE_RG_API` deu 20 de 20 (`evi_1427340e…`). A `ZCL_AIG_TESTE_DEFEITOS` continua com os 6 defeitos conhecidos de 25/11 em vermelho, como nasceu (inclusive o d03: o modelo não liga a regra que não tem linha de estado).
  - **Cuidado na RG_API:** o repositório tem um trabalho de outra frente que o S/4 não tem (o commit `74122c4c`, as regras por código, que pede uma `ZCL_AIG_REGRAS` que não existe no S/4). As mudanças do modelo subiram por cima da versão ativa do S/4, sem esse trabalho.
- **(c) A classe de entrega:** as 25 tabelas estão como no desenho (S, E, C e L). Cinco delas estavam travadas em ordens abertas do próprio produto e foram gravadas nessas ordens: `ZAIG_FERRAM`, `ZAIG_PERFIL`, `ZAIG_PERMIS` e `ZAIG_CONFIG` na S4HK914283; `ZAIG_RX_CFG` na S4HK914263. A faixa de chave do cliente das três tabelas mistas (E), na TRESC, ainda falta.
- **(d) A `ZAIG_REGRA_T`** foi criada no S/4, mas está vazia e inativa.
  - A primeira gravação do fonte (com a chave estrangeira de texto) deu 400 no SAP, e o Speed Up deixou a operação `int_9b6eea0a…` parcial.
  - O `sap.abap.object.write` não tem reconciliação, então a tabela fica bloqueada. Não foi contornada: é a lacuna SU-WI-360 (#693).
- **(e) Os jobs na SJOBREPO:** o Speed Up não cria a definição de job (o tipo `JOBD`). É a lacuna SU-WI-361 (#694).

## O item de intuição (27/11/2026, a régua de [INTUICAO_E_PRODUTO_DOS_APPS.md](../../funcional/INTUICAO_E_PRODUTO_DOS_APPS.md) 2.0, §3)

- **I1, as frases que explicam viraram ajuda sob demanda** (o ícone ao lado do título, com o texto na dica):
  - no Raio-X: "IAs e pessoas com atividade…", "Quem, por meio de qual IA…" e o "Por que importa" de cada cartão; a frase do gatilho foi para o detalhe técnico;
  - na IA & Agentes: "No log, não dá para separar…";
  - no Guardrails: "Um modelo liga…" e o texto longo de cada modelo.
- **I4, uma ação principal por tela:**
  - no Raio-X, "Decidir o caso" no topo, com as 5 classificações (os botões saíram dos cartões); o "Atualizar" deixa de ser azul cheio quando há caso;
  - na IA & Agentes, só "Conectar uma IA" fica em azul cheio ("Pedir os usuários técnicos" e "Investigar" ficam normais);
  - no Guardrails, só "Criar uma regra" (o "Ativar" dos modelos fica normal).
- **I5, uma escala de cor:**
  - o "Médio" do Raio-X deixa de ser laranja; o laranja fica para o alto e o crítico, que são atenção;
  - o selo do tipo da IA ("IA de prova") fica neutro;
  - o aviso do usuário da IA & Agentes deixa de ser faixa: a tela fica com no máximo duas faixas;
  - o filete laranja da Torre ganhou a palavra "atenção".
- **I6:** na IA & Agentes, "Pedem você" e "Usuário de pessoa" dizem "de N ativas".
- **I9:** o Guardrails mostra "lido às HH:MM" no título.
- **O I2 (o vocabulário) não mudou:** ele espera a decisão do Renato.

### A RG_API igual no S/4 e no repositório, e o d03 (27/11/2026)

- **A correção do que eu tinha afirmado:** a `ZCL_AIG_REGRAS` existe no S/4. A primeira ativação falhou por outra coisa: a linha 619 do commit `74122c4c` (o motor por classe, A014) usava `VALUE #( zcl_aig_regras=>descrever( )[ … ]-titulo OPTIONAL )`, e o compilador recusa a expressão de tabela direto no retorno do método ("The type TITULO is not a structure"). Por isso a RG_API do A014 nunca tinha ativado no S/4, e a subida das mudanças do modelo não tirou nada que estivesse ativo.
- **Agora:** com o resultado do método numa tabela local, a RG_API do repositório ativou. O S/4 e o repositório têm o mesmo fonte (67.516 caracteres). A `ZCL_AIG_TESTE_RG_API` passou a contar também as regras do cliente por código e deu 20 de 20 (`evi_b02a64ca…`). O atacante no modo DIA (`ZCL_AIG_ATQ_DIA`) deu 24 de 24 (`evi_26ab4981…`).
- **O d03 (o dia 1 do cliente):** ativar um modelo agora liga também a regra que ainda não tem linha de estado. A leitura do estado não limpava a variável, e a regra sem linha herdava o "ligada" da anterior. A linha nasce pelo `gravar_estado`, e a chave dela vai na request com as regras do modelo. Na `ZCL_AIG_TESTE_DEFEITOS`, o d03 ficou verde (`evi_e7d58b51…`); os outros 5 defeitos seguem abertos.
- **A TRESC das 3 tabelas E não foi feita.** O motivo está no item seguinte da conversa com a Validação: hoje não há faixa de chave do cliente para reservar.

### As tabelas mistas e a faixa do cliente (27/11/2026, aprovação 2.9)

- **A função do cliente nasce com Z** (Z01, Z02…; era F01), na `ZCL_AIG_RG_API`. A categoria do cliente segue a mesma regra, mas hoje nenhuma tela cria categoria. Não havia linha de cliente para migrar: as 13 funções e as 10 categorias são de fábrica.
- **Os critérios do cliente têm tabela própria:** a `ZAIG_CAT_CRIT_C` (classe C, com a mesma chave). A `ZAIG_CAT_CRIT` voltou a ser só de fábrica, em S. A `ZCL_AIG_CATEGORIA=>CRITERIOS` junta as duas, e a do cliente ganha na mesma chave. Os 64 critérios de hoje são de fábrica. Os testes que isolam a `ZAIG_CAT_CRIT` isolam também a nova; ficaram de fora o include de testes da `ZCL_AIG_PORTA` e a `ZCL_AIG_TESTE_REGRAS_L`, que no S/4 diferem do repositório e não foram tocados.
- **Os testes:** categoria 12/12, com o `T12_CLIENTE_GANHA_FABRICA` novo (`evi_48194beb…`); RG_API 20/20; GR_API 12/12; INVEST 14/14; PORTA 29/29. A DEFEITOS segue com os 5 defeitos abertos.
- **Falta:** a entrada da TRESC (FUNCAO_ID e CATEGORIA_ID = `Z*`), que vai junto com o SAP GUI, por decisão do Renato.

## O item 8: os testes (P9, 27/11/2026; vem antes do i18n, por decisão da Validação)

- **A `ZCL_AIG_TESTE_TORRE2`:** 4 de 4 no S/4 (`evi_ba77807b…`). Usa o ambiente de teste de CDS nas três views. Cobre o vazio, a soma por dia (duas horas e dois motivos viram uma linha, e o dia fora do período não entra), a soma por hora e os casos abertos (o fechado fica fora).
- **A `ZCL_AIG_TESTE_V2`:** 13 testes, só no repositório. Cobre RG2 (o vazio, a exceção vencida, o alerta sem caso, a P02 por IAs e o modelo com regra desligada), IA2 (o vazio e a conta com caso), RX2 (o nível vazio, o nível pelo caso e o normal sem histórico), CUST (o modo pela SCC4 e a conferência da request) e a pior janela.
  - **Ela não está no S/4:** a primeira gravação deu 400 ("comentários desconhecidos que não podem ser arquivados", por causa do acento no comentário de cabeçalho), e o Speed Up deixou a operação `int_eb4b4b0d…` parcial. A classe fica bloqueada (a lacuna SU-WI-360). O fonte já está corrigido, sem acento nos comentários, e sobe quando o Renato liberar a operação no Speed Up.
  - **A regra (desde 27/11/2026):** nada de acento nem caractere especial em comentário de cabeçalho de classe ABAP (as linhas `*` e `"!` fora dos métodos). O SAP recusa a gravação com 400, e o Speed Up deixa o objeto reservado sem conciliação.
- **O OPA das quatro telas:** 21 testes e 71 asserções, todos verdes no navegador (UI5 1.120.30, a fonte sem o preload). Cada jornada escolhe o caso ao iniciar (`iStartTheApp("vazio" | "erro" | "parcial")`). O `Dados.js` de cada app troca os métodos de dados do controller pelas fixtures de `test/opa/dados/`. A `pages/Estados.js` confere três coisas: a ilustração com o título e o botão, o conteúdo escondido, e o "—" com "Não consegui ler…" quando a rota secundária cai.

  | App | Jornadas | Resultado |
  |---|---|---|
  | Raio-X | principal, vazio, erro, `v2/nivel` caída ("Sem leitura") | 6 de 6 |
  | IA & Agentes | principal, vazio, erro, `v2/ias` caída ("Pedem você" = "—") | 6 de 6 |
  | Torre | principal, vazio, erro (`v2/kpi` caída); não tem rota secundária, as quatro leituras vão num só `Promise.all` | 4 de 4 |
  | Guardrails | principal, vazio, erro (`catalogo` caída), `v2/atencao` caída | 5 de 5 |

  O teste velho da IA & Agentes esperava a ficha no `NavContainer`. A tela já abre a ficha na segunda coluna do FCL, e o teste passou a conferir o FCL.
- **A conferência S/4 contra o repositório, em todas as classes (27/11/2026):** 180 de 187 estavam iguais. Das 7 diferentes, o repositório era o mais novo em 6, e 5 delas subiram e foram ativadas:
  - `ZCL_AIG_PORTA`: o comentário P07/P12;
  - `ZCL_AIG_UI5_INDICE`: os sete apps;
  - `ZCL_AIG_INV_TEMA`: o rótulo do catálogo único;
  - `ZCL_AIG_BADI_INSTALAR`: a C01 de pedido no fim de semana e a C99;
  - `ZCL_AIG_RX_MOTOR`: só a formatação.

  A comparação de novo deu IGUAL nas cinco. Ficam duas presas no Speed Up:
  - `ZCL_AIG_FERRAMENTAS` (a S_DEVELOP por objeto na busca, o item 4 da auditoria v2): a gravação na S4HK914348 deu 409 (o método DESCREVER_TABELA está na S4HK914283), e a operação `int_6cbefd08…` ficou parcial. O Speed Up não concilia `object.write`, e a classe sobe quando o Renato liberar a operação.
  - `ZCL_AIG_TESTE_V2`, pelo motivo de cima.

## O item 7: o i18n, em português e inglês (27/11/2026; vem depois do item 8, por decisão da Validação)

**A medida:** os textos fixos nas quatro telas somam cerca de 1.100 nos controllers e 100 nas views.

| Tela | Textos no controller | Textos na view |
|---|---|---|
| Torre | 181 | 32 |
| Raio-X | 329 | 16 |
| IA & Agentes | 381 | 23 |
| Guardrails | 177 | 30 |

Fora isso, os textos que o ABAP monta (motivo, detalhe, mensagem de erro e de 403) também precisam de idioma.

**A regra:**
- **Onde o texto mora.** Todo texto que a pessoa lê na tela sai do `i18n/i18n.properties` do app. O português fica no arquivo padrão e no `i18n_pt`, e o inglês no `i18n_en`. Nada de texto fixo na view nem no controller.
- **Como o controller lê.** Um ajudante `_t(chave, [args])` lê o resource bundle do modelo `i18n`. Texto com número usa `{0}`, `{1}`, e o plural tem duas chaves (`...Um` e `...Muitos`). Data e número saem com o `sap/ui/core/format` no idioma da sessão, nunca montados à mão.
- **O nome da chave.** Ele diz onde e o quê: `torreKpiChamadas`, `rxCasoDecidir`, `iasAvisoUsuario`, `grModeloAjuda`. Uma chave nunca é reaproveitada para outro sentido.
- **O idioma.** Vem do launchpad (o idioma do usuário) ou do `sap-language` da URL. Os termos técnicos de SAP e os códigos (S_ADMI_FCD, P07, ZAIG_GOV) não se traduzem.
- **O texto que vem do ABAP não se traduz no app.** O app mostra o que vem. O ABAP passa a responder no `sy-langu`, pela classe de mensagens `ZAIG_V2` e pelos textos da DD02T/DD07T.
- **A prova:**
  - o OPA das quatro telas segue verde em português;
  - cada tela abre em inglês (`sap-language=EN`) sem nenhum texto em português que venha do app;
  - o `i18n_en` tem as mesmas chaves do `i18n` padrão (o teste `test/i18nChaves.js` de cada app compara as chaves).
- **A PEND entra na mesma volta.** As ações da pendência no RAP (`ZBP_AIG_PEND`: iniciar, corrigir, fechar, pedir usuário) passam a pedir `ZAIG_GOV` PEND pela `ZCL_AIG_GOV`, com o S_ADMI_FCD AUDA de transição. A mensagem de recusa também vai para a `ZAIG_V2`.

**O ABAP, feito (27/11/2026).** A escolha técnica foi a `ZCL_AIG_TXT`, e não a classe de mensagens:
- **Por quê.** A T100 pede a tradução pela SE63, mensagem a mensagem, e o Speed Up grava a MSAG só na língua mestre. Na ZCL_AIG_TXT, cada frase tem id, pt e en, sai pelo `sy-langu` (E = inglês) e recebe os valores nos marcadores &1 a &4. Uma terceira língua é uma coluna a mais.
- **O que passou por ela:**
  - as 48 frases de resposta da ZCL_AIG_OBJETOS (caso, pendência, evidência, saúde do controle, prazo), da RG2, da IA2 e da CUST;
  - o 403 da ZCL_AIG_GOV e das rotas.
- **O português ficou idêntico ao de antes,** e por isso a V1 e os testes que conferem o texto não mudam.
- **O dado gravado fica no idioma em que nasceu,** como todo dado: o motivo do caso, o conteúdo da evidência, o título da retenção e o pedido de usuário técnico.
- **A prova:** `ZCL_AIG_TESTE_TXT` 4/4 (toda frase com pt e en, os mesmos marcadores nas duas, o inglês com E). Seguem verdes a `ZCL_AIG_OBJETOS_TESTE` 13/13, a `ZCL_AIG_TESTE_TORRE2` 4/4 e a `ZCL_AIG_TESTE_RG_API` 20/20.
- **A PEND:** feita (commit 2d6a45da). As ações da pendência pedem ZAIG_GOV PEND, com o AUDA de transição (PEND e CONF caem no AUDA, que era a regra delas).

**As quatro telas, feitas (27/11/2026).** O app não deixou abrir uma sessão por tela, porque o pedido veio da Validação. Por isso foram quatro subagentes em paralelo, cada um só na sua pasta.

| Tela | Chaves no i18n (pt = en) | OPA em pt (rodado de novo aqui) | Tela em inglês |
|---|---|---|---|
| Torre | 159 | 4/4, 14 asserções (também verde em EN) | limpa ([print](../../docs/evidencias/2026-11-27-v2-i18n/torre-en.png)) |
| Raio-X | 374 | 6/6, 20 asserções | limpa, sem caso aberto ([print](../../docs/evidencias/2026-11-27-v2-i18n/raiox-en.png)) |
| IA & Agentes | 458 | 6/6, 22 asserções | limpa ([print](../../docs/evidencias/2026-11-27-v2-i18n/ias-en.png)) |
| Guardrails | 293 | 5/5, 15 asserções | limpa ([print](../../docs/evidencias/2026-11-27-v2-i18n/guardrails-en.png)) |

**Como ficou:**
- Cada app tem o `test/i18nChaves.js`. Ele confere as mesmas chaves nas três línguas, os mesmos `{n}`, nenhuma chave pedida faltando e nenhum apóstrofo junto de `{n}`.
- Número, data e lista saem do `sap/ui/core/format`, no idioma da sessão.
- As quatro telas subiram ao S/4 (ZAIG_TORRE_V2, ZAIG_RAIOX_V2, ZAIG_IAS_V2 e ZAIG_REGRAS_V2), na S4HK914348.

**As sobras, resolvidas (27/11/2026, pedido da Validação):**
- **A IA & Agentes compara código, não texto.** O ABAP manda o `grupoId` do bloco (ONDE, QUANDO, QUEM, OQUE, QUANTO, PROTEGIDOS), pela `ZCL_AIG_GR_PORQUE`, e o `usuarioTipoCod` da IA (o USTYP; A = de pessoa), pela `ZCL_AIG_GR_API`. A tela compara pelo código e só cai no texto em pt quando o serviço é antigo. A `b.frase` era comparada só no app V1 do Guardrails, que não muda.
- **O Guardrails sem `.split('{0}')`.** Os 20 trechos passaram pelos formatters `.fmt`, `.fmtLista` (a lista sai junta pelo `ListFormat` do idioma), `.fmtSe` e `.fmtObjeto`.
- **A prova:**
  - OPA do Guardrails 5/5 (15 asserções) e da IA & Agentes 6/6 (22);
  - a tela do Guardrails aberta em EN;
  - `ZCL_AIG_TESTE_TXT` 5/5: ganhou "toda regra tem código de grupo";
  - as duas telas e as duas classes no S/4.

**Ficou para depois:**
- **(Resolvido acima.) O que a IA & Agentes compara pelo texto em português.** Ela ainda compara alguns textos do serviço pelo valor em pt: `b.grupo`, `usuarioTipo` e `b.frase`. Ela aceita as duas línguas, mas o certo é o ABAP mandar um código junto do texto.
- **(Resolvido acima.) O formato antigo no Guardrails.** Uns 15 textos com valor seguem no `.split('{0}')`: funcionam nos dois idiomas, mas o número sai sem o formato do idioma.
- **O Raio-X em inglês com caso aberto.** O menu "Decidir o caso" e os diálogos estão no i18n, mas não foram vistos na tela em inglês.
- **A conferência no launchpad,** que espera o login do Renato.

**Como se divide:** uma sessão por tela, cada uma só na pasta `app/webapp` dela. O ABAP (a `ZAIG_V2`, as respostas por idioma e a PEND) fica nesta sessão.

