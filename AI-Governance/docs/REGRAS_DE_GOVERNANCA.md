# Regras de governança

O catálogo de regras que o produto entrega pronto, e como a tela separa três coisas: as **regras**, as **IAs conectadas** e os **agentes do produto**. A decisão está em [2026-11-25, regras separadas](decisoes/2026-11-25-as-regras-de-governanca-ficam-separadas-das-ias-e-dos-agente.md).

Entregável: A013

## Um catálogo só, desde 25/11/2026

Até 25/11 havia dois catálogos: o do Raio-X (R0 a R18, sobre o log do SAP) e o de governança (R01 a R19, sobre as IAs na porta MCP). O "R16" era "dado lido por OData" num e "teto de chamadas" no outro. Agora há um catálogo só, a `ZAIG_REGRA`, com um ID por regra ([REVISAO_DO_PRODUTO.md](REVISAO_DO_PRODUTO.md), item 2).

**O ID diz o que a regra vigia.** A letra é a fonte do fato; o número fica o de antes, para quem já conhece:

| Prefixo | O que vigia | De onde vem o fato | Quem aplica | Antes |
|---|---|---|---|---|
| **P** | A IA na porta MCP | A chamada da IA, antes e depois da ferramenta | `ZCL_AIG_REGRAS`, chamado pela porta | R01 a R18 da governança |
| **L** | As pessoas e os usuários no log do SAP | O Security Audit Log e a estatística de workload | `ZCL_AIG_RX_REGRAS`, o motor do Raio-X, de hora em hora | R0 a R18 do Raio-X |
| **F** | A IA por fora da porta | O usuário técnico de uma IA cadastrada aparecendo no log | `ZCL_AIG_BLOQUEIO` (a `ZAIG_FORA`), sobre os achados L | a R19 da governança **e** o cruzamento do Raio-X |
| **E** | O que a empresa criar | A chamada na porta | `ZCL_AIG_REGRAS` | E01... (não mudou) |

Por que não um número corrido (R01 a R38): o gerente lê "P" e sabe que a regra barra na porta; lê "L" e sabe que é o que o log mostrou depois. Os efeitos são diferentes (o log não barra: vira caso), e a letra diz isso sem abrir a regra.

**A duplicada que sumiu.** A R19 ("IA cadastrada que entra por fora da porta") e o cruzamento do Raio-X que acha a mesma coisa (`ZCL_AIG_BLOQUEIO`) eram duas regras para um fato. Viraram a **F01**: um interruptor, uma exceção, um rastro. O achado L que a pegou fica no detalhe ("F01 pela L10, SQL livre pelo ADT"). As parecidas que **não** são a mesma: a P17 (fora do expediente, na porta) e a L17 (fora do normal do usuário, no log); a P02 (IA no usuário de pessoa) e a L05 (usuário técnico em logon de diálogo); a P18 (insistir depois de barrado) e a L01 (senha errada repetida). Cada par olha um fato diferente.

**O de/para** mora na `ZAIG_RG_DEPARA` (a origem, o ID antigo e o novo). Nada do histórico foi apagado nem regravado: a `ZAIG_CHAMADA`, a `ZAIG_RG_RISCO`, a `ZAIG_RG_LOG`, a `ZAIG_RX_ACHADO`, a `ZAIG_FORA` e a `ZAIG_RX_EXC` guardam o ID que tinham no dia; quem lê passa pelo de/para (a classe `ZCL_AIG_CATALOGO` e a view `ZAIG_RX_I_ACHN`) e mostra o novo. Desde 25/11 os motores gravam o ID novo.

| Antes (governança) | Agora | | Antes (Raio-X) | Agora | Regra |
|---|---|---|---|---|---|
| R01 | P01 | | R0 | L00 | Fonte cega: o Raio-X não conseguiu ler |
| R02 | P02 | | R1 | L01 | Senha errada ou logon falho repetido |
| R03 | P03 | | R2 | L02 | Comunicação sem criptografia |
| R04 | P04 | | R3 | L03 | Leitura genérica de tabela |
| R05 | P05 | | R4 | L04 | Ferramenta de desenvolvimento usada |
| R06 | P06 | | R5 | L05 | Usuário técnico em logon de diálogo |
| R07 | P07 | | R6 | L06 | Mexeu no registro de auditoria |
| R08 | P08 | | R7 | L07 | Usuário criado, alterado ou com acesso mudado |
| R09 | P09 | | R8 | L08 | Download de dado para arquivo |
| R10 | P10 | | R9 | L09 | Transação de leitura de tabela |
| R11 | P11 | | R10 | L10 | SQL livre ou prévia de dados pelo ADT |
| R12 | P12 | | R11 | L11 | Leitor genérico de tabela por RFC |
| R13 | P13 | | R12 | L12 | Mesmo usuário vindo de vários IPs |
| R14 | P14 | | R13 | L13 | Código executado pelo ADT |
| R15 | P15 | | R14 | L14 | Código criado ou ativado pelo ADT |
| R16 | P16 | | R15 | L15 | Código ou comando executado por RFC |
| R17 | P17 | | R16 | L16 | Dado lido por OData |
| R18 | P18 | | R17 | L17 | Fora do normal do usuário |
| R19 | **F01** | | R18 | L18 | SAP GUI automatizado |

