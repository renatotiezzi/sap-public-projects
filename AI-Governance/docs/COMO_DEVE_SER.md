# Como o produto deve ser

Entregável: A008

Versão 1.2 · 26/11/2026

**O que entregamos gera valor e responde às dores centrais; o que atrapalha é a forma, não o conteúdo.** As telas de hoje já respondem às quatro dores do centro ("que IA entra", "o que ela pode", "o que ela fez", "o que ela consegue estragar") com coisas que nenhum log do SAP entrega sozinho: a frase de negócio do topo do Painel e da Investigação, o aviso do usuário compartilhado dito na língua do gerente, o "Pode / Onde / Quanto" de cada IA, o "Por que existe" de cada regra com a norma, o "Quebrada 44 vezes em 7 dias" e o assistente "Criar uma regra", que o dono chamou de sensacional ([a avaliação das telas](../.local/pesquisa/research_notes/Como%20deve%20ser%20o%20produto/avaliacao_das_telas.md)). A complexidade vem de três lugares que se somam, e por isso nenhum redesenho de tela sozinho a resolve: **o layout** põe tudo no mesmo nível (a lista de Regras tem cerca de **480 partes numa página**; IAs e agentes tem **46 botões, 26 campos e 19 diálogos**), **o conteúdo** traz o texto de quem constrói para a tela de quem usa (a mesma frase técnica em **19 regras**), e **a calibração** do motor abre caso demais (a P02 somou **371 pontos em 24 horas contra um limiar de 10**) ([a análise da revisora](../funcional/UX_ANALISE_DAS_TELAS.md)). A nota de limpeza do conjunto é **4,6 de 10**, e dentro do mesmo app convivem a pior tela (a lista de Regras, 1,8 na [régua](UX_PRINCIPIOS.md)) e a melhor (o assistente, 9,4): o produto já sabe fazer a tela certa. Os pares que o mercado elogia chegam à calma pelos mesmos poucos gestos (o pacote ligado que mostra só o desvio, o contador que vira filtro, a combinação perigosa no lugar do achado solto, o "concluído" que só o sistema confirma, a visão do auditor), e nenhum deles exige cortar uma funcionalidade. A SAP já grava quase tudo o que o gerente quer saber, mas em telas técnicas, com retenção curta e por papel técnico; o produto vale ao **guardar a foto diária, traduzir e juntar as camadas**, começando no S/4, depois o CPI, a BTP e o HANA Cloud. Nada disto foi testado ainda com um gerente de SAP real, e o uso real do produto é zero.

**Como ler as marcas.** **[Pesquisa]**: estudo acadêmico ou experimento. **[Guia]**: diretriz oficial de design ou documentação oficial de produto. **[Fornecedor]**: dado, blog, press release ou página de quem vende. **[Voz do usuário]**: avaliação de quem usa o produto (G2, fórum). **[Inferência]**: conclusão deste documento, sem fonte que a afirme. **[Evidência]**: print ou código do nosso produto, de 25/11/2026. **[A verificar]**: fato técnico padrão do ABAP e do Basis cuja página não foi aberta nesta pesquisa. Onde uma página da SAP recusou a leitura (HTTP 403), está dito. Sem estimativa de horas: onde cabe, a complexidade é baixa, média ou alta. Este documento segue duas decisões do dono: **menos complexidade, não menos valor** ([a decisão](decisoes/2026-11-26-menos-complexidade-nao-menos-valor-so-se-corta-o-que-nao-ger.md)), que substitui as sugestões de corte de [as dores reais e a resposta mínima](DORES_E_RESPOSTA_MINIMA.md), e **o produto governa o SAP inteiro do cliente** ([a decisão](decisoes/2026-11-26-o-produto-governa-o-sap-inteiro-do-cliente-comeca-no-s-4-e-e.md)).

---

## 1. Em uma página

**O veredito.** Sim, gera valor e responde à dor: as dores 1 a 4 têm resposta em tela hoje, a 5 (o custo) e a 7 (o código da IA) têm resposta parcial no motor, e a 6 (a exploração) ainda não tem app. O valor está guardado; a complexidade está em como ele aparece. A régua que mede isso agora é uma só, [os princípios de experiência](UX_PRINCIPIOS.md), com dezoito princípios conferíveis (o E18, "a tela continua rica", é eliminatório) e uma ficha de 0 a 10.

**As cinco maiores mudanças**, nenhuma delas um corte:

| # | A mudança | Tipo | Por que é das maiores |
|---|---|---|---|
| 1 | **Duas frases por regra no catálogo** (a do usuário e a técnica) e o **glossário de cinco palavras** | Conteúdo | Tira o código e o nome técnico de toda tela que mostra regra (Regras, Investigação, Painel, Monitor) sem mexer em view nenhuma |
| 2 | **Um fato do mesmo sujeito conta uma vez** (o usuário compartilhado vira um achado por IA, não 3 pontos por chamada) | Calibração | Sem isso, a lista mais limpa ainda mostra dezenas de casos iguais e "Alto" para quase todo mundo |
| 3 | **A lista de Regras em pacotes**, agrupada pelo que protege, aberta em "Pedem atenção", com cartão de 4 coisas e o resto a um clique | Layout | Resolve a queixa literal do dono ("você rola e aparece mais") mantendo cada informação |
| 4 | **O Painel vira "Hoje"**: a frase, até 3 ações com botão, os números com ícone e tendência (que filtram) e o gráfico por hora ficam; sai a subfrase que repete os números e a lista com rolagem própria | Layout e processo | Acrescenta a pergunta que o gerente faz ("o que eu faço hoje?") sem tirar a riqueza da tela ([a decisão](decisoes/2026-11-26-a-tela-continua-rica-tira-o-excesso-nao-os-elementos-visuais.md)) |
| 5 | **Um mapa de cor e um "por quê" neutro em todo o produto**, e todo número do topo filtra | Layout | A barrada deixa de ser vermelha, o vermelho volta a significar "pede alguém", e cada número leva à sua lista |

**A ordem da expansão:** **S/4** (agora, só por ABAP) → **CPI** (uma service key de leitura; as integrações que vão parar por certificado e o trace em produção) → **BTP** (um OAuth client por subconta; o audit log, o custo da IA, o inventário de agentes) → **HANA Cloud** (um usuário com AUDIT READ, onde o cliente o tem). A ordem pela facilidade não muda; a ordem pelo valor pode inverter num cliente com muita IA na BTP, em que o custo da IA vale mais cedo que o CPI ([o que a SAP já tem](../.local/pesquisa/research_notes/Como%20deve%20ser%20o%20produto/o_que_a_sap_ja_tem.md)) [Inferência]. **A expansão acrescenta fontes, não telas**: cada app ganha um filtro "Onde" (S/4, CPI, BTP, HANA), e o cartão "o que não enxergamos daqui" diz quais camadas ainda não estão ligadas [Inferência].

**Os oito apps ficam; o que muda é a camada.** A resposta mínima de "um app, três telas" das dores sobrevive como a primeira camada de cada papel, não como corte: no launchpad, cada pessoa vê **no máximo quatro blocos**, os do papel dela, e a tela de entrada de cada app cumpre os quatro blocos da régua [Inferência].

---

## 2. Tela por tela

### 2.0 O mapa das telas de hoje contra os apps do mapa

| App do mapa | A tela de hoje (app técnico) | Nota de limpeza da revisora | A dor que responde | Gera valor? |
|---|---|---|---|---|
| (o grupo do launchpad) | "Governança de IA" | — | A porta para todas | Sim |
| Torre de Controle | Painel (`visao-geral`) | 5 | 1, 3, 4 | Parcial: diz o que aconteceu, não o que fazer |
| IA & Agentes | IAs e agentes (`guardrails`) | 3 | 1, 2 | Sim, o maior valor de negócio |
| Guardrails | Regras: a lista, o assistente, Funções e Categorias (`regras`) | 3 | 2, 3, 4 | Sim, alto, mas soterrado na lista |
| Raio-X | Investigação (`investigacao`) e Monitor MCP (`monitor`, legado) | 7 e 4 | 3, 4, 7 | Sim (a Investigação); o Monitor repete o Painel |
| Central de Ação | Não existe (as ações viram botões soltos nos cartões) | — | Todas, no "o que eu faço" | — |
| Escudo LGPD | Não existe (as categorias de dado já sabem o que é sensível) | — | 3 no recorte do dado pessoal | — |
| Cofre de Evidências | Não existe ("Abrir o relato do dia" por caso) | — | 3 | — |
| Cyber Security | Não existe | — | 6 | — |
| (os agentes do produto) | Central de Agentes | 4 | — | Não avaliada a fundo nesta rodada |

As notas são da revisora, em 0 a 10, na versão preliminar dela ([a análise](../funcional/UX_ANALISE_DAS_TELAS.md)); a nota do app técnico `guardrails` é a de IAs e agentes, e o nome técnico confunde com o app Guardrails do mapa, que é o app `regras` [Evidência].

### 2.1 O launchpad, o grupo "Governança de IA"

