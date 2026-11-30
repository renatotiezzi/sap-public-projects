# O estudo da intuição: ver e entender sem texto que explique

Versão 1.1 · 27/11/2026
Entregável: A008

> **O estudo profundo da Validação ([UX_ESTUDO_INTUICAO_PROFUNDO](UX_ESTUDO_INTUICAO_PROFUNDO.md)) aprofunda este, e vale sobre ele onde os dois divergem.** A versão 1.1 corrige aqui o que ele contestou: a lei de Hick, a lei de Jakob como base, o Linear como contraexemplo, o alcance do primeiro clique e a origem do SUS e do teste de 5 segundos (§9 do profundo).

O pedido do Renato, de 27/11 ([a decisão](decisoes/2026-11-27-intuitivo-e-ver-e-entender-sem-texto-que-explique.md)): "intuitivo é aquilo que você vê e já entende sem precisar de nada... isso é OURO". Este estudo responde três perguntas:
- quais apps se entendem só de olhar;
- por que se entendem;
- o que isso pede das nossas telas.

Dele sai a **régua candidata** (§5), que a Validação transforma na régua de intuição e usa para dar a nota aos apps ([INTUICAO_E_PRODUTO_DOS_APPS](../funcional/INTUICAO_E_PRODUTO_DOS_APPS.md)). Aqui não há nota de app: este estudo é a pesquisa, e a nota é da Validação.

As notas completas, com a fonte em cada linha, estão em `.local/pesquisa/research_notes/Intuição/`:
- `apps_que_se_entendem.md`: os 10 apps;
- `a_ciencia_da_intuicao.md`: os 9 temas;
- `o_fiori_e_o_texto.md`: as diretrizes da SAP.

Este documento é a síntese, e cada afirmação traz a fonte.

## 1. Em uma página