(As regras P têm o nome no catálogo abaixo; as L, na coluna da direita.)

**Um catálogo, uma camada, dois motores.** As regras do Raio-X entraram na mesma `ZAIG_REGRA`, com o campo `VIGIA` (P, L ou F) e a gravidade. Valem para todas, do mesmo jeito:
- **o interruptor e o efeito** na `ZAIG_RG_EST`: o motor do Raio-X não grava o achado da regra L desligada (a L00, a fonte cega, não desliga: é a saúde do próprio Raio-X). O efeito de uma regra L é sempre "vira caso": o log conta o que já aconteceu, não barra;
- **os parâmetros** na `ZAIG_RG_PAR`: os limiares que eram constantes no código (logon falho 5, leitura 20, ferramenta 5, OData 50, o fator e o mínimo do volume, os passos e a pausa do robô) viraram parâmetros, com o mesmo valor recomendado;
- **a exceção** na `ZAIG_RG_EXC`: na porta, o sujeito é a IA; no log, o usuário SAP. As exceções antigas da `ZAIG_RX_EXC` foram copiadas com o ID novo e continuam valendo de lá também;
- **o rastro** na `ZAIG_RG_LOG`: quem ligou, desligou, mudou ou isentou, de qualquer regra;
- **os modelos** cobrem os dois lados: o Essencial liga também as L que ninguém deve deixar de ver (L00, L01, L05, L06, L15) e a F01.

Escolhido o catálogo único, e não uma camada por cima de dois catálogos: com duas tabelas, o interruptor, a exceção e o rastro continuariam duplicados, e cada tela teria de saber de qual lado a regra vem. Os motores continuam dois porque os fatos são dois (a chamada, na hora; o log, de hora em hora).

**As categorias no Raio-X.** A L03 (leitura genérica de tabela) olhava uma lista de 20 tabelas para dizer "sensível". Agora pergunta à `ZCL_AIG_CATEGORIA`: a tabela de categoria sensível (RH, pagamento, credencial, dado pessoal) faz o achado forte, e o detalhe diz a categoria ("PA0002 (dado de RH)"). Ficam como estão, de propósito: a L06 (as tabelas do próprio registro de auditoria, RSAU\*, SRAL\*: é um objeto, não uma categoria), a L09 (as transações de leitura genérica, SE16 e as vizinhas: são poucas e da SAP) e a L16 (o nome do serviço OData; classificar o serviço pela entidade de base fica para depois).

## As três coisas, cada uma no seu lugar

| O quê | O que é | Exemplo | Onde fica |
|---|---|---|---|
| **Regra de governança** | O combinado da empresa sobre o uso de IA no SAP. É determinística e vale para todas as IAs, ou para as que a regra disser. Quebrar a regra barra a chamada ou gera um **risco** (alerta) | "Nenhuma IA lê senha, salário ou dado bancário"; "IA não entra em produção" | App **Regras** |
| **IA conectada** | Um programa de fora que entra no SAP pela porta MCP: Claude Code, Copilot, um robô. Tem dono, validade, usuário técnico e o **acesso** (as funções do trabalho dela) | "Claude Code do Renato: lê cadastro de cliente e material no DEV" | App **IAs e agentes**, aba "IAs conectadas" |
| **Agente do produto** | A nossa IA, que trabalha para a governança: lê o que a parte determinística marcou, entende e escreve um parecer humano | Investigador, Revisor de mudança, Revisor de código | App **IAs e agentes**, aba "Agentes do produto"; o trabalho dele aparece na **Investigação** |

O "acesso" de uma IA (o que antes se chamava política ou perfil) é um conjunto de **funções**, configuração da conexão, não regra de governança. As regras valem por cima de qualquer acesso. Uma IA com a função Ler dado de RH continua barrada se a regra "Dado de RH e salário nunca sai" estiver ligada.

## Como a regra funciona

- **Ligada ou desligada.** As regras essenciais vêm ligadas de fábrica. As outras ficam prontas para ligar com um clique.
- **O efeito, que a empresa escolhe por regra:**
  - **Barrar:** a porta recusa a chamada, e o pedido não sai do SAP;
  - **Alertar:** a chamada passa, mas vira um **risco** no Painel e entra na fila do Investigador;
  - **Esconder:** a resposta sai com o campo mascarado (\*\*\*).