O ponto de entrada já está certo no essencial: **um título que diz por onde começar** ("Comece pelo Painel: três perguntas sobre a IA no SAP") e três blocos com uma pergunta como subtítulo. O que falha é pequeno e caro: os subtítulos aparecem cortados ("Está tudo bem? Núm...", "As IAs conectadas a..."), o que tira o faro da informação ([NN/g, Information Scent](https://www.nngroup.com/articles/information-scent/)) [Guia], e a Regras, que o dono usa, não tem bloco no print mais recente [Evidência].

| | |
|---|---|
| **Na superfície** | Até 4 blocos por papel, cada um com o nome de peso do mapa e uma pergunta de até cerca de 25 caracteres: "Estou bem?", "Quem entra e o que pode", "O que vale para toda IA", "O que falta fazer" |
| **Por papel** [Inferência] | Gerente de SAP: Torre, IA & Agentes, Guardrails, Central de Ação. CISO: Torre, Raio-X, Cyber Security, Central de Ação. DPO: Torre, Escudo LGPD, Central de Ação. Auditor: Cofre de Evidências, só leitura |
| **Padrão do par** | O 1-1-3 do Fiori: um usuário, um cenário, poucas telas, por papel ([SAP Help](https://help.sap.com/saphelp_fiorierpx1_100/helpdata/en/2c/2c7252752e9f11e10000000a441470/content.htm)) [Guia] |
| **Tipo de correção** | Conteúdo (os subtítulos) e layout (o bloco da Regras e o grupo por papel) |

### 2.2 Torre de Controle, a partir do Painel

A frase do topo é a melhor coisa do produto ("4 IAs passaram da regra hoje; a mais grave, IA curiosa, pediu salário de funcionário (tabela PA0008)"): responde "está tudo bem?" melhor que qualquer número. Abaixo dela, a **mesma contagem aparece duas vezes** acima da dobra (a subfrase com cinco números e os quatro indicadores), há **três rolagens** na mesma tela, a parte "O que aconteceu" traz códigos de regra e nomes de função técnica, e **"barradas" está em vermelho**, quando a chamada barrada é a porta funcionando [Evidência]. Falta o que os pares põem no topo: **o que fazer**. O Secure Score abre com um número, os "pontos obtidos de pontos possíveis" e as ações já ordenadas pelo ganho e pelo esforço, e o "Completed" é confirmado pelos dados, nunca à mão ([Microsoft Learn](https://learn.microsoft.com/en-us/defender-xdr/microsoft-secure-score-improvement-actions)) [Guia]; a Home da ServiceNow AI Control Tower é descrita como a visão única das "top priority actions" ([ServiceNow Docs](https://www.servicenow.com/docs/r/SRy58xeijUUqttfwLgfrHQ/ArxN6qiAut4aZKym0_HaKg)) [Guia].

| | |
|---|---|
| **Valor e dor** | Parcial. Dores 1, 3 e 4. Responde "está tudo bem?", não "o que eu faço hoje?" |
| **Na superfície (4 grupos, todos ricos)** | (a) a frase de hoje com **até 3 ações com botão** ("A IA curiosa pediu salário 9 vezes: suspender ou dar exceção até a data?") e, quando existir, a nota de 0 a 100 com a seta contra 30 dias; (b) os **4 números com ícone e tendência**, como hoje, sem a subfrase que os repete, cada um um filtro; (c) **o gráfico por hora**, como hoje, clicável; (d) **as IAs que pedem atenção**, no máximo 5 cartões com a cor de estado e "ver todas", sem rolagem própria. "A prova do período" é um botão no cabeçalho |
| **A um clique** | A lista inteira das IAs (o app IA & Agentes filtrado); os casos (o Raio-X filtrado em "graves de hoje"); o detalhe técnico de cada caso (o `casoVerDetalheTecnico` já existe); "Um dia" dentro do seletor de data |
| **Padrão do par** | Um número e a próxima ação; a nota planejada (quanto a nota sobe com o que já está combinado); o top 3 com "ver todos", como o cartão "Agents at risk" ([Microsoft Learn, Agent Registry](https://learn.microsoft.com/en-us/microsoft-365/admin/manage/agent-registry)) [Guia]; faixas com nome, como o CRIS da SecurityBridge ([Business Wire](https://www.businesswire.com/news/home/20260317307785/en/SecurityBridge-Releases-the-Cybersecurity-Resilience-Index-for-SAP-CRIS-to-Set-the-Standard-for-SAP-Security-Maturity-Benchmarking/)) [Fornecedor] |
| **O que a SAP já tem** | O cartão "Security Status" do EarlyWatch e as validações do CSA no Cloud ALM dizem parte do "estou bem?", mas atrás de autorização de S-user ou de ferramenta de especialista ([SAP Support, EWA](https://support.sap.com/ewa); [SAP Support, CSA](https://support.sap.com/en/alm/sap-cloud-alm/operations/expert-portal/configuration-security-analysis.html)) [Guia]. A Torre lê esses resultados quando o cliente os tem; não refaz as checagens [Inferência] |
| **Tipo de correção** | Layout (os 4 blocos, a repetição fora, uma rolagem, a cor); conteúdo (o título do caso em frase de negócio); calibração (os "53 casos" e "16 graves" só são legíveis depois da P02) |

A fórmula da nota está estudada em [a Torre de Controle por dentro](apps/TORRE_DE_CONTROLE.md); ela ainda não existe na tela. Uma lição dos pares para quando existir: quem usa o Secure Score reclama da nota que não bate com o que fez ([Tech Community](https://techcommunity.microsoft.com/discussions/microsoftthreatprotection/securescore-bugs/4408047/replies/4463327)) [Voz do usuário], então **cada ponto precisa dizer por que não subiu** [Inferência].

### 2.3 IA & Agentes, a partir de IAs e agentes

É a tela de maior valor de negócio. O aviso do usuário compartilhado ("no log não se sabe quem fez o quê, a pessoa ou qual IA") é a dor 1 na língua do gerente, e a ficha da IA (um cabeçalho, três cartões, 5 ações) é a melhor segunda camada do produto [Evidência]. O problema é a lista: cerca de **20 elementos** acima da dobra, cartões de cerca de **14 partes** que mostram o acesso inteiro ("T001, T001W, T005T e mais 5"), o mesmo aviso amarelo em **5 de 8 cartões**, duas cores fortes por cartão, e a configuração da porta (modo de bloqueio, simulação, teste de chamada) convivendo com a operação [Evidência]. O par mais limpo é o registro de agentes da Microsoft: **três contadores do tenant que filtram com um clique**, uma coluna "Risks" que mostra só a contagem e abre o painel por severidade com o link para a origem, e o "Block" logo abaixo do nome do agente, com confirmação e o alcance escrito ([Microsoft Learn, Agent Registry](https://learn.microsoft.com/en-us/microsoft-365/admin/manage/agent-registry); [Microsoft Learn, Agent actions](https://learn.microsoft.com/en-us/microsoft-365/admin/manage/agent-actions)) [Guia].

| | |
|---|---|
| **Valor e dor** | Sim. Dores 1 e 2 |
| **Na superfície** | Título "IAs e agentes", a frase de hoje, **4 contadores que filtram** (Todas, Pedem você, Usuário de pessoa, Descobertas sem dono); o aviso do usuário compartilhado **uma vez**, na faixa, com "Corrigir as 6" (que abre o passo do usuário técnico no assistente de conectar); a lista com **5 coisas por IA**: nome e tipo, dono, estado em uma palavra, o "pode contra fez" em uma linha (nesta versão **por ferramenta**, "usou 2 de 5 ferramentas": a `ZAIG_PERMIS.ALVOS` está vazia nas 14 linhas no S/4, e o "por tabela" pede ler a autorização SAP do usuário técnico, a pergunta 6 da [aprovação das telas](../funcional/APROVACAO_DAS_QUATRO_TELAS.md)), a ação principal; a ordem padrão é "pede você" primeiro |
| **A um clique** | O acesso detalhado, o usuário técnico, a validade, o uso de 7 dias (a ficha, que já mostra isso bem); a coluna de risco abre o painel por severidade; "Suspender" logo abaixo do nome, na ficha, com o alcance; "Agentes do produto" na aba dele; a configuração da porta numa ação "Ajustes" |
| **Padrão do par** | Contador que vira filtro e risco como contagem na linha (Agent 365) [Guia]; o inventário que sugere o que falta, com duplicados prováveis e um agente de enriquecimento, em vez de pedir formulário ([ServiceNow Docs](https://www.servicenow.com/docs/r/SRy58xeijUUqttfwLgfrHQ/5GEQeQNnxerpqIvGQEme9Q)) [Guia]; o raio de impacto do agente, como o "Agentic Risk Map" da Noma ([Help Net Security](https://www.helpnetsecurity.com/2026/06/02/noma-brings-visibility-and-access-governance-to-ai-agents-and-mcp-servers/)) [Fornecedor] |
| **O que a SAP já tem** | O SAP AI Agent Hub, no LeanIX, é o inventário de agentes, LLMs e servidores MCP, com descoberta e o agente "pendente" até passar na verificação ([SAP Architecture Center](https://architecture.learning.sap.com/docs/ref-arch/jfhsd9)) [Fornecedor]. O STAD e o SAL mostram o que o usuário técnico do agente executou de fato [A verificar]. O produto **importa ou lê** o Agent Hub quando o cliente o tem e, quando não tem, deduz o inventário pelo SAL, pelo STAD e pelos destinos [Inferência] |
| **Tipo de correção** | Layout (cartão de 5, o aviso uma vez, a configuração atrás); calibração (o mesmo fato da P02 aparece aqui certo, um aviso por IA, e no motor deve ser igual) |

Com 50 IAs, a grade de cartões vira rolagem longa. **O cartão fica**: acima de cerca de 20 itens, os cartões se agrupam (pede você, ativas, sem uso no período) em grupos que fecham, com a contagem no título; a tabela com as 5 colunas é uma alternância que o usuário escolhe; a ficha abre no layout de colunas flexíveis do Fiori, com a lista à esquerda [Inferência; ajustado pela decisão "a tela continua rica"]. Os assistentes ("Conectar uma IA") ficam como estão: já seguem o padrão bom.

### 2.4 Guardrails: a lista de Regras (a tela que o dono criticou)

É a tela com mais valor guardado e mais complexidade exposta. Cada uma das cerca de **40 regras** é um cartão de **12 partes (16 com parâmetros)**, todas no mesmo nível, com **pelo menos 6 cores**; acima delas vêm **6 indicadores**, um gráfico, **4 cartões de modelo** que listam os IDs das regras e dois seletores; não há fim visível [Evidência]. O "Por que existe" com a norma é ouro para o auditor e para a venda, o "Quebrada 44 vezes" é o melhor sinal da tela, e o interruptor e o efeito são o controle real: nada disso sai do produto, tudo sai da superfície. Os pares que gerem centenas de regras não as mostram soltas: o Intune implanta o baseline e mostra o valor padrão de cada configuração ([Microsoft Learn](https://learn.microsoft.com/en-us/intune/device-security/security-baselines/overview)) [Guia]; a Cloudflare traz o pacote com a ação padrão por gravidade, o ajuste por pacote, tag ou regra, e a exceção como objeto próprio que vale acima do ajuste ([Cloudflare Docs](https://developers.cloudflare.com/waf/managed-rules/)) [Guia]; o Purview roda a política em simulação, com os alertas numa aba separada, antes de impor ([Microsoft Learn](https://learn.microsoft.com/en-us/purview/dlp-simulation-mode-get-started)) [Guia]; e o Drata separa "Failed" (a regra viu o problema) de "Error" (falta dado) ([Drata Help](https://help.drata.com/en/articles/4790546-monitoring)) [Guia].

**O redesenho que mantém todo o valor e a riqueza.** O esquema abaixo diz **onde** cada coisa mora, não o visual: os cartões, os ícones, a cor de estado, os números com ícone e o gráfico **continuam** ([a decisão](decisoes/2026-11-26-a-tela-continua-rica-tira-o-excesso-nao-os-elementos-visuais.md)); as referências de como ficar rico sem poluir estão em [as referências visuais](UX_REFERENCIAS_VISUAIS.md).

```
Regras                                         [Criar uma regra]  [Ver os modelos]
O que vale para toda IA no seu SAP · Modelo ativo: Essencial + LGPD

[🛡 31 de 40 ligadas]  [⚠ 3 pedem você ▲]  [⛔ 262 barradas em 7 dias ▼]   [gráfico de 7 dias, pequeno]
   (cada número com ícone e tendência é um filtro)

( Pedem atenção · 3 )  ( Todas · 40 )     [buscar regra, tabela ou ID]   [Adaptar filtros]

▾ Dado sensível · 8 regras · 2 pedem você
   [cartão] [cartão] [cartão]      ← a grade de cartões de hoje, com 4 coisas cada
▸ Produção e escrita · 7 regras · 1 pede você
▸ Volume e horário · 6 regras
▸ Quem entra (usuário, cadastro, validade) · 9 regras
▸ Regras da empresa · 10 regras
```

**O cartão continua cartão, com 4 coisas e os elementos ricos:** (a) o nome de negócio, com a função como ícone; (b) o interruptor, o único controle que grava na hora; (c) o efeito como selo ("Barra", "Alerta", "Esconde"); (d) o sinal, só quando há: "44 vezes em 7 dias" com um **micrográfico** dos 7 dias, e o selo "pede você" só quando a mesma IA insiste. A **cor de estado** fica na borda do cartão (o filete de hoje), só para estado. Quando não há quebra, o sinal não aparece. O ID da regra fica em cinza pequeno no painel e é aceito na busca.

**O clique abre o painel lateral** (o layout de colunas flexíveis do Fiori, com a lista visível à esquerda), com as seções: **Resumo** (a frase do usuário e o "por que importa" com a norma, em neutro); **Efeito** (o seletor Barrar, Alertar, Esconder, com um "Gravar"); **Parâmetros** (com o valor recomendado ao lado); **Exceções** (cada uma com o alcance, o motivo e a data de fim, valendo acima do ajuste, como na Cloudflare); **Quebras** (a lista e quem insistiu; o `dlgQuebras` já existe); **Histórico** (quem mudou, o "de fábrica" e o "antes R06"); **Detalhe técnico** (a frase técnica, o ID, o "como confere"); **Modelos** em que a regra está; **Apagar**.

**Os pacotes:** o modelo ativo cabe numa linha; "Ver os modelos" abre os 4 cartões num diálogo, e "18 regras" é um link, não a lista de IDs. Dentro do pacote, a lista mostra **só o que difere do padrão** ("Você mudou 2 regras deste pacote"). O essencial barra desde o primeiro dia; o pacote ou a regra nova de efeito forte nasce **observando** e mostra "teria barrado 12 vezes em 15 dias · Passar a barrar", que é o "teria pegado" do assistente aplicado ao pacote [Inferência, do padrão Purview].

**O agrupamento é pelo que a regra protege**, a pergunta do gerente ("o que está protegido?"), e não por onde ela roda (porta, log, por fora), que é a pergunta do engenheiro e vira um filtro em "Adaptar filtros" ([SAP, Filter Bar](https://www.sap.com/design-system/fiori-design-web/v1-148/ui-elements/filter-bar/usage)) [Guia, secundário]. Os 6 indicadores de hoje viram **3 números com ícone e tendência**, que filtram a lista, e o gráfico fica pequeno ao lado deles; o que se repetia entre os 6 sai. O estado vazio é uma frase: "Nada pede você · 40 regras conferidas às 08:12".

**Onde vai cada parte do cartão de hoje** (nenhuma sai do produto):

| A parte de hoje | Para onde vai |
|---|---|
| O ID em selo (P06) | Cinza pequeno no painel; aceito na busca |
| O título | Fica, como nome de negócio, na superfície |
| "Ligada · de fábrica: ligada · antes R06 da governança" | O estado fica no interruptor; "de fábrica" e "antes R06" vão ao Histórico |
| O interruptor SIM/NÃO | Fica na superfície |
| O selo "Função: Ler credencial" | Vira o ícone do nome |
| O seletor de efeito (Barrar, Alertar, Esconder) | O efeito vira texto na superfície; o seletor vai ao painel, com "Gravar" |
| A frase do efeito | Vai ao Resumo do painel |
| A caixa rosa "Por que existe" com a norma | Vai ao Resumo, em neutro; a primeira linha pode virar subtítulo cinza |
| "Como a porta confere" | Vai ao Detalhe técnico |
| "Quebrada 44 vezes" / "Nenhuma quebra" | Fica só quando há quebra; o zero some |
| O botão "Exceção" | Vai à seção Exceções, com alcance, motivo e data de fim |
| "Última mudança ... nos modelos ..." | Vai ao Histórico e à seção Modelos |
| Os parâmetros com "Gravar os parâmetros" | Vão à seção Parâmetros, com o recomendado |
| "Apagar" | Vai ao fim do painel |

| | |
|---|---|
| **Valor e dor** | Sim, alto. Dores 2, 3 e 4 |
| **Padrão do par** | O pacote ligado mostrando só o desvio (Intune, Cloudflare); simular antes de impor (Purview); a exceção como objeto acima do ajuste (Cloudflare); Failed contra Error (Drata) [Guia] |
| **O que a SAP já tem** | As regras do log (as L) leem o Security Audit Log e a estatística do SAP, que já existem em todo sistema ABAP [A verificar]; a categoria de cada tabela vem do que o SAP já sabe dela (grupo de autorização, componente do pacote, domínio dos campos, tabela base do CDS) [Evidência]. Para o tráfego MCP que passa pelo gateway da SAP, o MCP Gateway aplica política e limite de taxa ([Developers SAP](https://developers.sap.com/tutorials/btp-integration-suite-mcp-gateway.md)) [Guia]: o produto não repete essa política, lê o resultado dela quando a expansão chegar à BTP [Inferência] |
| **Tipo de correção** | Layout (o cartão de 4, o painel, o agrupamento, "Pedem atenção", o topo sem indicadores, os modelos numa linha, um jeito de gravar, a cor); conteúdo (as duas frases no `ZAIG_REGRA`, a frase repetida das 19 regras L vira o subtítulo do grupo, a F01 sem a lista de códigos, a L06, a L11 e a L19 sem nomes técnicos na frase do usuário, os acentos da L19) |

O agrupamento por "o que protege" precisa ser conferido contra os 40 IDs; algumas regras cabem em dois grupos e a escolha é do dono [Inferência].

### 2.5 Guardrails: o assistente "Criar uma regra"

É o modelo do produto e fica como está, com dois ajustes pequenos. Ele cumpre o que a régua pede do assistente: **4 passos com nome de pergunta**, **13 cartões de função** com ícone, nome de negócio e uma frase, nenhum código a digitar, a combinação perigosa explicada como a segregação de funções numa frase, "contexto vazio vale para tudo" como padrão seguro, a frase "Como a regra fica" e o que a regra teria pegado antes de gravar, e "Criar e ligar" desabilitado até a escolha [Evidência]. O Fiori indica o assistente para criar objeto, de 3 a 8 passos, com o passo opcional marcado ([SAP, Wizard](https://www.sap.com/design-system/fiori-design-web/v1-142/ui-elements/wizard/usage)) [Guia, secundário].

| | |
|---|---|
| **Valor e dor** | Sim. É o "regra pela frase" que o GRC não tem |
| **Ajuste 1** | O passo 2 marcado como opcional, com os padrões numa frase ("Vale para toda IA, em todo sistema, a qualquer hora · Mudar"): de 4 controles para uma decisão |
| **Ajuste 2** | Os 13 cartões agrupados em "Dado de negócio" e "Técnico" (ou os 9 mais usados primeiro), para caber sem rolar |
| **O que replicar nas outras telas** | Uma pergunta por tela, escolhas prontas com nome de negócio, cartões iguais de 3 a 5 partes, o padrão seguro já escolhido, a frase pronta antes do compromisso, cor só na seleção |
| **Tipo de correção** | Layout, pequeno |

### 2.6 Guardrails: Funções de IA e Categorias de dado

São a fundação que faz o assistente funcionar, e a busca "Em que categoria cai...?" (LFBK é dado bancário, com os critérios, os pesos e o "Não está certo? Gravar uma exceção") é uma prova de confiança excelente para o auditor e o Basis: o produto não é caixa-preta [Evidência]. Mas são telas de administrador, para poucos e poucas vezes, e hoje aparecem como abas do mesmo nível da lista de regras, com a contagem "(13)" e "(10)" disputando com "Regras (31)".

| | |
|---|---|
| **Valor e dor** | Sim, para poucos. Dores 2 e 3 (a prova do critério) |
| **Na superfície** | Nada na barra principal; um menu "Como o produto classifica" |
| **A um clique** | As duas abas, inteiras; a busca também onde a pergunta nasce: no painel da regra ("Quais tabelas esta regra pega?") e no detalhe da barrada ("Por que LFBK foi barrada?"), com a primeira linha só ("LFBK é Pagamento e dado bancário, pelo domínio BANKK") e "Ver como o SAP decidiu" abrindo os critérios e pesos |
| **Padrão do par** | A revelação progressiva: o avançado e raro na segunda camada, com o acesso visível ([NN/g](https://www.nngroup.com/articles/progressive-disclosure/)) [Guia] |
| **Tipo de correção** | Layout |

"Criar uma função" pode morar no próprio assistente, como o último cartão do passo 1 ("Outra função...") [Inferência].

### 2.7 Raio-X, a partir da Investigação e do Monitor MCP

A Investigação é a tela mais limpa do produto (7 de 10 para a revisora) e a frase do topo responde "o que essa IA está fazendo?" sem um número a decifrar; as ordens de transporte e os "3 objetos locais sem ordem de transporte" respondem perguntas que nenhum log do SAP responde sozinho [Evidência]. O que a atrapalha é quase tudo vermelho ou rosa (**7 de 8 sujeitos em "Alto"**), o cartão "A porta barrou 86 chamadas" que lista 9 a 12 motivos com código num parágrafo, e o "Por que importa" em itálico cinza no pé de cada cartão, a coisa que o gerente mais precisa e a menos visível [Evidência]. O Monitor MCP mostra os mesmos cartões de caso do Painel, com a caixa "Por que chamou atenção" idêntica em 4 de 4 cartões e os links do topo com nomes antigos [Evidência]. Os pares contam o caso como uma história: o incidente do Defender abre na "Attack story", com as entidades e o grafo do que elas atingiram ([Microsoft Learn](https://learn.microsoft.com/en-us/defender-xdr/investigate-incidents)) [Guia], e o Splunk soma os pontos no mesmo objeto, abre o caso quando a soma passa o limiar e desenha a linha do tempo com o tempo no eixo x e a pontuação no eixo y ([Splunk Help, Risk notables](https://help.splunk.com/en/splunk-enterprise-security-7/risk-based-alerting/7.2/identify-threat/risk-notables-in-splunk-enterprise-security); [Splunk Help, Risk Timeline](https://help.splunk.com/en/splunk-enterprise-security-7/risk-based-alerting/7.2/visualizations-to-evaluate-risk-notables/analyze-risk-events-using-the-risk-timeline-in-splunk-enterprise-security)) [Guia].

| | |
|---|---|
| **Valor e dor** | Sim. Dores 3, 4 e 7 |
| **Na superfície** | A frase do topo em fundo neutro, com a cor só no selo de gravidade; os 4 indicadores do sujeito; "A porta barrou" como **os 3 maiores motivos em barras curtas** com o nome de negócio ("Senha e credencial · 29") e "mais 9 motivos"; no máximo 3 cartões "O que pede atenção", cada um começando pelo "por que importa" e terminando num botão (Suspender, Dar exceção, Abrir a ordem); a lista "Quem investigar" com 2 linhas por item e cor só no selo |
| **A um clique** | Os outros motivos, o código de cada regra, a linha do tempo tempo × pontuação, as evidências e os temas, "Mostrar os de risco baixo" |
| **Juntar** | Os casos num lugar só: a Investigação com o filtro "Graves de hoje", para onde o Painel aponta; o "por que" repetido vira o título do grupo ("Fora do normal do usuário: 4 pessoas"); o Monitor sai do caminho do usuário (fica para o suporte, se ainda servir; a decisão é do dono) |
| **Padrão do par** | O caso por soma com a linha do tempo (Splunk); a história primeiro (Defender); a combinação tóxica no lugar do achado solto, com o resto como dívida de postura agrupada ([Wiz](https://wiz.io/blog/the-anatomy-of-a-toxic-combination-of-risk); [Wiz Posture Issues](https://www.wiz.io/it-it/blog/introducing-posture-issues-transform-security-findings-into-actionable-outcomes)) [Fornecedor] |
| **O que a SAP já tem** | O Security Audit Log (e o app Fiori "Display Security Audit Log", F4204A), o Read Access Log e o STAD já gravam o que o Raio-X lê ([SAP Press](https://blog.sap-press.com/why-you-need-to-use-logs-to-secure-your-sap-s4hana-system); [SAP Community, F4204A](https://groups.community.sap.com:443/t5/technology-q-a/display-security-audit-log-app-f4204a-s4hana-public-cloud/qaq-p/13683370)) [Guia]; o HCM Audit Agent da SAP, no SuccessFactors, é o precedente da própria SAP para "perguntar à IA sobre o log" ([SAP](https://www.sap.com/products/technology-platform/hcm-audit-agent.html)) [Fornecedor] |
| **Tipo de correção** | Calibração (o "Alto" de quase todos; a P02); conteúdo (o parágrafo de motivos e o "por que importa" vêm do texto das regras); layout (cor, barras, juntar o Monitor) |

### 2.8 Central de Ação (ainda não existe)

Hoje "o que eu faço" está espalhado em botões soltos nos cartões ("Investigar", "Exceção", "Corrigir"). A Central junta isso numa lista só, que cada pessoa vê filtrada pelo que é dela, e alimenta as 3 ações do "Hoje" da Torre. Os pares mostram o desenho: a ordem padrão é **"Mais importante"** ([GitHub Docs, Dependabot](https://docs.github.com/en/code-security/dependabot/dependabot-alerts/viewing-and-updating-dependabot-alerts)) [Guia]; os status são poucos e incluem "Risk accepted" e "Resolved through alternate mitigation", com o "Completed" confirmado pelos dados ([Microsoft Learn, Secure Score](https://learn.microsoft.com/en-us/defender-xdr/microsoft-secure-score-improvement-actions)) [Guia]; o botão principal é a **correção pronta** dentro do item, dá para atribuir a um agente, e o merge fecha o alerta sozinho, com as correções agrupadas por ecossistema ([GitHub Docs, security updates](https://docs.github.com/en/code-security/concepts/supply-chain-security/dependabot-security-updates)) [Guia].

| | |
|---|---|
| **Na superfície** | A lista "pede você", ordenada pelo ganho, com a razão numa linha ("sobe 6 pontos, esforço baixo"); cada item com a correção pronta como botão ("Gerar a correção", "Atribuir ao agente"); itens agrupados ("uma ação para os 12 usuários com SAP_ALL", não 12) |
| **Estados** | A fazer, Planejada, Risco aceito (com motivo e data de fim; vira evidência no Cofre), Resolvida por outro meio, Concluída (só pelo motor) |
| **A um clique** | O painel do item: o que é, quem afeta, o passo a passo e o "Gerir em" que leva à tela que corrige, como o flyout do Secure Score |
| **O que a SAP já tem** | O estudo interno [Central de Ação por dentro](apps/CENTRAL_DE_ACAO.md) avalia reaproveitar o workflow, o My Inbox, o Task Center, as notificações e o e-mail do SAP em vez de criar caixa nova |
| **Tipo de correção** | Processo e layout |

### 2.9 Escudo LGPD (ainda não existe)

A privacidade se mostra bem como **uma avaliação por norma**, a partir de um modelo, com as ações de melhoria que sobem a nota, e a nota só sobe depois que a ação é testada, de preferência sozinha; o teste automático vem ligado para clientes novos no Compliance Manager ([Microsoft Learn, improvement actions](https://learn.microsoft.com/purview/compliance-manager-improvement-actions)) [Guia]. A OneTrust mostra em cada registro o **risco residual** depois dos controles ([OneTrust](https://onetrust.com/products/assessment-automation/)) [Fornecedor], que responde a pergunta do DPO ("e depois do guardrail, o que sobra?") sem tela nova.

| | |
|---|---|
| **Na superfície** | A avaliação "LGPD" com a nota e as ações (a mesma lista da Central de Ação, filtrada por LGPD), cada uma marcada "testada pelo motor" ou "depende de prova manual"; o dado pessoal real fora de PRD como uma das ações |
| **A um clique** | O risco antes e o residual por objeto SAP com dado pessoal; a lei por ambiente, artigo por artigo, como o mapa já prevê ([o mapa](ROADMAP.md)) |
| **O que a SAP já tem** | O Read Access Log (quem leu dado sensível) ([SAP user group](https://assets.dm.ux.sap.com/webinars/sap-user-groups-k4u/pdfs/210415_sap_solutions_for_cyber_security_and_data_protection.pdf)) [Guia]; no HANA Cloud, o mascaramento dinâmico e a anonimização ([SAP user group](https://assets.dm.ux.sap.com/webinars/sap-user-groups-k4u/pdfs/230615_sap_security_june_examine_the_security_perspectives_of_hana_cloud.pdf)) [Guia]; no CPI, o nível Trace grava o conteúdo da mensagem, e um iFlow em Trace em produção expõe dado pessoal a quem monitora ([KBA 2582913, prévia](https://userapps.support.sap.com/sap/support/knowledge/en/2582913)) [Guia; a exposição é Inferência] |
| **Tipo de correção** | Novo app; nasce na régua |

### 2.10 Cofre de Evidências (ainda não existe)

A tela do auditor é uma **lista de pedidos** com a evidência já anexada a cada um, poucos estados e a pré-visualização "ver como o auditor". O Drata puxa sozinho as evidências do período e entrega o pacote como retrato num momento ([Drata Help, Audit Hub](https://help.drata.com/en/articles/15266741-what-auditors-can-see-in-audit-hub-new-experience)) [Guia]; a Vanta deixa o cliente ver exatamente o que o auditor verá ([Vanta Help](https://help.vanta.com/en/articles/11345983-how-to-view-vanta-as-an-auditor)) [Guia]; e o próprio Drata alerta que um controle pode parecer pronto só por estar ligado a uma política ([Drata Help](https://help.drata.com/en/articles/12020733-pre-audit-checklist-how-to-prepare-for-your-audit-with-drata)) [Guia].

| | |
|---|---|
| **Na superfície (3 blocos)** | O período; cada IA com o dono, o que pôde, o que fez, as regras que valeram e as exceções com a data de fim; o cartão "o que não enxergamos daqui"; o pacote em um clique |
| **Estados** | Pronta (só com a prova gerada pelo motor), Sinalizada, Pedido novo |
| **Para o gerente** | O botão "Ver como o auditor" |
| **O que a SAP já tem** | O SAL no S/4; o audit log do CPI (30 dias) e o do BTP (90 dias por padrão); o AUDIT_LOG do HANA ([SAP Press, CPI](https://blog.sap-press.com/what-are-access-logs-in-sap-cloud-platform-integration); [KBA 3430822, prévia](https://userapps.support.sap.com/sap/support/knowledge/en/3430822); [SAP Learning, HANA](https://learning.sap.com/learning-journeys/provision-and-administer-databases-in-sap-hana-cloud/auditing-in-sap-hana-cloud_a6522675-08c8-45ac-801d-a2f7afe00550)) [Guia]. O registro do produto já é protegido pelo log de tabela do SAP ([a decisão](decisoes/2026-11-25-o-registro-do-produto-e-protegido-pelo-log-de-tabela-do-sap.md)) |
| **Tipo de correção** | Novo app; nasce na régua |

A retenção curta das fontes é o argumento do Cofre: o AI Act pede ao deployer guardar por **no mínimo seis meses** os logs sob o controle dele ([AI Act Service Desk, art. 26](https://ai-act-service-desk.ec.europa.eu/en/ai-act/article-26)) [Guia], e o CPI apaga o seu em 30 dias e o BTP em 90 por padrão. **A foto diária guardada pelo produto é o que torna os seis meses possíveis** sem mudar a configuração do SAP [Inferência].

### 2.11 Cyber Security (ainda não existe)

Os três fornecedores de segurança SAP vendem a mesma coisa no topo: **a lista das notas de segurança que valem para cada sistema**, com a prioridade, e **a validação de que o patch entrou mesmo**, inclusive os passos manuais ([Help Net Security, Onapsis](https://www.helpnetsecurity.com/2025/09/25/onapsis-platform-enhancements/); [Avantra](https://www.avantra.com/platform/patching-security/)) [Fornecedor]. A Avantra liga mais de 140 checagens quando a credencial é cadastrada e preenche o histórico para trás ([Avantra](https://www.avantra.com/platform/secops/)) [Fornecedor]: é o "padrão ligado" aplicado ao SAP. O que só o nosso produto faz é o cruzamento com a IA (a nota explorada de verdade no caminho de uma IA, o ataque que chega como IA), como as dores já concluíram ([as dores](DORES_E_RESPOSTA_MINIMA.md)).

| | |
|---|---|
| **Na superfície** | "N notas críticas valem para M sistemas", o próximo Patch Day, a nota que está no caminho de uma IA como uma das ações da Central; a postura por área com faixas com nome |
| **Estados da nota** | Aplicada e validada, Aplicada sem validação, Falta, Não se aplica |
| **O que a SAP já tem** | O EarlyWatch (o cartão Security Status, atrás de autorização especial de S-user) e o System Recommendations ([SAP Support, EWA](https://support.sap.com/ewa)) [Guia]; o CSA do Cloud ALM, que a SAP mira como substituto do ConfigVal até o fim de 2026 ([SAP user group](https://assets.dm.ux.sap.com/sap-user-groups/pdfs/250320_future_next_steps_sap_cloud_alm_security.pdf), roteiro, não entrega) [Fornecedor]. O produto **consome** o resultado do CSA pela API do Cloud ALM quando o cliente o tem, em vez de refazer as checagens [Inferência] |
| **Tipo de correção** | Novo app; nasce na régua |

---

## 3. O processo

### Um ciclo para todas as normas

As cinco referências (ISO/IEC 42001, NIST AI RMF, AI Act do lado do deployer, OWASP para agentes, a orientação dos Five Eyes) convergem para **o mesmo ciclo curto**: inventariar com dono, classificar o risco, dar acesso mínimo com supervisão humana definida, monitorar com log retido, tratar o incidente, revisar periodicamente e aposentar ([o processo](../.local/pesquisa/research_notes/Como%20deve%20ser%20o%20produto/o_processo.md)). A ISO acrescenta só a casca de gestão (escopo, política, papéis, objetivos, auditoria interna, análise crítica, ação corretiva), e pede, como informação documentada, os resultados de monitoramento (9.1) e as não conformidades com a ação corretiva (10.2), não volume de papel ([Bastion](https://bastion.tech/learn/iso42001/requirements)) [Guia, secundário]. O NIST diz que o Playbook "não é checklist nem conjunto de passos a seguir por inteiro" ([NIST AI RMF Playbook](https://airc.nist.gov/airmf-resources/playbook)) [Guia]. O AI Act pede ao deployer a supervisão atribuída a pessoas competentes, o monitoramento com a suspensão quando há risco e os logs por seis meses ([art. 26](https://ai-act-service-desk.ec.europa.eu/en/ai-act/article-26)) [Guia], e as obrigações de alto risco do Anexo III foram adiadas para **02/12/2027** pelo Digital Omnibus ([Orrick](https://www.orrick.com/en/Insights/2026/07/EU-AI-Act-Update-Digital-Omnibus-Finalizes-8-Compliance-Changes)) [Guia, escritório]. No Brasil, a IA virou eixo prioritário das **75 fiscalizações da ANPD em 2026 e 2027** ([Teletime](https://teletime.com.br/23/01/2026/anpd-define-75-fiscalizacoes-para-bienio-2026-2027-confira-prioridades/)), e a revisão de decisões automatizadas do art. 20 da LGPD está em regulamentação, com a revisão humana destacada para o alto risco ([Convergência Digital](https://convergenciadigital.com.br/governo/anpd-avanca-na-regulacao-de-decisoes-automatizadas-por-ia/)).

Por isso o produto tem **um ciclo só, e cada norma é um filtro sobre ele**, não um processo a mais: a mesma evidência atende à ISO, ao AI Act e à LGPD [Inferência sustentada pelas fontes]. O processo mínimo que ainda satisfaz o auditor fica assim [Inferência]:

| Quando | O que acontece | Quem faz |
|---|---|---|
| **Uma vez** (na implantação) | Cinco documentos curtos, de modelo: o escopo (quais sistemas SAP), a política de IA, os papéis, os critérios de risco em 3 níveis e a Declaração de Aplicabilidade já preenchida com o que o produto cobre | O produto rascunha; o gerente aprova |
| **Contínuo** | Inventário descoberto, ficha com dono sugerido, classificação por regra fixa, checagens contínuas (acesso, uso, log ligado, dono ativo), log retido por pelo menos 6 meses, achados com estado | O produto, sozinho |
| **Por evento** | IA nova de alto risco: avaliação de impacto curta, já preenchida, e o aceite do dono, mais o DPO se houver dado pessoal. Incidente: suspender, decidir, registrar, comunicar quando exigido | O dono, o DPO, o gerente |
| **Periódico** | Revisão trimestral **por exceção** (só o que mudou); auditoria interna e análise crítica da direção, uma vez por ano, com o pacote gerado pelo produto | O gerente, a direção, o auditor |

### O ciclo de vida, mapeado nos apps

| Passo | Automático por padrão | O humano decide | App |
|---|---|---|---|
| Descobrir | Varrer usuários técnicos, RFC e OData, chaves de serviço, chamadas de modelo; ler o Agent Hub quando houver | — | IA & Agentes |
| Registrar com dono | A ficha nasce sozinha, com o dono sugerido (quem criou ou pediu) | O dono aceita, em um clique | IA & Agentes, Central de Ação |
| Classificar o risco | Regra fixa: lê ou escreve? dado pessoal? financeiro? | Só confirma se cair em alto risco | IA & Agentes |
| Acesso mínimo | Proposta de perfil a partir do uso observado ("pode contra fez"); começa observando | Aprova o perfil se a IA escreve em dado sensível | IA & Agentes, Guardrails |
| Controlar | O pacote essencial barra desde o primeiro dia; o resto observa e mostra "teria barrado" | Passar a barrar; dar uma exceção com data de fim | Guardrails |
| Monitorar | Contínuo, com a foto diária e o log retido | — | Raio-X, Torre |
| Detectar e triar o achado | Pontos somados por sujeito; o caso abre no limiar; só a combinação perigosa avisa na hora | Só o alto | Raio-X |
| Agir | A correção pronta, em simulação primeiro quando cabe | Um clique de aceite, ou o risco aceito com data de fim | Central de Ação |
| Provar | A checagem volta a passar e grava a evidência; o humano não anexa print | — | Cofre de Evidências |
| Incidente | Detectar, suspender pela regra, juntar a evidência | Reativar, corrigir, comunicar à ANPD ou ao titular | Raio-X, Escudo LGPD, Central de Ação |
| Revisar | A campanha nasce pré-respondida quando nada mudou | Só as exceções (uso novo, acesso não usado, dono que saiu) | Central de Ação |
| Aposentar | Gatilho por inatividade ou dono desligado; revogar e arquivar | Confirmar | IA & Agentes |

Esse desenho segue os produtos que transformaram o ciclo num processo leve: a Vanta testa 24 horas por dia e gera evidência quando o teste passa ([Vanta Help](https://help.vanta.com/en/articles/11346110-maximizing-your-vanta-roi-with-integrations)) [Guia]; o Purview DSPM for AI traz a política de um clique em simulação ([Microsoft Learn](https://learn.microsoft.com/en-us/purview/dspm-for-ai)) [Guia]; a Credo AI manda o baixo risco para um trilho leve ([Credo AI](https://www.credo.ai/blog/what-are-ai-use-cases-and-4-reasons-why-you-need-an-ai-registry-now)) [Fornecedor]; na ServiceNow, os playbooks coordenam, mas "não aprovam" ([ServiceNow Docs](https://www.servicenow.com/docs/r/governance-risk-compliance/ai-risk-management/ai-gov-lifecycle.html)) [Guia]; e o Agent Hub segura o agente "pendente" até passar na verificação e, ao aposentar, revoga a credencial e preserva o registro ([SAP Architecture Center](https://architecture.learning.sap.com/docs/ref-arch/jfhsd9)) [Fornecedor]. A classificação autoritativa de risco é uma regra fixa, não um modelo de IA, para não ser manipulada pelo mesmo conteúdo que ela avalia ([AWS Well-Architected](https://docs.aws.amazon.com/wellarchitected/latest/agentic-ai-lens/agentsec04-bp02.html)) [Guia]; a IA pode rascunhar o texto da avaliação, e quem decide é a regra e o humano.

### Quantos toques por mês

Nenhuma fonte dá esse número; o abaixo é **proposta de desenho, a validar com uso real** [Inferência]. Num ambiente bem gerido, com dezenas de IAs, o gerente de SAP toca o produto **6 a 10 vezes por mês**: 4 leituras do resumo semanal, 1 a 3 aprovações de IA nova ou de mudança de alto risco, 0 a 2 decisões de incidente ou achado alto, e a revisão trimestral por exceção. Acima disso, o processo tende ao carimbo que as pesquisas de revisão de acesso descrevem.

| Papel | Precisa de | Toque mínimo |
|---|---|---|
| Gerente de SAP | O "Hoje" e a fila do que decidir | O resumo semanal e as exceções |
| Basis | O que mudar no sistema, com o passo pronto | A ação de um clique ou o transporte que cair para ele |
| CISO | O alto risco, os incidentes e a tendência | Só os avisos de alto risco e a revisão trimestral |
| DPO | Onde há dado pessoal e decisão automatizada | Confirmar a avaliação de impacto dos casos com dado pessoal |
| Auditor | A evidência pronta, com data e quem decidiu | Nenhum toque de operação: lê o pacote |
| Dono da IA (a área de negócio) | Saber o que a sua IA faz | Aceitar o registro; responder a revisão só se algo mudou |

O produto mostra esse orçamento como métrica, "decisões pedidas a você neste mês", e acende um aviso quando passa de cerca de 10 ou quando a taxa de aprovação passa de cerca de 95% [Inferência]. A ISO não fixa a frequência das revisões, só "intervalos planejados" ([Bastion](https://bastion.tech/learn/iso42001/requirements)) [Guia, secundário], então o trimestral é escolha do cliente, com o padrão do produto.

### Os anti-padrões a evitar

| O anti-padrão | A evidência | Onde poderia entrar no produto | A defesa |
|---|---|---|---|
| **Questionário longo na entrada** | A Credo e a ServiceNow pré-preenchem ou fazem triagem ([Credo AI](https://www.credo.ai/blog/announcing-general-availability-of-govern-ai-assistant-gaia-credo-ais-ai-governance-agent)) [Fornecedor] | Conectar uma IA; a avaliação de impacto | A ficha nasce sozinha; o assistente pergunta só o que o SAP não sabe |
| **Campanha de revisão de todas as IAs** a cada trimestre | **41%** perdem prazos de revisão de acesso ([NHI Mgmt Group](https://nhimg.org/articles/access-review-deadlines-are-slipping-in-enterprise-identity-governance/)) [Fornecedor] | Central de Ação | Revisão por exceção, pré-respondida quando nada mudou |
| **Aprovação por ação da IA** | Gera fadiga e aprovação carimbada ([AWS Well-Architected](https://docs.aws.amazon.com/wellarchitected/latest/agentic-ai-lens/agentsec04-bp02.html)) [Guia] | Guardrails, Central de Ação | Um aprovador, só para o alto impacto, com a linha de impacto e sem "aprovar todos" |
| **Segundo aprovador** (quatro olhos) | Já decidido que não ([a decisão](decisoes/2026-11-25-menos-e-mais-sem-segundo-aprovador-e-sem-virar-um-novo-grc.md)) | Guardrails, Central de Ação | Um aprovador e o registro que prova |
| **Teatro**: política e matriz bonitas sem teste ligado ao sistema | A ISO pede resultado de monitoramento e ação corretiva ([Bastion](https://bastion.tech/learn/iso42001/requirements)) [Guia, secundário] | Escudo LGPD, Cofre | A evidência só fica "Pronta" pela prova do motor |
| **"Concluído" marcado à mão** | O Secure Score só aceita o confirmado pelos dados ([Microsoft Learn](https://learn.microsoft.com/en-us/defender-xdr/microsoft-secure-score-improvement-actions)) [Guia] | Central de Ação | O motor fecha o item quando a checagem volta a passar |
| **Um alerta por evento** | O aviso que se repete ensina a ignorar ([USENIX](https://www.usenix.org/conference/usenixsecurity13/technical-sessions/presentation/akhawe)) [Pesquisa] | Raio-X, Torre | Soma por sujeito; aviso na hora só para a combinação perigosa; o resto no resumo |
| **Contar o que não é da norma do cliente** | "16 testes precisam de atenção", e a maioria não era do SOC 2 ([G2, Vanta](https://www.g2.com/products/Vanta/reviews)) [Voz do usuário] | Torre, Escudo LGPD | Contar só o pacote e a norma que o cliente escolheu |

---

## 4. As visões simples do que a SAP já grava

A SAP já registra quase tudo o que o gerente precisa: quem fez o quê, quem pode o quê, o que está mal configurado, o que vai quebrar e o que a IA consome. O denominador comum de todas as fontes é o mesmo: **a retenção é curta** (o trace do CPI some em cerca de 1 hora, o MPL e o audit log do CPI em 30 dias, o audit log do BTP em 90 dias por padrão), **a leitura exige papel técnico** (AuditLog.Read, AUDIT READ, a autorização especial do S-user para o EWA Security, o Subaccount Viewer), **a saída é código técnico** (o ID de mensagem do SAL, o alias do keystore) e **cada camada tem a sua tela** ([o que a SAP já tem](../.local/pesquisa/research_notes/Como%20deve%20ser%20o%20produto/o_que_a_sap_ja_tem.md)). O produto entrega valor ao **guardar a foto diária, traduzir e juntar as camadas**, sem mudar o SAP [Inferência]. Cada visão abaixo mostra **uma frase, um número com a tendência (da foto diária) e a lista curta das exceções com o nome escrito**, nunca o código técnico do SAP; é só leitura.

| # | A pergunta do gerente | Camada | A fonte que o SAP já tem | Como o produto lê | Facilidade | O app que mostra |
|---|---|---|---|---|---|---|
| 1 | Produção está aberta a mudança agora? Desde quando, e quem abriu? | S/4 | SCC4/T000, SE06, eventos do SAL [A verificar] | ABAP | Alta | Cyber Security (postura); Raio-X (linha do tempo da produção) |
| 2 | Quem pode fazer tudo em produção (SAP_ALL, debug com mudança, S_TABU_DIS amplo)? Subiu este mês? | S/4 | SUIM, documentos de mudança de usuário [A verificar] | ABAP, com a foto diária | Alta | Cyber Security; IA & Agentes para os usuários das IAs |
| 3 | Algum usuário de emergência ou padrão (SAP*, DDIC, firefighter) foi usado? | S/4 | Security Audit Log ([SAP Press](https://blog.sap-press.com/why-you-need-to-use-logs-to-secure-your-sap-s4hana-system)) | ABAP; no Public Cloud, a SAL API ([SAP blog](https://blogs.sap.com/2021/08/17/the-sal-api-for-sap-s-4hana-cloud-and-how-you-can-use-it/), 403 nesta pesquisa) | Média (depende do SAL ligado com os filtros certos) | Raio-X |
| 4 | Que destinos guardam a senha de um usuário com poder (o caminho para o movimento lateral)? | S/4 | SM59 (RFCDES) cruzado com o SUIM [A verificar] | ABAP | Alta | Cyber Security |
| 5 | O que entrou em produção sem passar pelo QAS, ou fora da janela? | S/4 | STMS, E070, E071 [A verificar] | ABAP | Alta | Raio-X (linha do tempo); Guardrails para o código da IA |
| 6 | Que notas de segurança críticas faltam? | S/4 | EarlyWatch Security e System Recommendations ([SAP Support](https://support.sap.com/ewa)) | Pelo SAP for Me ou pelo Cloud ALM; sem API aberta confirmada | Baixa | Cyber Security |
| 7 | O que o usuário técnico da IA executou de fato? | S/4 (IA) | STAD e SAL do usuário técnico [A verificar] | ABAP | Média | IA & Agentes (ficha, "pode contra fez"); Raio-X |
| 8 | Que integração vai parar nos próximos 30 dias por certificado vencido? | CPI | `/api/v1/KeystoreEntries` ([SAP blog](https://blogs.sap.com/t5/technology-blogs-by-sap/sap-cloud-integration-automated-notification-of-keystore-entries-reaching/ba-p/13349791); [KBA 2683479, prévia](https://userapps.support.sap.com/sap/support/knowledge/en/2683479)) | OData com a service key | Alta | Cyber Security; Central de Ação (a ação) |
| 9 | Algum iFlow de produção está em Trace ou Debug, expondo dado pessoal? | CPI | O nível de log do iFlow e o MPL ([SAP blog](https://blogs.sap.com/2017/06/22/cloud-integration-setting-the-log-level-for-message-processing/)) | OData com a service key | Alta | Escudo LGPD |
| 10 | Quem mudou, implantou ou trocou uma credencial no CPI de produção, antes de sumir em 30 dias? | CPI | O audit log do tenant ([SAP Press](https://blog.sap-press.com/what-are-access-logs-in-sap-cloud-platform-integration)) | A API do audit log (só um blog de 2017 a confirma) | Média | Raio-X; Cofre (a retenção) |
| 11 | Quem leu ou mudou uma tabela sensível no HANA, e há dado pessoal sem máscara? | HANA Cloud | AUDIT_LOG, AUDIT_POLICIES, as views de usuário e papel ([SAP Learning](https://learning.sap.com/learning-journeys/provision-and-administer-databases-in-sap-hana-cloud/auditing-in-sap-hana-cloud_a6522675-08c8-45ac-801d-a2f7afe00550)) | SQL com AUDIT READ | Média (depende de a política existir) | Escudo LGPD |
| 12 | Quem virou administrador, mudou o trust ou uma destination no BTP esta semana? | BTP | Audit Log Service ([KBA 3419922, prévia](https://userapps.support.sap.com/sap/support/knowledge/en/3419922); [SAP blog, CLI](https://blogs.sap.com/t5/technology-blogs-by-sap/sap-business-technology-platform-audit-logs-command-line-interface-cli-to/ba-p/13556631)) | Audit Log Retrieval API, com OAuth | Média | Raio-X; Cyber Security |
| 13 | Quanto a IA custou este mês, por subconta, por modelo e por IA? | BTP (IA) | Costs and Usage e a medição do AI Core ([SAP News](https://news.sap.com/2026/09/finance-challenge-managing-ai-token-spend/)) | A API de uso do BTP, não confirmada | Baixa a média | Torre; IA & Agentes ("o que cada IA gerou") |
| 14 | Que agentes e servidores MCP existem, e quais chamam o SAP? | BTP e CPI (IA) | AI Agent Hub, MCP Gateway, as destinations ([SAP Architecture Center](https://architecture.learning.sap.com/docs/ref-arch/jkg4j2)) | A API do LeanIX (paga) ou a dedução pelo SAL, STAD e destinations | Baixa | IA & Agentes |

A lista e a ordem são síntese desta pesquisa [Inferência]. As sete do S/4 podem ser construídas já, por ABAP; as do CPI pedem uma service key; a do HANA, SQL; e as do BTP, REST com um OAuth client. As de IA (7, 13 e 14) dependem de cruzar camadas, e são o diferencial. A prova de valor da visão 13 vem da própria SAP: no uso interno, o total gasto não mostrava que times e que agentes geravam o custo, e os controles (o teto de tokens, o roteamento de modelo, a racionalização de ferramentas) contiveram um risco "de três dígitos de milhões de dólares" ([SAP News, set/2026](https://news.sap.com/2026/09/finance-challenge-managing-ai-token-spend/)) [Fornecedor]. Os fatos técnicos marcados [A verificar] (o SUIM, a RFCDES, a T000, a E070, o STAD, a função de leitura do SAL) são padrão do ABAP, mas a página deles não foi aberta nesta pesquisa: conferir a documentação antes de publicar.

---

## 5. A expansão: do S/4 ao SAP inteiro do cliente

A decisão do dono é que o lugar do produto é o SAP inteiro do cliente: começa no S/4 porque é onde temos o ambiente, e expande para o CPI, o HANA Cloud e tudo o que estiver na BTP ([a decisão](decisoes/2026-11-26-o-produto-governa-o-sap-inteiro-do-cliente-comeca-no-s-4-e-e.md)). A evidência sustenta a ordem **S/4 → CPI → BTP → HANA Cloud** pela facilidade de acesso, e o valor acompanha ([o que a SAP já tem](../.local/pesquisa/research_notes/Como%20deve%20ser%20o%20produto/o_que_a_sap_ja_tem.md)) [Inferência]. **A regra da expansão é acrescentar fontes, não telas**: cada camada nova entra nos oito apps que já existem, com um filtro "Onde" em "Adaptar filtros" e um selo da camada em cada item; o "Hoje" da Torre mistura as ações de todas as camadas, ordenadas pelo ganho; e o cartão "o que não enxergamos daqui" lista as camadas que o cliente ainda não ligou [Inferência].

| Passo | O que acrescenta (as visões) | O que pede ao cliente | Onde a SAP já tem produto: ler, não competir | Facilidade |
|---|---|---|---|---|
| **1. S/4** (agora) | 1 a 5 e 7: produção aberta, quem pode tudo, emergência, destinos com senha, transporte sem QAS, o que a IA executou | Uma ordem de transporte e um papel; o SAL ligado com os filtros certos (se estiver desligado, esse é o primeiro achado, com o passo para o Basis) | O SAL e o app F4204A; o CSA do Cloud ALM e o EarlyWatch, consumidos quando houver | Alta: as fontes são locais e permanentes, e o produto já roda em ABAP |
| **2. CPI** | 8, 9 e 10: o certificado que vai derrubar a integração, o iFlow em Trace em produção, quem mudou ou implantou | Uma service key de leitura do tenant, com o papel de monitoramento e o AuditLog.Read | O **MCP Gateway** da Integration Suite governa as ferramentas MCP que passam por ele, com autenticação, limite de taxa e rastreabilidade ([Developers SAP](https://developers.sap.com/tutorials/btp-integration-suite-mcp-gateway.md); [SAP](https://www.sap.com/norway/products/technology-platform/integration-suite/agentic-ai.html)): o produto lê o rastro dele, não o refaz | Alta: as APIs OData são públicas, e o Speed Up deste espaço já lê o MPL; a ponte é o SM59 do S/4, que já mostra os destinos para o CPI |
| **3. BTP** | 12, 13 e 14: quem virou administrador ou mudou o trust, o custo da IA, os agentes e os servidores MCP | Um OAuth client por subconta (cada subconta é independente), com o Subaccount Viewer | O **AI Agent Hub** (LeanIX) é o inventário de agentes, com o Agent Gateway aplicando a política em tempo de execução ([SAP Architecture Center](https://architecture.learning.sap.com/docs/ref-arch/jfhsd9)); o **CSA do Cloud ALM** recebe a configuração de segurança pré-validada dos serviços do BTP ([SAP user group](https://assets.dm.ux.sap.com/sap-user-groups/pdfs/250626_secure_configuration_for_your_sap_btp_services.pdf)); as recomendações de segurança do BTP têm índice para revisão ([SAP Learning](https://learning.sap.com/courses/architecting-security-for-sap-business-technology-platform/leveraging-sap-btp-security-recommendations)) [Guia] | Média: retenção de 90 dias e um cliente por subconta; aqui mora a maior parte do ângulo de IA e também a maior sobreposição com a SAP |
| **4. HANA Cloud** | 11: quem leu ou mudou tabela sensível, dado pessoal sem máscara | Um usuário técnico com AUDIT READ, onde o cliente tem o HANA Cloud | O assistente de política de auditoria, o mascaramento dinâmico e a anonimização do próprio HANA ([SAP user group](https://assets.dm.ux.sap.com/webinars/sap-user-groups-k4u/pdfs/230615_sap_security_june_examine_the_security_perspectives_of_hana_cloud.pdf)) [Guia] | Média: depende de a política de auditoria existir; o AUDIT_LOG pode vir vazio mesmo com ela ligada ([KBA 3757018, prévia](https://userapps.support.sap.com/sap/support/knowledge/en/3757018)) |

**Onde o produto não compete.** A SAP está ocupando o inventário de agentes (o AI Agent Hub), o gateway de MCP (a Integration Suite) e a configuração segura (o CSA do Cloud ALM). O produto **lê o que existe e responde ao gerente**; onde o cliente não tem esses produtos, oferece a resposta mínima a partir do SAL, do STAD e do SM59 [Inferência]. O espaço livre é o que acontece **dentro** do S/4 (o usuário técnico, a chamada RFC e OData, a autorização, o que mudou), que o Agent Hub não diz cobrir, e o que entra por fora do gateway da SAP. Duas coisas pedem cuidado: o recap do TechEd 2025 diz que o Agent Hub não executa nem orquestra agentes, só dá visibilidade e controle, e a arquitetura põe a aplicação da política no Agent Gateway ([SAP Community](https://community.sap.com/t5/technology-blog-posts-by-sap/recap-sap-teched-2025-discover-manage-and-control-all-your-ai-agents/ba-p/14268291); [SAP Architecture Center](https://architecture.learning.sap.com/docs/ref-arch/jfhsd9)) [Fornecedor]; e as fontes divergem no preço, com o LeanIX contando 5 agentes como 1 aplicação na cota do APM ([LeanIX](https://www.leanix.net/en/sap-ai-agent-hub-with-sap-leanix-application-portfolio-management)) [Fornecedor] e um analista relatando o Agent Hub sem custo extra na plataforma de IA da SAP ([as dores](DORES_E_RESPOSTA_MINIMA.md)). O MCP Gateway também tem crítica: um praticante diz que ele "só pega uma API e a expõe como um servidor MCP hospedado" ([Medium](https://medium.com/@mario.defelipe/sap-has-two-mcps-one-you-cant-use-one-you-shouldn-t-445ce6e409b9)) [Fornecedor, opinião única].

**A inversão possível.** Num cliente com muito BTP e IA (o Joule, o GenAI Hub), o custo da IA (visão 13) pode valer mais cedo que o CPI; a ordem pelo valor depende do cliente, a ordem pela facilidade não muda [Inferência]. O limite técnico é que a API para ler o Costs and Usage e a medição do AI Core por chamador não foi confirmada nesta pesquisa, o que pode empurrar a visão 13 para depois.

---

## 6. As 10 primeiras mudanças, em ordem

A ordem de fazer não é a ordem de impacto: **o conteúdo e a calibração vêm primeiro**, porque não dependem de tela nenhuma e, sem eles, o melhor layout ainda mostra texto técnico e uma lista de casos inflada. Cada mudança cita o princípio da [régua](UX_PRINCIPIOS.md) que ela cumpre. A complexidade vai como baixa, média ou alta.

| # | A mudança | Tipo | App | O valor fica onde | Princípio | Complexidade |
|---|---|---|---|---|---|---|
| 1 | **Duas frases por regra** no `ZAIG_REGRA` (a do usuário e a técnica, em campos separados, também no DESCREVER de cada classe de regra); a frase repetida das 19 regras L vira o subtítulo do grupo; a F01 sem a lista de códigos; a L06, a L11 e a L19 sem nomes técnicos na frase do usuário; os acentos da L19 | Conteúdo | Guardrails, e aparece no Raio-X e na Torre | A frase técnica inteira, no detalhe técnico | E8 | Baixa (é dado); média com o DESCREVER |
| 2 | **Calibrar a P02**: o usuário compartilhado vira um achado por IA, com a ação "dar a ela um usuário técnico", em vez de 3 pontos por chamada; os pontos e o limiar viram critério de aceite medido num dia de uso | Calibração | Raio-X (e o que aparece na Torre e em IA & Agentes) | O fato continua visível, um aviso por IA | E11 | Média |
| 3 | **O glossário de cinco palavras** (barrada, alerta, escondido, caso, pede você) e os nomes dos apps iguais aos do launchpad, no i18n, nos textos e no catálogo; os links do Monitor com os nomes novos | Conteúdo | Todos | Os mesmos números, com o mesmo nome | E7 | Baixa; precisa da decisão do dono |
| 4 | **Um mapa de cor e uma caixa do "por quê" neutra** em todo o produto (uma classe `.aigPorque` só): vermelho para "pede alguém", contagem neutra, barrada sem vermelho | Layout | Todos | Nenhum dado muda; muda o que salta aos olhos | E6 | Baixa |
| 5 | **Regras: o cartão de 4 coisas e o painel lateral**, com um jeito de gravar (na lista, só o interruptor; efeito, parâmetro e exceção no painel com "Gravar") | Layout | Guardrails | Por que existe, norma, como confere, parâmetros, exceções, quebras, histórico, modelos: no painel | E3, E16, E17 | Média |
| 6 | **Regras: pacotes e "Pedem atenção"**: agrupar pelo que protege, grupos recolhidos com a contagem, filtro inicial "Pedem atenção", o pacote mostrando só o desvio, o novo nascendo em observar com "teria barrado", os 6 indicadores viram 3 números com ícone e tendência que filtram, com o gráfico pequeno ao lado, o cartão com micrográfico e a cor de estado na borda, os modelos numa linha; Funções e Categorias num menu "Como o produto classifica" | Layout | Guardrails | Porta, log e por fora viram filtro; "Todas" a um clique; nenhum elemento rico sai | E1, E4, E9, E12, E18 | Média |
| 7 | **O Painel vira o "Hoje" da Torre**: sai a subfrase que repete os indicadores, entram até 3 ações com botão e a prova do período; os números com ícone e o gráfico por hora ficam e filtram; as IAs que pedem atenção em até 5 cartões com "ver todas", uma rolagem só; os casos vão para o Raio-X com o filtro "Graves de hoje"; o Monitor sai do caminho do usuário | Layout e processo | Torre de Controle, Raio-X | A lista inteira das IAs e os casos a um clique; o gráfico e os números ficam | E1, E2, E10, E12, E18 | Média (as ações dependem do motor) |
| 8 | **IA & Agentes: a operação na frente, a configuração atrás**: o aviso do usuário compartilhado uma vez, com "Corrigir as 6"; o cartão de 5 coisas; "pede você" primeiro; os 4 contadores que filtram; "Agentes do produto" na aba dele | Layout | IA & Agentes | O acesso, a validade e o uso na ficha, que já é boa; os assistentes como estão | E3, E10, E12 | Média |
| 9 | **O ciclo leve na Central de Ação**: os cinco estados da ação, "Concluída" só pelo motor, "Risco aceito" com motivo e data de fim, a correção pronta como botão, "decisões pedidas a você neste mês" com o aviso contra o carimbo, e o "Ver como o auditor" no Cofre | Processo | Central de Ação, Cofre de Evidências | Cada decisão vira evidência sem trabalho extra | E13, E14, E15 | Média a alta (apps novos) |
| 10 | **O primeiro passo do CPI**: as visões 8 e 9 (o certificado que vai derrubar a integração e o iFlow em Trace em produção), com a service key de leitura, entrando como ações na Central e com o filtro "Onde" | Expansão | Cyber Security, Escudo LGPD, Central de Ação | Duas perguntas que o gerente não consegue responder hoje, sem tela nova | E4, E9 | Média |

O primeiro cliente confirma a ordem com o teste de usuário da régua: as tarefas 1 (o "Hoje"), 2 (a regra que protege salário) e 4 (o usuário de pessoa) medem diretamente as mudanças 7, 5 e 6, e 8.

---

## 7. Riscos e lacunas

**Nenhum teste com usuário.** A ordem das mudanças e os princípios são heurísticos, com a pesquisa por trás, mas sem um gerente de SAP real fazendo uma tarefa; o produto ainda não tem uso real, e nenhuma fonte desta rodada ouviu gestores SAP no Brasil. O [protocolo de teste](UX_PRINCIPIOS.md#4-o-teste-com-usuário) existe para o piloto. Se a tarefa 3 (o assistente) também falhar, a premissa de copiar o padrão do assistente precisa ser revista.

**As medidas são preliminares.** Os números da revisora (46 botões, 39 cartões, 371 pontos, as notas de 0 a 10) vêm da versão 1.1 dela, usados como ela os mediu, sem nova conferência no S/4. As minhas contagens nos prints variam com os dados do dia. As notas 1,8 e 9,4 da régua são uma aplicação ilustrativa minha. Os **7 de 8 sujeitos em "Alto"** podem ser efeito do laboratório, com atacantes de prova; num cliente real a distribuição pode ser outra.

**Números de fornecedor.** O 171 para 17 da Wiz, os 35% a 63% de alertas ignorados, as faixas do CRIS da SecurityBridge, os 41% de prazos perdidos, os sinais de fadiga do portão e a adoção de funcionalidades da Pendo vêm de quem vende a solução e estão marcados [Fornecedor]. O "menos é mais" também tem contraponto sério: a meta-análise de 2010 achou efeito médio quase nulo do excesso de escolha ([Scheibehenne et al.](https://abcwest.cogs.indiana.edu/pmwiki/pdf/scheibehenne.options.2010.pdf)) [Pesquisa]; o argumento que fica é o custo de decidir sob incerteza.

**Páginas não lidas.** As páginas do SAP Design System recusaram a leitura direta (403), e o texto delas veio do resumo da busca. Também deram 403 a página do produto AI Agent Hub, o brief de compliance dos Joule Agents, o blog da SAL API do S/4 Cloud e a página do painel da SecurityBridge. A documentação de tela da Wiz e da Zenity fica atrás de login. Muitas KBAs da SAP só mostram a prévia. Não foram pesquisados o ILM, o Situation Handling, o Event Mesh, as access policies do CPI, as destinations e o Credential Store do BTP, o Alert Notification e os logs do IAS.

**APIs e fatos a confirmar.** A API do Costs and Usage do BTP e a medição do AI Core por chamador; o EWA Security por API; a API atual do audit log do CPI (só um blog de 2017); onde mora o rastro das chamadas no MCP Gateway; como o AI Agent Hub expõe o inventário por API; e os fatos técnicos padrão do ABAP marcados [A verificar] (SUIM, RFCDES, T000, E070, STAD, a leitura do SAL). Não foi validado no S/4 da RIEVO quais destas fontes estão ligadas (o SAL com os filtros, a retenção do STAD). O funcionamento no ECC, que o mapa mira, não foi provado.

**Decisões que ainda são do dono.** O glossário de cinco palavras; o agrupamento das 40 regras pelo que protegem (algumas cabem em dois grupos); o launchpad por papel; tirar o Monitor do caminho do usuário; os limites propostos na régua (o aceite de nota 8, o "Alto" como minoria, cerca de 1 aviso por semana, cerca de 10 decisões por mês, cerca de 95% de aprovação). Os toques por mês são proposta de desenho: nenhuma fonte dá esse número.

**O que não foi avaliado.** A Central de Agentes (nota 4 da revisora) não foi avaliada a fundo; a acessibilidade (leitor de tela, teclado) e o tema escuro também não. As datas do AI Act divergem um pouco entre os escritórios, e a situação do PL 2338 depois de junho de 2026 não foi encontrada.

---

## Histórico de versões

| Versão | Data | O que mudou |
|---|---|---|
| 1.0 | 26/11/2026 | O estudo: o veredito, tela por tela, o processo, as 14 visões, a expansão e as 10 primeiras mudanças |
| 1.1 | 26/11/2026 | A decisão "a tela continua rica": o Painel mantém os números com ícone e o gráfico; a lista de Regras mantém os cartões, com 3 números que filtram, o gráfico pequeno, o micrográfico e a cor de estado; a lista de IAs mantém os cartões em grupos, com a tabela como alternância |
| 1.2 | 26/11/2026 | O "pode contra fez" da lista de IAs fica por ferramenta nesta versão: a conferência no S/4 achou a `ZAIG_PERMIS.ALVOS` vazia; o por tabela é a pergunta 6 da aprovação das telas |