1. **Intuitivo quer dizer familiar, não autoexplicado.** Raskin mostrou que o "intuitivo" é o que se apoia no que a pessoa já sabe ([Raskin, CACM 1994](https://www.asktog.com/papers/raskinintuit.html)). O grupo IUUI define o uso intuitivo como a aplicação inconsciente de conhecimento prévio ([Naumann et al., 2007](https://dblp.org/rec/conf/hci/NaumannHIMKMH07)). Por isso, uma palavra nossa nunca é intuitiva: o usuário tem de aprendê-la.
2. **O texto que explica não é lido.** Lê-se no máximo 28% das palavras de uma página, e o mais provável é 20% ([Nielsen, 2008](https://www.nngroup.com/articles/how-little-do-users-read/)). 79% escaneiam ([Nielsen, 1997](https://www.nngroup.com/articles/how-users-read-on-the-web/)).
3. **Quando é lido, o texto que repete o que a tela mostra atrapalha.** É o efeito de redundância: a carga cognitiva extra interfere no entendimento ([Kalyuga, Chandler e Sweller, 1999](https://tecfa.unige.ch/tecfa/teaching/methodo/Kalyuga99.pdf)).
4. **A pista visual vence a instrução.** Telas com pistas fracas do que se clica custaram 22% mais tempo e 25% mais fixações do olhar ([NN/g, 2017](https://www.nngroup.com/articles/flat-ui-less-attention-cause-uncertainty/)).
5. **O primeiro clique decide.** Com o primeiro clique certo, 87% concluíram a tarefa; com o errado, 46% ([Bailey et al., 2009](https://measuringu.com/?p=193)). Esse número vale para sites de governo. Em sites comerciais, a diferença é menor: 78% contra 70% (a mesma fonte, pelo estudo profundo, §9).
6. **O limite: sem explicação não quer dizer sem rótulo.** O ícone com rótulo ganha do ícone sozinho na primeira vez ([Wiedenbeck, 1999](https://scilit.com/publications/69a8ee4f1d6cf726a650945daf8a929a)). O Fiori exige rótulo e não aceita a cor sozinha ([semantic colors](https://www.sap.com/design-system/fiori-design-web/v1-142/foundations/best-practices/ui-elements/how-to-use-semantic-colors)). O que conta contra é a frase que explica, não a palavra que nomeia.
7. **A própria SAP manda a explicação para fora da tela.** O tooltip não serve para explicar ([tooltips](https://www.sap.com/design-system/fiori-design-web/v1-154/foundations/best-practices/ui-elements/using-tooltips)). A ajuda contextual (o SAP Companion) não deve ser "muleta" de app mal desenhado ([Web Assistant](https://www.sap.com/design-system/fiori-design-web/v1-148/foundations/writing-and-wording/web-assistant)).

**A consequência para nós:** a tela rica continua ([UX_PRINCIPIOS](UX_PRINCIPIOS.md), E18). O que muda é o que ocupa o lugar do texto: o número com comparação, a cor com uma palavra, o caminho desenhado e a fila com a ação no item. A riqueza é visual, e a explicação some ou abre sob demanda.

## 2. Os apps que se entendem só de olhar

Os apps estudados foram:
- de consumo: Apple Wallet, Google Maps e Uber;
- B2B: Linear, Stripe Dashboard, Vercel e Datadog;
- segurança e governança: Wiz, CrowdStrike Falcon e Vanta.

O detalhe por app, com fonte, está em `apps_que_se_entendem.md`. Os gestos que se repetem entre os melhores:

| # | O gesto | Quem faz | A fonte |
|---|---|---|---|
| G1 | **Uma resposta grande primeiro**, o resto atrás | Wallet, Maps (o tempo de chegada), Stripe, Datadog, CrowdStrike (o CrowdScore) | [Datadog Query Value](https://docs.datadoghq.com/dashboards/widgets/query_value/), [Apple HIG Wallet](https://developer.apple.com/design/human-interface-guidelines/wallet) |
| G2 | **A cor só para o estado**, sobre uma base cinza | Linear, Stripe, Vercel, Datadog, Maps | [Linear, o redesenho](https://linear.app/now/behind-the-latest-design-refresh) |
| G3 | **Uma escala verde, amarelo e vermelho com o mesmo sentido em todo o produto** | Maps (o trânsito), Datadog, Linear (On track, At risk, Off track), CrowdStrike | notas, §síntese |
| G4 | **Poucos estados, cada um com nome, ícone e cor** | Vercel (o ponto de status), Wallet, Datadog, Stripe | [Stripe, communicating state](https://docs.stripe.com/stripe-apps/patterns/communicating-state.md) |
| G5 | **Todo número com comparação**: o período anterior, a linha pequena, "de N", e se subir é bom ou ruim | Stripe, Datadog, Vanta, Maps | [Stripe, chart layout](https://docs.stripe.com/stripe-apps/patterns/chart-layout.md) |
| G6 | **Ao vivo, e com a hora da última leitura à vista** | Uber, Wallet, Vanta ("atualizado há 3 min"), CrowdStrike | notas, §Vanta e §Uber |
| G7 | **A lista é uma fila do que fazer, não um inventário**: o mais urgente primeiro, e milhares de achados viram dezenas de casos | Vanta, Wiz, CrowdStrike, Stripe | notas, §Wiz e §Vanta |
| G8 | **A relação é desenhada, não explicada**: o caminho da origem ao ativo crítico, com o detalhe num painel lateral | Wiz, CrowdStrike | notas, §Wiz |
| G9 | **Uma ação principal, num lugar fixo**, com o verbo que responde ao estado | Uber ("Where to?"), Stripe ("Add customer"), Linear | [Stripe, empty state](https://docs.stripe.com/stripe-apps/patterns/empty-state.md) |
| G10 | **O vazio diz por quê e o próximo passo**, e é diferente do erro e do "carregando" | Stripe, Wallet. O Linear, que este estudo dava como contraexemplo, pré-popula dados de demonstração ([Candu](https://www.candu.ai/blog/linear-onboarding-teardown)) | [Stripe, empty state](https://docs.stripe.com/stripe-apps/patterns/empty-state.md) |
| G11 | **Interromper só pelo que é crítico** | Wallet (a tela de bloqueio), Uber e Maps (Live Activities), Stripe | notas, §Wallet |
| G12 | **O limite de texto escrito como regra** | Stripe (o toast com menos de 4 palavras, a descrição com menos de 14), Wallet ("keep text brief") | [Stripe, communicating state](https://docs.stripe.com/stripe-apps/patterns/communicating-state.md), [Apple HIG Wallet](https://developer.apple.com/design/human-interface-guidelines/wallet) |

**O contraponto:** usuários do Wiz acham o volume de informação esmagador. O que torna o grafo entendível é a fila priorizada ao lado dele, não o grafo sozinho (notas, §Wiz). Desenhar a relação ajuda; desenhar tudo, não.

## 3. Por que se entendem

1. **O signifier no lugar do texto.** Norman separa a affordance (o que a coisa permite) do signifier (o sinal que mostra onde agir). Quando o signifier é bom, a instrução é desnecessária ([Norman, 2013](https://jnd.org/affordances-and-design/)). Na tela, o botão com cara de botão e o item da lista com cara de clicável fazem isso ([NN/g, clickable elements](https://www.nngroup.com/articles/clickable-elements/)).
2. **Reconhecer, não lembrar.** As heurísticas da NN/g pedem reconhecer em vez de lembrar, seguir o padrão e falar a língua do usuário, e dizem que a ajuda ideal é a que não é necessária (notas, §2).
3. **"Don't make me think."** Krug: a tela deve ser autoevidente, e quando não dá, autoexplicativa. Instrução ninguém lê, e o objetivo é eliminá-la ([Krug](https://sive.rs/book/DontMakeMeThink)).
4. **A carga cognitiva.** Ler o texto que repete o gráfico custa carga sem informação: é o efeito de redundância (§1.3), que vale para quem controla o próprio ritmo, como o gestor diante do painel ([Adesope e Nesbit](https://rex.libraries.wsu.edu/esploro/outputs/journalArticle/Verbal-Redundancy-in-Multimedia-Learning-Environments/99900601157101842)). A versão 1.0 citava a lei de Hick ("cada opção a mais custa tempo de decisão"). O estudo profundo mostra que ela não sustenta o "menos é melhor" nas interfaces ([Liu et al., 2020](https://researchportal.ip-paris.fr/en/publications/how-relevant-is-hicks-law-for-hci/)): o custo está na leitura, não no número de opções.
5. **A divulgação progressiva.** O essencial fica na tela, e o raro ou o avançado, a um clique ([NN/g](https://www.nngroup.com/articles/progressive-disclosure/)).
6. **O padrão vem antes da invenção.** O que se conhece se usa sem pensar: a familiaridade com recursos parecidos é o melhor preditor medido do uso intuitivo, e a aparência do controle (a forma, o tamanho e o rótulo) é o que mais pesa ([Blackler, Popovic e Mahar, 2010](https://eprints.qut.edu.au/32274/)). Para nós, o conhecido é o Fiori, o termo do SAP e o do negócio. Cada palavra nossa é uma invenção que se paga com aprendizado (§1.1). A lei de Jakob ([Laws of UX](https://lawsofux.com/jakobs-law/)), que a versão 1.0 usava como base, diz o mesmo, mas é opinião de especialista.
7. **O teste dos 5 segundos e o do primeiro clique.** Em 5 segundos a pessoa diz do que a tela trata e o que fazer. O primeiro clique certo prevê o sucesso (§1.5). São as duas medidas mais baratas de intuição, e cabem num print.
8. **O tour e o coach mark são pulados e esquecidos.** A NN/g recomenda a ajuda chamada pelo contexto, curta e junto do elemento, em vez do tutorial no começo ([NN/g, onboarding](https://www.nngroup.com/articles/onboarding-tutorials/)). Um dado de quem vende tour: 72% concluem o tour de 3 passos e 16% o de 7 ou mais ([Chameleon](https://www.chameleon.io/blog/mastering-product-tours); fonte interessada).
9. **O limite: a ajuda serve ao novato e pesa no experiente.** É a reversão de expertise ([Kalyuga et al., 2003](https://unsworks.unsw.edu.au/entities/publication/2222917b-75b2-411f-b259-8a79dff5a22f/full)). Uma frase de ajuda fixa pesa para sempre no gestor que abre o app todo dia. Ajuda, quando houver, abre sob demanda.

## 4. O Fiori: onde ajuda e onde puxa contra

| O que o Fiori dá para a intuição | O que puxa para mais texto | O controle UI5 |
|---|---|---|
| O número grande com cor, seta, meta e desvio ([analytical card](https://www.sap.com/design-system/fiori-design-web/v1-148/ui-elements/analytical-card/usage)) | O cabeçalho KPI pede subtítulo, ordenação, meta e desvio (é dado, não instrução) | `sap.f.cards.NumericHeader` ([API](https://ui5.sap.com/#/api/sap.f.cards.NumericHeader)) |
| O status com cor e uma palavra ([object display](https://www.sap.com/design-system/fiori-design-web/v1-148/ui-elements/object-display-elements/usage)) | A cor nunca vem sozinha: a acessibilidade pede o texto | `ObjectStatus` |
| O estado vazio ilustrado, com a ação ([illustrated message](https://www.sap.com/design-system/fiori-design-web/v1-148/ui-elements/illustrated-message/usage), [empty states](https://www.sap.com/design-system/fiori-design-web/v1-148/foundations/best-practices/global-patterns/designing-for-empty-states)) | Pede título e descrição, até 3 frases | `IllustratedMessage` |
| O limiar escrito no título do tile, não numa nota ([tile](https://www.sap.com/design-system/fiori-design-web/v1-148/ui-elements/tile/usage)) | O subtítulo do tile não serve para explicar | `GenericTile` |
| A explicação fora da tela: o tooltip não explica ([tooltips](https://www.sap.com/design-system/fiori-design-web/v1-154/foundations/best-practices/ui-elements/using-tooltips)), e o Companion não é muleta ([Web Assistant](https://www.sap.com/design-system/fiori-design-web/v1-148/foundations/writing-and-wording/web-assistant)) | Ligar o Companion com conteúdo nosso no S/4 pede o SAP Enable Now. A licença no S/4 da RIEVO não está confirmada | o "Help" do launchpad |
| A IA explicada em camadas: só o aviso é fixo, e o porquê abre sob demanda ([explainable AI](https://www.sap.com/design-system/fiori-design-web/v1-148/foundations/ai-and-joule-design/guidelines/explainable-ai-building-explanations)) | O aviso de IA é obrigatório onde a IA contribuiu | `MessageStrip` ou o selo de IA |
| A SAP Design diz que a carga mental importa mais que os cliques, e que mais painéis não é a resposta ([SAP Design, 2025](https://www.sap.com/design/stories-resources/rethinking-ux-for-the-age-of-intelligent-software)) | A object page longa e o Fiori elements genérico ([crítica da comunidade](https://community.sap.com/t5/technology-blog-posts-by-members/is-fiori-a-growing-flower-or-wilting-weed/ba-p/13180890)) | freestyle, como já fazemos |

**A leitura:** o Fiori é aliado da intuição. O texto que ele exige (o rótulo, o status, o título do vazio) é curto e nomeia, não explica, e por isso não conta contra na régua (§5, I1).

## 5. A régua candidata (para a Validação)

Nove critérios, cada um medível num print, com 0, 1 ou 2 pontos. O print é o da primeira tela, sem rolar e sem clicar, salvo onde o critério diz outra coisa. A Validação decide os pesos, os limiares e como a régua convive com a C0 a C17 (por exemplo, a E7, "O glossário de cinco palavras", e a I2 medem perto).

| # | O critério | Como se mede no print | 2 | 1 | 0 | A base |
|---|---|---|---|---|---|---|
| I1 | **Nenhuma frase que explica** | Contar as palavras das frases que dizem para que serve a tela ou um bloco ("Cada cartão é…", "Do mais recente para…"). O rótulo, o título, o status, o número e o dado não contam | 0 palavras | até 15 | mais de 15 | §1.2, §1.3, G12 |
| I2 | **Nenhuma palavra nossa para aprender** | Contar os termos que não são do SAP nem do negócio e que o usuário precisa aprender para ler a tela (porta, chamada, achado, IA-dia…). O termo do SAP que o usuário já usa conta como familiar | até 1 | 2 a 3 | 4 ou mais | §1.1, §3.6 (Blackler e o IUUI) |
| I3 | **A resposta em 5 segundos** | A pergunta da tela tem resposta numa frase curta ou num número grande, no topo. Teste: quem nunca viu diz em 5 segundos se está bem ou não | sim, e com o estado | resposta sem o estado | não há | G1, §3.7 |
| I4 | **A ação principal no primeiro clique** | Há uma ação principal, num lugar fixo, com um verbo que responde ao estado | uma, à vista | mais de uma competindo | nenhuma à vista | G9, §1.5 |
| I5 | **A cor diz o estado, com uma palavra e numa escala só** | Toda cor de estado vem com uma ou duas palavras, e a mesma cor quer dizer o mesmo nas quatro telas, sem legenda | sim | com legenda ou com cor de enfeite | a cor sem nome, ou com dois sentidos | G2, G3, G4, §1.6 |
| I6 | **Todo número tem comparação** | Cada número traz a tendência, a meta, o "de N" ou o período anterior | todos | metade ou mais | menos da metade | G5, Fiori NumericHeader |
| I7 | **A próxima ação onde o olho para** | A lista é uma fila (o mais urgente primeiro), e a ação está no item, não num menu longe | sim | fila sem ação no item | inventário sem ordem | G7, G9 |
| I8 | **A relação é desenhada, não descrita** | Onde a tela mostra quem chegou a quê, o caminho é um desenho (nós e setas), não uma frase | desenho | frase curta com o caminho | parágrafo | G8 |
| I9 | **O vazio, o erro e a última leitura** | O vazio diz o próximo passo; o erro diz "não consegui ler", nunca zero; a hora da última leitura está à vista. É conferido com o serviço desligado e num cliente sem dado | os três | dois | um ou nenhum | G6, G10, P6 da aprovação |

**O que não entra na régua:**
- **O tamanho da tela.** A tela rica continua (E18).
- **O número de cliques.** A SAP Design diz que a carga mental importa mais (§4).
- **O SUS.** Ele não diagnostica a tela. Por usuário, a satisfação pós-teste explica pouco do desempenho (r ≈ 0,24). Agregado por produto, ele acompanha bem (r = 0,9), e por isso serve para comparar versões ([Sauro e Lewis, 2009](https://measuringu.com/wp-content/uploads/2015/01/2009_CorrelationsAmongPrototypicalUsabilityMetrics_EvidenceForTheConstructOfUsability.pdf)).

**Para o piloto com usuários,** o estudo recomenda:
- o teste dos 5 segundos;
- o primeiro clique numa tarefa;
- o QUESI ao fim da sessão (14 itens, 5 subescalas, [Naumann e Hurtienne](https://dblp.org/rec/conf/hci/NaumannHIMKMH07)).

## 6. A hipótese da Validação, contra o estudo

A leitura da Validação ([INTUICAO_E_PRODUTO_DOS_APPS](../funcional/INTUICAO_E_PRODUTO_DOS_APPS.md) 1.0) entra aqui como hipótese. O estudo confirma ou não o raciocínio; a nota fica com a Validação.

| A hipótese | O estudo | Por quê |
|---|---|---|
| O vocabulário próprio (cerca de 10 palavras) é o maior inimigo da intuição | **Confirma** | Intuitivo é familiar (§1.1). A lei de Jakob (§3.6). O critério I2 mede isso direto |
| O Raio-X é o que mais explica com texto (7 ou mais blocos) | **Confirma o raciocínio** | Não se lê (§1.2), e o texto que repete atrapalha (§1.3). O I1 conta essas palavras. O "Por que importa:" e o "Cada cartão é um tema…" contam contra; o título do bloco, não |
| A Torre é a mais intuitiva (a frase vermelha e o "Pedem você") | **Confirma o raciocínio** | São o G1 (a resposta grande) e o G7 (a fila com a ação). A linha "atualizados de hora em hora" é o G6, a hora da leitura: escrita como dado ("há 12 min"), ela informa e não conta contra |
| A IA & Agentes tem três faixas de aviso que competem | **Confirma** | O G11 pede interromper só pelo crítico, e o I5 pede uma escala só |
| O Guardrails, com "Na porta / No log / Por fora", são três conceitos nossos | **Confirma** | I2. O desenho do caminho (G8) poderia mostrar onde cada regra age, sem nome novo |

## 7. O que não achei

- Nenhum estudo citado é de painel corporativo SAP. A aplicação às nossas telas é inferência deste estudo.
- Algumas fontes não foram confirmadas:
  - o ano de origem do teste dos 5 segundos (o estudo profundo fechou: Perfetti, 2005, por fonte secundária);
  - a confiabilidade do QUESI (o PDF pede login);
  - a descrição visual oficial do grafo do Wiz;
  - uma análise independente da UX do CrowdStrike.
- As páginas de UX Writing (beta) e de IA do Fiori pedem login no SAP ID; o que vem delas foi lido só pelo trecho do buscador.
- Não contei palavras nas telas dos apps de referência: não as abri.

## Histórico de versões

| Versão | Data | O que mudou |
|---|---|---|
| 1.0 | 27/11/2026 | O primeiro estudo: os 12 gestos dos apps que se entendem só de olhar, os 9 porquês com fonte, o Fiori a favor e contra, a régua candidata I1 a I9 e a hipótese da Validação testada |
| 1.1 | 27/11/2026 | Corrigido pelo estudo profundo da Validação: a lei de Hick sai como base (§3.4), a familiaridade (Blackler, IUUI) substitui a lei de Jakob como base do I2 (§3.6), o Linear deixa de ser contraexemplo do vazio (G10), o primeiro clique ganha o alcance (§1.5), o SUS ganha a origem certa do r ≈ 0,24, e o teste de 5 segundos ganha o ano |