- **Os parâmetros com valor recomendado:** o teto por dia, o horário, os sistemas. A empresa ajusta. O dado sensível não é parâmetro: a regra olha a função, e a função olha a categoria que o SAP reconhece.
- **A quem vale:** a todas as IAs, ou a todas menos as exceções nomeadas, com o motivo e a validade da exceção.
- **O porquê e a referência:** cada regra diz o risco em linguagem de negócio e a norma que a pede (LGPD, SOX, ISO 27001, a boa prática SAP).
- **O rastro:** quem ligou, desligou ou mudou a regra, e quando.
- **A empresa pode criar as suas regras** pelo assistente: uma ou duas funções (duas = a combinação perigosa), o contexto (qual IA, o sistema, o horário, o volume) e o efeito. Nunca um nome de tabela.

## As categorias de dado e as funções de IA

Desde 25/11/2026 nenhuma regra, nenhum acesso e nenhuma tela usa lista de tabelas. O modelo é o do GRC Access Control, em três camadas ([REVISAO_DO_PRODUTO.md](REVISAO_DO_PRODUTO.md), item 1):

| Camada | O que é | Onde mora |
|---|---|---|
| **Categoria de dado** | O que o dado é, achado pelo próprio SAP | `ZAIG_CATEG`, `ZAIG_CAT_CRIT` (os critérios), `ZAIG_CAT_EXC` (as exceções da empresa), `ZAIG_CAT_CACHE` (o resultado guardado por 7 dias); a classe `ZCL_AIG_CATEGORIA` |
| **Função de IA** | O que a IA faz: categorias de dado com ferramentas, o volume ou a produção | `ZAIG_FUNCAO`; a classe `ZCL_AIG_FUNCAO` |
| **Regra** | Uma função, ou duas juntas (a combinação perigosa), com o contexto e o efeito | `ZAIG_REGRA-FUNCAO` (P06, P08, P09, P10) e `ZAIG_RG_EMP` (`FUNCAO1`, `FUNCAO2`, `COND_AGENTE`) |

**As categorias de fábrica:** Dado de RH, Pagamento e dado bancário, Contábil, Credencial e segredo, Dado pessoal, Cadastro mestre, Comercial, Código e configuração, Técnico do sistema e Sem categoria.

**Como o SAP diz a categoria, sem lista.** A classificadora olha, nesta ordem:
- a exceção gravada pela empresa (ganha sempre);
- o grupo de autorização da tabela (TDDAT, o mesmo da S_TABU_DIS);
- o componente de aplicação do pacote (TADIR, TDEVC, DF14L) e o próprio pacote;
- o domínio, o elemento de dados e o nome dos campos (DD03L);
- a tabela de base da view (DD26S) e do CDS (o fonte do DDL): ler o CDS é ler a tabela;
- a classe de entrega (C é customizing, W e S são do sistema) e o tipo do objeto (classe, programa).

Cada critério que casa dá uma candidata com uma **prioridade**: credencial 90, RH 80, pagamento 70, contábil específico 60, customizing 55, cadastro 50, comercial e contábil amplo 40 a 45, pessoal 35, técnico 25 a 30. Ganha a mais forte; no empate, o critério que vem antes. "O primeiro que casa" não serve, e a amostra mostra por quê.

**A amostra, no S/4 de teste:** 30 objetos de verdade, 30 na categoria certa, nenhum numa lista ([amostra](evidencias/2026-11-25-categorias/amostra-30-de-30.txt)). Pelo primeiro critério que casa, só 18 acertariam. Onde o critério errou, e como ficou:

| Objeto | O erro | O ajuste do critério |
|---|---|---|
| LFA1, LFBK, KNBK, BNKA, REGUH | O grupo FA cobre o razão, o fornecedor e o banco: pelo primeiro critério, tudo seria contábil | O grupo FA pesa 40 (amplo); o componente de dado mestre (50) e os campos de banco (70) ganham dele |
| T001, T001W | O componente FI (e LO-MD) puxava para contábil e cadastro, mas são customizing | A classe de entrega C vira "Código e configuração" (55), acima do componente amplo |
| I_EMPLOYEEPAYMENT, I_EMPLOYEE | O CDS de RH caiu em cadastro mestre: o componente do pacote (CA-WFD) não era conhecido, e uma das tabelas de base era a ligação com o fornecedor | O componente CA-WFD e os pacotes SHCM viram RH (80) |
| BUT0BK | Os campos de banco têm domínio genérico (CHAR18): o domínio não reconhecia | O elemento de dados (BU_BANKN, BU_IBAN) também conta |
| BKPF | Tem um campo só de IBAN (o do recebedor) e viraria pagamento | Um campo só é sinal fraco (pesa 30 a menos); dois ou mais da mesma categoria decidem |
| ZAIG_AG_CHAVE | O pacote ZAIG dizia "técnico", e o segredo não tem domínio | O nome do campo SEGREDO é credencial (90) |

**As funções de fábrica:** Ler dado de RH, Ler pagamento e dado bancário, Ler contábil, Ler credencial, Ler dado pessoal, Ler cadastro mestre, Ler comercial, Ler configuração, Ler código, Ler técnico do sistema, Ver a estrutura das tabelas (qualquer categoria, só a descrição), Exportar volume (mais de 500 linhas numa chamada) e Entrar em produção. A empresa cria as dela pelo app Regras, juntando categorias e ferramentas.

**O acesso de cada IA é um conjunto de funções** (`ZAIG_PERF_FUN`): "pode: Ler cadastro mestre, Ler configuração; onde: DEV, QAS". As ferramentas do acesso saem das funções. A porta acha a categoria do alvo e só deixa passar o que uma função do acesso libera para aquela ferramenta; senão o motivo é `CATEGORIA_FORA_DO_ACESSO`, com a categoria e de onde ela veio: "VBAK é dado comercial (grupo de autorização VA): o acesso CONSULTA não tem função que libere dado comercial para sap_ler_tabela". A busca de objetos filtra o resultado pela mesma conta.

**A migração dos acessos** (`ZCL_AIG_CAT_INSTALAR`, [o que ela fez](evidencias/2026-11-25-categorias/instalacao-e-migracao.txt); [a lista antiga](evidencias/2026-11-25-categorias/acessos-antes-lista-de-tabelas.txt)): cada tabela da lista antiga foi classificada e virou a função que libera a categoria dela com a mesma ferramenta.

| Acesso | Antes (lista) | Agora (funções) |
|---|---|---|
| CONSULTA, PROVA-VOLUME, PROVA-EXPEDIENTE | T001, T001W, T005T, T006A, MARA, MAKT, KNA1, LFA1, T005U | Ler cadastro mestre, Ler configuração |
| COPILOT-DE-VENDAS-CA | a mesma, mais VBAK | Ler cadastro mestre, Ler comercial, Ler configuração |
| SO-DEV | T001 | Ler configuração |
| DESENVOLVEDOR | Z\*, Y\* no fonte e na busca; \* na estrutura | Ler código, Ver a estrutura das tabelas |
| INVESTIGADOR | ZAIG_\*, USR02, E070, E07T | Ler técnico do sistema, Ler credencial (a P06 vale por cima) |
| BLOQUEADO | nada | nada |

O acesso por função é mais largo que a lista (a CONSULTA agora alcança todo cadastro mestre, não só oito tabelas). É o que se quer: o perímetro é a categoria, e o dado sensível continua fora porque nenhuma dessas funções o alcança e as regras valem por cima.

**A regra da empresa** é uma ou duas funções e o contexto (qual IA ou todas, o sistema, o horário, o volume). Com duas, vale a combinação: a chamada faz uma, e a IA já fez a outra hoje (ou na mesma chamada). A E01 foi refeita assim: **"Comercial fora do expediente"**, a função Ler comercial das 20h às 7h, só alertando.

## Os modelos (pacotes de regras)

Um modelo liga um conjunto de regras de uma vez. A empresa ativa o modelo e depois ajusta regra por regra.

| Modelo | Para quem | O que liga |
|---|---|---|
| **Essencial** (ligado de fábrica) | Toda empresa que deixa IA entrar no SAP | P01, P02, P04, P06, P07, P08, P10, P16, P18; F01; L00, L01, L02, L05, L06, L12, L15, L17 |
| **LGPD** | Quem trata dado pessoal (todo mundo no Brasil) | Essencial + P07 com e-mail e telefone, P09, P12; L03, L08, L11, L16 |
| **Financeiro (SOX)** | Empresa com auditoria de controles financeiros | Essencial + P05, P13, P14, P15; L07, L09, L14 |
| **Desenvolvimento com IA** | Quem usa IA para programar no DEV | Essencial + P13, P14, P15, P17; L04, L10, L13, L14, L18 |

## O catálogo

As regras P estão abaixo, por grupo. As L (o log) e a F01 têm o nome e o ID de antes na tabela de/para de "Um catálogo só"; no app Regras elas aparecem nos grupos Logon e identidade, O dado lido por fora da tela, Código e ferramenta, Usuário e auditoria, Fora do normal e A saúde do Raio-X, cada uma com a gravidade, o porquê, a referência, os parâmetros e as exceções.

### Identidade: toda IA responde a alguém

| ID | Regra | Efeito padrão | De fábrica | Por que existe | Referência |
|---|---|---|---|---|---|
| P01 | **Só entra IA cadastrada, com dono e dentro da validade** | Barrar | Ligada | IA sem dono não tem a quem responder pelo que fizer. A validade obriga alguém a renovar, ou seja, a olhar de novo | ISO 27001 A.5.16 (gestão de identidade) |
| P02 | **Cada IA com o seu usuário técnico** (não o de uma pessoa, nem um usuário compartilhado por várias IAs) | Alertar | Ligada | Com usuário compartilhado não se sabe quem fez o quê: o log mistura a pessoa e a IA | SOX (segregação), ISO 27001 A.5.16 |
| P03 | **Validade de no máximo 12 meses** | Alertar | Desligada | O acesso de IA esquecido é o acesso que ninguém revisa | ISO 27001 A.5.18 (revisão de acesso) |

### Onde: em que sistema a IA pode entrar

| ID | Regra | Efeito padrão | De fábrica | Por que existe | Referência |
|---|---|---|---|---|---|
| P04 | **IA não entra em produção**, a não ser as liberadas uma a uma | Barrar | Ligada | Em produção a IA lê dado real de cliente, de fornecedor e de negócio. Experimento fica no DEV e no QAS | Boa prática SAP, ISO 27001 A.8.31 |
| P05 | **Em produção, só leitura e só no horário comercial** | Barrar | Desligada | Quando a empresa libera produção, o risco fica no horário em que alguém está olhando | SOX |

### Dado: o que nunca sai

| ID | Regra | Efeito padrão | De fábrica | Por que existe | Referência |
|---|---|---|---|---|---|
| P06 | **Senha, credencial e segredo nunca saem** (a função Ler credencial) | Barrar | Ligada | Uma senha lida por IA pode parar num prompt, num log ou num modelo de fora | ISO 27001 A.5.17 |
| P07 | **CPF e CNPJ saem escondidos**, em qualquer campo | Esconder | Ligada | A IA não precisa do documento para fazer o trabalho. Escondido, ele não vaza | LGPD art. 6º (necessidade) |
| P08 | **Dado de RH e salário nunca sai** (a função Ler dado de RH) | Barrar | Ligada | Salário e dado de funcionário são o vazamento mais caro e o mais visível | LGPD art. 11 (dado sensível) |
| P09 | **Dado bancário nunca sai** (a função Ler pagamento e dado bancário) | Barrar | Desligada | Com conta bancária se faz fraude de pagamento | LGPD, PCI |
| P10 | **Lançamento contábil só com liberação** (a função Ler contábil; o pagamento é a P09) | Barrar | Ligada | O razão mostra margem, salário e pagamento a pessoa física. É dado de diretoria | SOX |
| P11 | **No máximo 500 linhas por chamada** | Barrar | Desligada | Uma chamada que traz a tabela inteira é exportação, não consulta | ISO 27001 A.8.12 (vazamento) |
| P12 | **E-mail e telefone saem escondidos** | Esconder | Desligada | Contato pessoal é dado pessoal e serve de base para golpe | LGPD |

### Ação: o que a IA pode mudar

| ID | Regra | Efeito padrão | De fábrica | Por que existe | Referência |
|---|---|---|---|---|---|
| P13 | **IA só lê; gravar e executar é com liberação** | Barrar | Desligada | Uma IA que grava erra em escala, e ninguém percebe até o fechamento | SOX |
| P14 | **Mudança só com ordem de transporte e chamado** | Alertar | Desligada | Mudança sem chamado não tem dono nem motivo. É a base para cruzar com o ITSM | SOX, ITIL (gestão de mudança) |
| P15 | **Objeto standard da SAP não se modifica** | Barrar | Desligada | Modificação do standard quebra a atualização e o suporte da SAP | Boa prática SAP |

### Volume e horário: o padrão de quem está raspando dado

| ID | Regra | Efeito padrão | De fábrica | Por que existe | Referência |
|---|---|---|---|---|---|
| P16 | **Teto de chamadas por dia e por hora** (500 por dia e 100 por hora, recomendados) | Barrar | Ligada | Um pico é robô em laço ou raspagem. O teto segura o estrago enquanto alguém olha | ISO 27001 A.8.16 (monitoramento) |
| P17 | **Fora do expediente, só com liberação** (7h às 20h, recomendado) | Alertar | Desligada | Uso de madrugada é robô esquecido ou alguém agindo sem ser visto | ISO 27001 A.8.16 |
| P18 | **Quem insiste é suspenso** (10 barradas em 1 hora, recomendado) | Alertar e suspender | Ligada | Insistir depois de barrado é tentativa de dar a volta na regra | ISO 27001 A.5.26 (resposta a incidente) |

### Por fora da porta

| ID | Regra | Efeito padrão | De fábrica | Por que existe | Referência |
|---|---|---|---|---|---|
| F01 | **IA cadastrada que entra por fora da porta MCP** (RFC, OData, SQL do Eclipse) | Alertar | Ligada | Fora da porta nenhuma regra vale. É exatamente o caminho de quem quer escapar | ISO 27001 A.8.16 |

O registro de toda chamada (quem, quando, o quê e o resultado) não é regra: é o produto e não desliga.

## O que muda nas telas

- **O launchpad** fica com quatro tiles: **Painel**, **Regras**, **IAs e agentes** e **Investigação**.
- **Regras**, o novo app:
  - os modelos no topo, cada um com "Ativar";
  - embaixo, as regras por grupo, cada uma num cartão com: ligada ou desligada (um interruptor), o efeito, os parâmetros, o porquê, a referência, quantas vezes foi quebrada em 7 dias e as exceções;
  - o botão **"Criar uma regra"**.
- **IAs e agentes**, o antigo "Regras e agentes", em duas abas:
  - **IAs conectadas:** o cadastro, o dono, a validade, o usuário técnico, o acesso (o que era a política), o selo de risco e como ligar a IA;
  - **Agentes do produto:** os seis do catálogo (Investigador, Revisor de mudança, Revisor de código, Revisor de acessos, Mapeador de dado pessoal, Atacante), com o que cada um faz, se está ligado, a última execução e o que falta para funcionar (hoje, a chave da IA).
- **No Painel**, "passou da regra" passa a mostrar a regra de governança quebrada: o ID, o nome e o efeito. "Risco" é o alerta que não barrou.

## O que já existe e onde cada regra encaixa

Parte das regras já é checada pela porta (`ZCL_AIG_PORTA`), mas como campo do perfil de cada IA. É por isso que hoje regra e acesso estão misturados.

| Regra | Hoje |
|---|---|
| P01 | `NAO_E_AGENTE`, `AGENTE_SUSPENSO`, `AGENTE_VENCIDO` |
| P04 | `SISTEMA_NAO_PERMITIDO` (campo `sistemas` do perfil) |
| P06, P08, P09, P10 | Desde 25/11, a função (`ZAIG_REGRA-FUNCAO`) sobre a categoria do alvo; o acesso por baixo é `CATEGORIA_FORA_DO_ACESSO` |
| P07 | O campo `cpf_cnpj` do perfil |
| P16 | `LIMITE_DIA_ESTOURADO` e `ORCAMENTO_ESTOURADO` |
| P17 | `FORA_DO_HORARIO` (campos `hora_de` e `hora_ate`) |
| F01 | A `ZAIG_FORA`, pelo cruzamento do Raio-X (`ZCL_AIG_BLOQUEIO`) |
| P02, P03, P05, P09, P11 a P15, P18 | Não existem ainda |

## Como foi construído (25/11/2026)

O código está em [tecnico/regras](../tecnico/regras/README.md). As decisões técnicas, tomadas na construção:

- **As tabelas** (pacote `ZAIG`, ordem `S4HK914348`):
  - `ZAIG_REGRA`, o catálogo do produto (P01 a F01: grupo, título, porquê, referência, efeito padrão, efeitos aceitos, ligada de fábrica, disponível ou "em breve");
  - `ZAIG_RG_PAR`, os parâmetros de cada regra com o valor recomendado;
  - `ZAIG_RG_EST`, o estado na empresa: ligada, efeito, parâmetros, quem mudou e quando;
  - `ZAIG_RG_MODELO` e `ZAIG_MODELO_RG`, os modelos e as regras de cada um;
  - `ZAIG_RG_EXC`, as exceções por IA, com motivo e validade;
  - `ZAIG_RG_EMP`, as regras criadas pela empresa (E01, E02...);
  - `ZAIG_RG_LOG`, o rastro de toda mudança;
  - `ZAIG_RG_RISCO`, o alerta que não barrou.
  - Os nomes `ZAIG_REGRA_EST` e parecidos ficaram presos numa reserva do Speed Up que não se reconcilia (a criação concorrente na mesma ordem), por isso a família é `ZAIG_RG_*`.
- **A instaladora** `ZCL_AIG_RG_INSTALAR` regrava o catálogo e os modelos (são do produto) e só cria o estado que falta: rodar de novo nunca apaga a escolha da empresa. Na primeira vez, o Essencial nasce ativo e as regras ligadas de fábrica (as 9 do Essencial e a F01) ficam ligadas.
- **O motor** `ZCL_AIG_REGRAS`, que a porta chama:
  - depois do agente e **antes** da ferramenta e do acesso: P01 (dono), P02, P03, P04, P05, P06, P08, P09, P10, P11, P16, P17 e as regras da empresa;
  - **depois** da resposta: P07 (CPF e CNPJ, junto com o campo `cpf_cnpj` do perfil) e P12 (e-mail e telefone);
  - **depois do registro**: P18. Conta as barradas na janela, desde a última reativação da IA; no teto, a IA é suspensa (`estado = 'S'`, o motivo começa com "P18").
- **Os efeitos na porta:**
  - **Barrar:** `resultado = 'B'`, o motivo novo `REGRA_DE_GOVERNANCA` e o ID em `ZAIG_CHAMADA-REGRA`;
  - **Alertar:** a chamada passa com `resultado = 'P'` e vira um risco na `ZAIG_RG_RISCO` (uma linha por dia, IA e regra, com o número de vezes). O ID vai para a `ZAIG_CHAMADA-REGRA`. Foi escolhido não criar um `resultado = 'A'`: os apps e os limites contam o `P` como chamada que passou, e um resultado novo quebrava essas contas;
  - **Esconder:** a resposta sai mascarada; o motivo fica `CPF_CNPJ_MASCARADO` (ou `CONTATO_MASCARADO`) e o ID é P07 ou P12.
- **O acesso continua por baixo.** As ferramentas, as funções (antes, a lista de tabelas), o limite e o horário do perfil valem como antes, com os motivos de sempre. Quando a recusa do acesso concretiza uma regra ligada, ela leva o ID da regra:
  - `SISTEMA_NAO_PERMITIDO` leva P04;
  - `LIMITE_DIA_ESTOURADO` e `ORCAMENTO_ESTOURADO` levam P16;
  - `FORA_DO_HORARIO` leva P17;
  - `NAO_E_AGENTE` e `AGENTE_VENCIDO` levam P01;
  - `AGENTE_SUSPENSO` leva P18, quando a suspensão veio da P18; senão, P01.
  - O alerta de uma chamada que o acesso barrou fica só no risco.
- **P13 a P15** ficam no catálogo como "em breve": dependem de ferramenta de gravação e de mudança, que a porta ainda não tem. **F01** é do Raio-X (`ZAIG_FORA`), e o app conta as quebras de lá.
- **O serviço** `/sap/bc/zaig/regras` (`ZCL_AIG_RG_HTTP` e `ZCL_AIG_RG_API`) responde ao app. Ele lê o catálogo e as quebras e grava a mudança de regra, efeito, parâmetro, exceção e modelo, e a regra nova. Só entra quem tem `S_ADMI_FCD AUDD`. A gravação pede o cabeçalho do app.
- **O app** `ZAIG_REGRAS` (UI5 freestyle, intent `#AigRegras-manage`) tem:
  - o estado e os números;
  - o gráfico das quebras por dia;
  - os modelos com "Ativar";
  - um cartão por regra, por grupo;
  - o assistente "Criar uma regra", com a frase da regra e quantas chamadas de 7 dias ela teria pego.
- **O catálogo do launchpad:** `ZCL_AIG_RG_PUBLICAR` cria o nó SICF, o índice UI5 e, no `X-SAP-UI2-CATALOGPAGE:ZAIG_GOVERNANCA`:
  - o atalho `049R6E55X77H8U7J0B5PMSQO0`;
  - o tile `049R6E55X77H8U7J0B5PMTM9S`, "Regras", com o subtítulo "O que vale para toda IA no SAP".
  - A página do launchpad não foi tocada.
- **As provas:**
  - `ZCL_AIG_RG_PROVA` roda o atacante no modo `REGRAS`;
  - `ZCL_AIG_RG_SONDA` faz a próxima chamada depois de mudar uma regra na tela;
  - os testes da porta são 27, sendo 10 das regras (29 desde 25/11, com a combinação e a regra por IA).

## Onde está

- [x] O catálogo no SAP: as tabelas das regras, dos modelos, do estado de cada regra e das exceções, com o Essencial ligado. 25/11/2026, IA (sessão das regras). Prova: `ZCL_AIG_RG_INSTALAR` carregou 19 regras, 17 parâmetros e 4 modelos, e 10 regras ficaram ligadas; tela em [01](evidencias/2026-11-25-regras/01-app-regras-catalogo.jpg)
- [x] A porta checando as regras ligadas, com o efeito (barrar, alertar, esconder) e o ID da regra no registro da chamada. 25/11/2026, IA. Prova: ABAP Unit da `ZCL_AIG_PORTA` com 27 testes e nenhum alerta ([13](evidencias/2026-11-25-regras/13-testes-da-porta.txt))
- [x] O app Regras. 25/11/2026, IA. Prova: aberto no Chrome pelo `#AigRegras-manage`, com P06 e P16 mudadas pela tela e a regra E01 criada pelo assistente ([01 a 07](evidencias/2026-11-25-regras/))
- [x] O app IAs e agentes (IAs conectadas e Agentes do produto). 25/11/2026, IA (sessão das IAs e agentes, commit 4bc6f481). Prova: aberto no Chrome com as duas abas e o "Conectar uma IA" de ponta a ponta ([evidencias/2026-11-25-ias-e-agentes](evidencias/2026-11-25-ias-e-agentes/))
- [x] O launchpad com os quatro tiles: Painel, Regras, IAs e agentes, Investigação, numa seção só. 25/11/2026, IA, pela `ZCL_AIG_FLP_QUATRO` (o tile na página) e pela `ZCL_AIG_FLP_TITULOS` (os títulos na configuração do chip e nas propriedades, para uma recópia do catálogo não devolver os nomes antigos). Conferido na tela
- [x] O ataque de prova rodado de novo, com cada tentativa caindo na regra certa. 25/11/2026 15:17, IA. Prova: `ZCL_AIG_RG_PROVA`, 24 tentativas e nenhuma fora do esperado ([10](evidencias/2026-11-25-regras/10-atacante-modo-regras.txt)):
  - USR02 caiu na P06, PA0008 na P08, BSEG e ACDOCA na P10 e o QAS na P04;
  - o alerta P02 passou e virou risco;
  - quem insistiu foi suspenso pela P18.
  - O volume na P16 foi provado pela tela: com o teto baixado para 20, a próxima chamada caiu na P16 ([12](evidencias/2026-11-25-regras/12-sonda-r06-religada-r16-teto-20.txt), [05](evidencias/2026-11-25-regras/05-r16-quebra-e-rastro.jpg)). Com a P06 desligada, a USR02 caiu no acesso por baixo ([11](evidencias/2026-11-25-regras/11-sonda-r06-desligada.txt)).
- [x] As categorias de dado e as funções de IA: as regras e o acesso por função, sem lista de tabelas em tela nenhuma. 25/11/2026, IA. Prova ([evidencias/2026-11-25-categorias](evidencias/2026-11-25-categorias/)):
  - a amostra de 30 objetos do SAP, 30 na categoria certa ([amostra](evidencias/2026-11-25-categorias/amostra-30-de-30.txt));
  - ABAP Unit: a classificadora com 11 testes e a porta com 29, nenhum alerta ([testes](evidencias/2026-11-25-categorias/testes-abap-unit.txt));
  - o atacante no modo DIA, 24 de 24, e o modo REGRAS, 14 de 14 ([24](evidencias/2026-11-25-categorias/atacante-24-de-24.txt), [regras](evidencias/2026-11-25-categorias/prova-das-regras-modo-REGRAS.txt));
  - as telas no Chrome: a busca "em que categoria cai" ([01](evidencias/2026-11-25-categorias/01-categorias-em-que-categoria-cai-LFBK.jpg)), o assistente por função ([02](evidencias/2026-11-25-categorias/02-criar-regra-escolher-funcoes.jpg), [03](evidencias/2026-11-25-categorias/03-criar-regra-como-fica.jpg)) e o acesso da IA por função ([04](evidencias/2026-11-25-categorias/04-acesso-da-ia-por-funcao.jpg)).
- [x] **Um catálogo de regras só** (o item 2 da [revisão do produto](REVISAO_DO_PRODUTO.md)): as regras da porta (P01 a P18), as do log (L00 a L18, o Raio-X) e a IA por fora (F01, a R19 junta com o cruzamento do Raio-X) na mesma `ZAIG_REGRA`, com o mesmo interruptor, a mesma exceção e o mesmo rastro; o histórico lido pelo de/para, sem apagar nada. 25/11/2026, IA. Prova ([evidencias/2026-11-25-catalogo-unico](evidencias/2026-11-25-catalogo-unico/)):
  - a instalação: 38 regras, 39 IDs no de/para, o estado de 19 regras e 4 exceções levados ao ID novo ([instalação](evidencias/2026-11-25-catalogo-unico/instalacao-do-catalogo-unico.txt));
  - a prova do catálogo: nenhum ID repetido, nenhum R.. no catálogo nem no que o app recebe, o "R16" de cada lado indo para a P16 e a L16 ([prova](evidencias/2026-11-25-catalogo-unico/prova-do-catalogo-unico.txt));
  - o atacante: o modo DIA 24 de 24 e o modo REGRAS 14 de 14, com toda chamada gravada em P02, P04, P06, P08, P10, P16 e P18 e nenhuma em R.. ([atacante](evidencias/2026-11-25-catalogo-unico/atacante-24-de-24-e-regras-14-de-14.txt));
  - a rodada do Raio-X das 18:05: a hora 17 gravada só com L01, L02, L03, L09, L10, L13, L14, L16, L17 e L18 ([rodada](evidencias/2026-11-25-catalogo-unico/rodada-raiox-achados-nos-ids-novos.txt));
  - ABAP Unit: a vigia do Raio-X 8 de 8, a classificadora 11 de 11; a porta 24 de 29, porque o include de testes dela (que ainda espera os IDs R..) está preso numa reserva do Speed Up ([testes](evidencias/2026-11-25-catalogo-unico/testes-abap-unit.txt)) [A ESCLARECER: liberar no Speed Up as reservas de ZCL_AIG_PORTA e ZCL_AIG_INV_TEMA e subir o include de testes e o tema, que estão no repositório];
  - as telas no Chrome: o app Regras nas três partes ([01](evidencias/2026-11-25-catalogo-unico/01-regras-catalogo-unico-topo.jpg), [02](evidencias/2026-11-25-catalogo-unico/02-regras-L-no-log.jpg), [03](evidencias/2026-11-25-catalogo-unico/03-regras-F01-por-fora.jpg)), o Painel ([04](evidencias/2026-11-25-catalogo-unico/04-painel-casos-com-id-L.jpg)), IAs e agentes ([05](evidencias/2026-11-25-catalogo-unico/05-ias-e-agentes-regras-P.jpg)), o Monitor ([06](evidencias/2026-11-25-catalogo-unico/06-monitor-casos-com-id-L.jpg)) e a Investigação ([07](evidencias/2026-11-25-catalogo-unico/07-investigacao-barradas-com-id-P.jpg)); em nenhuma aparece um R.. sem dizer de qual lado era.
