# Familiaridade faz a tela se explicar sozinha

Entregável: A008

Versão 1.0 · 27/11/2026

Pesquisa de 27/11/2026 · aprofunda o estudo curto [UX_ESTUDO_INTUICAO](UX_ESTUDO_INTUICAO.md) 1.0 e testa a régua I1 a I9 de [INTUICAO_E_PRODUTO_DOS_APPS](../funcional/INTUICAO_E_PRODUTO_DOS_APPS.md) §3.

**As marcas de evidência**

| Marca | Quer dizer |
|---|---|
| **[E]** | Empírico: estudo com método e amostra (o n vem junto quando há) |
| **[Esp]** | Opinião de especialista, guia de design ou norma, sem experimento próprio |
| **[For]** | Fornecedor: quem vende o produto ou a ferramenta fala de si |
| **[Usu]** | Avaliação de usuário (G2, Gartner, Capterra): uma voz, não uma pesquisa |
| *(resumo)* | Só o resumo ou o trecho do buscador foi lido, não o texto inteiro |

---

## Resposta direta

**Uma tela se entende "só de olhar" quando o usuário reconhece o que já conhece, e não quando ela se explica.** A ciência chama isso de uso intuitivo: a aplicação inconsciente de conhecimento prévio ([Hurtienne e Blessing, 2007](http://joernhurtienne.com/Publications_files/Paper_386_HurtienneBlessing.pdf)) [E]. O melhor preditor medido é a familiaridade com recursos parecidos, e o que mais pesa é a aparência do controle: a forma, o tamanho e o rótulo ([Blackler, Popovic e Mahar, 2010](https://eprints.qut.edu.au/32274/)) [E]. O texto que explica quase não é lido: a cada 100 palavras a mais, leem-se cerca de 18 ([Nielsen, 2008](https://www.nngroup.com/articles/how-little-do-users-read/)) [E]. O tour no começo não melhorou o sucesso e fez a tarefa parecer mais difícil ([NN/g, 2020, n = 70](https://www.nngroup.com/articles/mobile-tutorials/)) [E]. O que funciona no lugar do texto é o número com comparação, a cor com forma e palavra, a fila do que fazer e o título que já é a resposta. Para o AI Governance, o maior ganho está no vocabulário próprio e nas frases que explicam, nessa ordem. A régua I1 a I9 se confirma, pede quatro ajustes e ganha três critérios novos.

**As oito coisas que mais sobem a intuição**

| # | O que fazer | A evidência mais forte |
|---|---|---|
| 1 | **Use a palavra e o controle que o usuário já conhece** (o Fiori, o termo do negócio) | Familiaridade prevê o uso intuitivo; a aparência é o que mais pesa ([Blackler, 2010](https://eprints.qut.edu.au/32274/)) [E] |
| 2 | **Corte a frase que explica; deixe o rótulo que nomeia** | Rótulo vence ícone sozinho ([Wiedenbeck, 1999](https://scilit.com/publications/69a8ee4f1d6cf726a650945daf8a929a)) [E]; texto que redescreve o visual atrapalha ([Kalyuga et al., 1999](https://tecfa.unige.ch/tecfa/teaching/methodo/Kalyuga99.pdf)) [E] |
| 3 | **Faça o título do bloco dizer a conclusão** ("3 IAs fora da regra") | O título é o elemento mais olhado ([Borkin et al., 2015, n = 33](https://vcg.seas.harvard.edu/publications/20150101-beyond-memorability-visualization-recognition-and-recall)) [E] |
| 4 | **Dê a todo número uma comparação ou um rótulo de juízo** | Número isolado é difícil de avaliar ([Hsee, 1996](https://econpapers.repec.org/RePEc:eee:jobhdp:v:67:y:1996:i:3:p:247-257)) [E] |
| 5 | **Use a cor só para o estado que pede atenção, com forma e palavra** | Poucas cores saltam ([Healey, 1996](https://vis.cs.brown.edu/docs/pdf/Healey-1996-CEC.pdf)) [E]; guia do NHS ([Turas](https://www.turasdesignsystem.nhs.scot/design/data-visualisation/status-palette/)) [Esp] |
| 6 | **Transforme a lista numa fila priorizada, com a ação no item** | Somar sinais de risco prioriza melhor que a severidade: AUROC 0,92 contra 0,72 ([Uetz et al., 2026](https://arxiv.org/pdf/2609.02465)) [E] |
| 7 | **Dê ao achado o porquê em uma linha, o dono e a saída "é esperado"** | A maior parte do "falso positivo" é alarme verdadeiro com motivo de negócio ([Alahmadi et al., 2022](https://ora.ox.ac.uk/objects/uuid%3A0be05f6b-7470-4210-acb6-2018d5dc6ca0/files/rsj139244b)) [E] |
| 8 | **Ponha a ajuda, quando houver, no próprio item, em passos** | A ajuda aberta do controle foi usada 5 vezes mais que a geral; a ajuda operativa venceu a descritiva ([Grossman e Fitzmaurice, 2010](https://research.autodesk.com/app/uploads/2023/03/toolclips-an-investigation-of.pdf_recbnW20cbxDanglq.pdf)) [E] |

**O que muda na régua I1 a I9**

| Ação | Critério |
|---|---|
| **Confirma** | I2, I3, I4, I6, I7, I9 |
| **Ajusta** | I1 (o título-resposta não conta contra), I5 (forma, limiar e cor só onde há ação), I8 (caminho curto e filtrado), I2 (apoiar em familiaridade, não na lei de Jakob) |
| **Amplia** | I10 o achado explicável e dispensável · I11 o que mudou e o que vem aí · I12 a resposta à ação em menos de 1 s (fora do print) |
| **Mede de outro jeito** | A nota por print vira triagem: 3 avaliadores, concordância medida, e o I3 confirmado com usuários no teste de 5 s |

---

## 1. A ciência diz que intuitivo é familiar, e a forma vem antes da palavra

**A definição.** O grupo IUUI define: "a technical system is intuitively usable if the users' subconscious application of prior knowledge leads to effective interaction" ([Hurtienne e Blessing, 2007](http://joernhurtienne.com/Publications_files/Paper_386_HurtienneBlessing.pdf), citando [Naumann et al., 2007](https://dblp.org/rec/conf/hci/NaumannHIMKMH07)) [E]. A definição entra literal agora; o estudo 1.0 não tinha o texto.

**Os achados que sustentam a definição**

| Achado | Tipo | Fonte |
|---|---|---|
| Quem conhecia de outros produtos os recursos da câmera os usou de forma intuitiva; o desconhecido teve de ser deduzido, com mais tempo | [E] | [Blackler et al., QUT](https://eprints.qut.edu.au/1441/1/Designing_for_intuitve_use_of_products._An_investigation.pdf) |
| A familiaridade tecnológica correlacionou r = 0,72 com o número de usos intuitivos (cerca de 30 pessoas) | [E] *(resumo)* | [Blackler et al., DESIGN 2004](https://www.designsociety.org/download-publication/19745/STUDIES+OF+INTUITIVE+INTERACTION+EMPLOYING+OBSERVATION+AND+CONCURRENT+PROTOCOL) |
| Em três experimentos, a **aparência** (forma, tamanho, rótulo) foi a variável que mais afetou o tempo e os usos intuitivos | [E] *(resumo)* | [Blackler, Popovic e Mahar, 2010](https://eprints.qut.edu.au/32274/) |
| "Intuitivo" é quase sinônimo de "familiar"; a professora que nunca viu um mouse não soube usá-lo | [Esp] | [Raskin, 1994](https://www.asktog.com/papers/raskinintuit.html) |
| O conhecimento vai em níveis: inato, sensório-motor, cultura e expertise. Quanto mais baixo o nível, mais gente o partilha | [E] (quadro teórico) | [Hurtienne e Blessing, 2007](http://joernhurtienne.com/Publications_files/Paper_386_HurtienneBlessing.pdf) |
| Botões arranjados de cima para baixo conforme "mais é em cima" e "bom é em cima" foram mais rápidos. No eixo horizontal, não houve efeito, e "bom à esquerda ou à direita" foi inconsistente (n = 40 + 40) | [E] | [Hurtienne e Blessing, 2007](http://joernhurtienne.com/Publications_files/Paper_386_HurtienneBlessing.pdf) |
| Para o especialista, o uso intuitivo puro "may even be seen as a hindrance": ele quer atalho e código de transação | [Esp] | [Hurtienne e Blessing, 2007](http://joernhurtienne.com/Publications_files/Paper_386_HurtienneBlessing.pdf) |

**O que isso quer dizer para nós.**
- Copiar a forma, o rótulo e o ícone do Fiori vale mais que copiar o layout.
- O gestor SAP já conhece a transação, o código de status e o nome do perfil (SAP_ALL). Isso é familiar para ele, e não conta como "palavra nossa".
- Para quem é novo em governança de IA, não há expertise a ativar. Restam os níveis baixos: em cima é mais, cheio é mais, barreira é bloqueio, vermelho é perigo. Isso dá base ao desenho do caminho e ao semáforo.
- O efeito de "em cima é mais" é real, porém pequeno. Ele serve para não contrariar a direção vertical, e não para justificar um layout inteiro.

**Como o olho trabalha na tela**

| Achado | O que implica | Tipo | Fonte |
|---|---|---|---|
| A **região comum** (a borda, o cartão) agrupa com força e pode vencer a proximidade | O cartão dispensa o título "estes itens são sobre X" | [E] | [Palmer, 1992, via UX Tigers](https://www.uxtigers.com/post/gestalt-principles) |
| Num estudo de display, a **semelhança de cor** agrupou antes da região comum | O mesmo vermelho em três cartões cria um grupo falso | [E] *(resumo)* | [Tese USF](https://digitalcommons.usf.edu/cgi/viewcontent.cgi?article=2238&context=etd) |
| Um esquema de **sete cores** deu bom tempo de busca; a cor nomeada pesa além da distância de cor | Três a cinco estados cabem; acima de sete, a cor vira legenda | [E] | [Healey, 1996](https://vis.cs.brown.edu/docs/pdf/Healey-1996-CEC.pdf); [Zhou e Hansen, 2016](https://pmc.ncbi.nlm.nih.gov/articles/PMC4959790/) |
| A **conjunção** de dois atributos (vermelho **e** quadrado) não salta, exige busca um a um | "Crítico e de IA" não se acha de relance; a tela deve filtrar por ele | [E] | [Treisman e Gelade, 1980, via Healey e Enns](https://research-repository.uwa.edu.au/en/publications/attention-and-visual-memory-in-visualization-and-computer-graphic/) |
| A memória de trabalho guarda cerca de **4 blocos**, não 7 | Conte o que a tela obriga a lembrar (a legenda longe, o código de outra tela), não os itens do menu | [E] | [Cowan, 2001](https://www.cambridge.org/core/journals/behavioral-and-brain-sciences/article/magical-number-4-in-shortterm-memory-a-reconsideration-of-mental-storage-capacity/44023F1147D4A1D44BDC0AD226838496) |
| Pistas fracas do que é clicável custaram 22% mais tempo e 25% mais fixações (n = 71) | O que se clica tem de parecer clicável | [E] (indústria) | [Moran, NN/g, 2017](https://www.nngroup.com/articles/flat-ui-less-attention-cause-uncertainty/) |
| O número grande atraiu o olho cerca de 1 s antes de qualquer outro elemento | A resposta grande primeiro | [E] [For] | [Tableau, 2018](https://www.tableau.com/about/blog/2018/8/how-design-thinking-will-affect-todays-analysts-93507) |

**A lei de Hick foi mal usada no estudo 1.0.** Uma revisão no CHI 2020 conclui que a lei "speaks against, not for" o princípio "menos é melhor": cada opção a mais custa cada vez menos ([Liu et al., 2020](https://researchportal.ip-paris.fr/en/publications/how-relevant-is-hicks-law-for-hci/)) [E]. O custo real da tela cheia é a leitura e a busca visual, lineares quando os itens são desconhecidos ([Wikipedia, citando Landauer e Nachbar](https://en.wikipedia.org/wiki/Hick%27s_law)) [E] *(resumo)*. A lei de Fitts, sim, vale direto: o alvo grande e perto é mais rápido ([MacKenzie, 1992](https://www.yorku.ca/mack/hci1992.html)) [E].

**A lei de Jakob é opinião.** Nielsen diz que ela "foi provada muitas vezes", mas não aponta o experimento ([Nielsen, Substack](https://jakobnielsenphd.substack.com/p/jakobs-law)) [Esp]. O apoio empírico vem de Blackler e do IUUI.

---

## 2. O texto que explica custa, e o que nomeia ajuda

**Quanto se lê**

| Achado | Tipo | Fonte |
|---|---|---|
| Lê-se no máximo 28% das palavras de uma página; o realista é 20%. Cada 100 palavras a mais rendem cerca de 18 lidas (25 usuários, 45 mil páginas) | [E] | [Nielsen, 2008](https://www.nngroup.com/articles/how-little-do-users-read/) |
| O padrão em F aparece quando falta estrutura. O melhor jeito de escanear é ler só os títulos (o "bolo em camadas"), e ele só funciona se o título diz o conteúdo | [E] + [Esp] | [NN/g, 2017](https://www.nngroup.com/articles/f-shaped-pattern-reading-web-content/); [NN/g, scanning](https://nngroup.com/articles/text-scanning-patterns-eyetracking/) |
| Ignora-se tudo o que **parece** anúncio, inclusive o que não é (n = 26) | [E] | [NN/g, 2018](https://www.nngroup.com/articles/banner-blindness-old-and-new-findings/) |
| O texto conciso melhorou a usabilidade em 58%; com escaneável e objetivo, em 124% | [E] (um estudo de sites) | [Nielsen, 1997](https://www.nngroup.com/articles/how-users-read-on-the-web/) |
| Até advogados entenderam e lembraram melhor o texto simples que o juridiquês (n = 105) | [E] | [MIT News, 2023](https://news.mit.edu/2023/new-study-lawyers-legalese-0529) |

**O que explicar faz**

| Achado | Tipo | Fonte |
|---|---|---|
| O mesmo texto falado e escrito "impôs uma carga cognitiva que interferiu na aprendizagem" (n = 34) | [E] | [Kalyuga, Chandler e Sweller, 1999](https://tecfa.unige.ch/tecfa/teaching/methodo/Kalyuga99.pdf) |
| Se o texto só redescreve um diagrama que se entende sozinho, o melhor é **tirar** o texto | [E] (revisão no mesmo artigo) | [Kalyuga et al., 1999](https://tecfa.unige.ch/tecfa/teaching/methodo/Kalyuga99.pdf) |
| Ligar o texto ao diagrama pela cor melhorou o acerto (n = 16) | [E] | [Kalyuga et al., 1999, exp. 2](https://tecfa.unige.ch/tecfa/teaching/methodo/Kalyuga99.pdf) |
| A orientação que ajuda o novato atrapalha o experiente; o efeito é robusto em 60 estudos e mais forte no ensino superior | [E] *(resumo)* | [Tetzlaff et al., 2025](https://www.learningandthebrain.com/blog/one-size-doesnt-fit-all-teaching-experts-and-novices/) |
| Quem leu o tutorial teve o mesmo sucesso (91% contra 94%) e achou a tarefa mais difícil (SEQ 4,92 contra 5,49; p = 0,047) | [E] | [Kendrick, NN/g, 2020](https://www.nngroup.com/articles/mobile-tutorials/) |
| O tooltip foi usado 8,87 vezes por tarefa, mas para **achar** a função, não para entender como usá-la | [E] (n = 16) | [Grossman e Fitzmaurice, 2010](https://research.autodesk.com/app/uploads/2023/03/toolclips-an-investigation-of.pdf_recbnW20cbxDanglq.pdf) |
| Com a ajuda online separada, 10% das tarefas saíram; com a ajuda no próprio tooltip, 70% (n = 10). A ajuda reescrita em passos chegou perto | [E] | [Grossman e Fitzmaurice, 2010](https://research.autodesk.com/app/uploads/2023/03/toolclips-an-investigation-of.pdf_recbnW20cbxDanglq.pdf) |

**O que nomeia ajuda**

| Achado | Tipo | Fonte |
|---|---|---|
| Na primeira sessão, o rótulo e o ícone com rótulo venceram o ícone sozinho; o ganho diminuiu com o uso | [E] | [Wiedenbeck, 1999](https://scilit.com/publications/69a8ee4f1d6cf726a650945daf8a929a) |
| O efeito do toque foi previsto em 88% com ícone rotulado, 60% sem rótulo e **34%** com o ícone exclusivo do app | [E] [For] *(resumo)* | [Smashing, sobre a UserTesting](https://www.smashingmagazine.com/2016/10/icons-as-part-of-a-great-user-experience) |
| A ISO 9186 aceita 66% de reconhecimento de símbolo e recomenda 85% | [Esp] (norma) | [Ashe et al.](https://core.ac.uk/download/161941213.pdf) |
| Especialistas também rejeitam termos de marca que não reconhecem | [Esp] (qualitativo) | [Loranger, NN/g, 2017](https://www.nngroup.com/articles/plain-language-experts/) |

**A conclusão desta seção.** A frase que explica sai. O rótulo de uma ou duas palavras fica, porque é a parte mais bem provada da intuição. O jargão **nosso** é o pior caso: o análogo visual dele, o ícone exclusivo do app, acerta 34%.

---

## 3. Dashboards e segurança: a fila vence o inventário

**O que faz um painel legível de relance**

| Achado | Tipo | Fonte |
|---|---|---|
| O dashboard é "single-screen display of the most important information needed to do a job, designed for rapid monitoring" | [Esp] | [Few, 2007](https://blogs.ischool.berkeley.edu/i247s13/files/2013/02/WhyMostDashboardsFail.pdf) |
| Monitorar tem três passos: ver o que pede atenção, olhar de perto só isso, e partir para o detalhe ou a ação | [Esp] | [Few, 2007](https://blogs.ischool.berkeley.edu/i247s13/files/2013/02/WhyMostDashboardsFail.pdf) |
| "Compared to what?": o número sem contexto não diz nada | [Esp] | [Few, 2007](https://blogs.ischool.berkeley.edu/i247s13/files/2013/02/WhyMostDashboardsFail.pdf) |
| Tudo em preto e cinza, e um ícone vermelho só no que pede atenção | [Esp] | [Few, 2007](https://blogs.ischool.berkeley.edu/i247s13/files/2013/02/WhyMostDashboardsFail.pdf) |
| O atributo difícil de avaliar sozinho passa a pesar quando há comparação | [E] | [Hsee, 1996](https://econpapers.repec.org/RePEc:eee:jobhdp:v:67:y:1996:i:3:p:247-257) |
| Somar categorias de juízo ("bom", "abaixo da média") aos números aumentou o uso correto deles | [E] *(resumo)* | [Peters et al., 2009, via revisão](https://par.nsf.gov/servlets/purl/10371704) |
| É improvável que se leiam as explicações no início de um relatório; a comparação deve se explicar sozinha | [Esp] | [AHRQ](https://www.ahrq.gov/talkingquality/translate/display/index.html) |
| O status leva forma própria (círculo, triângulo, quadrado), o nome junto do dado e o limiar escrito; deve ler em preto e branco | [Esp] | [NHS Scotland](https://www.turasdesignsystem.nhs.scot/design/data-visualisation/status-palette/) |

**O que o analista de segurança precisa**

| Achado | Tipo | Fonte |
|---|---|---|
| O "99% são falsos positivos" é a frase de um entrevistado, não uma medida | [E] (n = 20 + 21) | [Alahmadi et al., USENIX 2022](https://ora.ox.ac.uk/objects/uuid%3A0be05f6b-7470-4210-acb6-2018d5dc6ca0/files/rsj139244b) |
| A maior parte do "falso" é o **gatilho benigno**: alarme verdadeiro, explicado por uma atividade legítima do negócio | [E] | [Alahmadi et al., 2022](https://ora.ox.ac.uk/objects/uuid%3A0be05f6b-7470-4210-acb6-2018d5dc6ca0/files/rsj139244b) |
| 58% triam pelo que é normal na rede, e só 47% pela severidade | [E] | [Alahmadi et al., 2022](https://ora.ox.ac.uk/objects/uuid%3A0be05f6b-7470-4210-acb6-2018d5dc6ca0/files/rsj139244b) |
| O contexto que falta: o ativo, para que serve, **o dono** e o negócio. O alarme que não se explica perde a confiança | [E] | [Alahmadi et al., 2022](https://ora.ox.ac.uk/objects/uuid%3A0be05f6b-7470-4210-acb6-2018d5dc6ca0/files/rsj139244b) |
| Priorizar pela soma de sinais de risco deu AUROC 0,92; só pela severidade, 0,72 | [E] (preprint) | [Uetz et al., 2026](https://arxiv.org/pdf/2609.02465) |
| O grafo grande e estático foi "unhelpful in an operational setting"; o analista precisa filtrar o caminho | [E] (qualitativo, n = 3) | [Leal Díaz et al., 2023](https://arxiv.org/html/2310.13079v1) |
| Para dados de acesso, o Sankey foi mais rápido que o diagrama de nós e setas | [E] *(resumo)* | [Springer, 2019](https://rd.springer.com/chapter/10.1007/978-3-030-29381-9_31) |

**O que os usuários dizem dos produtos de referência**

| Produto | O que dizem | Tipo | Fonte |
|---|---|---|---|
| Wiz | Nota 4,7, mas "steep learning curve" e "information overload" estão entre as queixas mais marcadas | [Usu] *(resumo)* | [G2, Wiz](https://g2.com/products/wiz-wiz/reviews) |
| Datadog | "cluttered and overwhelming for new users" | [Usu] *(resumo)* | [Capterra, Datadog](https://www.capterra.com/p/135453/Datadog-Cloud-Monitoring/reviews/) |
| CrowdStrike | "complex interface confusing" e curva difícil para quem não é técnico | [Usu] *(resumo)* | [G2, CrowdStrike](https://www.g2.com/products/crowdstrike-falcon) |
| Os três | A resposta do fornecedor é esconder o detalhe (grupos que se recolhem, console por perfil) | [For] | [Datadog](https://www.datadoghq.com/blog/datadog-executive-dashboards/); [CrowdStrike](https://www.crowdstrike.com/en-us/blog/crowdstrike-transforms-falcon-ux-charlotte-ai) |

**O que o executivo quer ver**

| Achado | Tipo | Fonte |
|---|---|---|
| O conselho dá a pior nota ao que olha para a frente: as ameaças em evolução (53% "precisa melhorar") e a IA (47%) | Pesquisa de consultoria | [IANS, 2026](https://www.ians.com/blog/ians-research/boards-give-ciso-cybersecurity-reporting-a-mixed-grade) |
| O dashboard ao conselho deve ser visual, conciso e comparável entre períodos | [Esp] *(resumo)* | [NACD, 2026](https://www.nacdonline.org/all-governance/governance-resources/governance-research/director-handbooks/2026-cyber-risk-oversight/principles/principle-5-guide-cybersecurity-risk-measurement-reporting/) |
| Dashboards e atualizações de compliance podem confundir em vez de tranquilizar | Analista de mercado *(resumo)* | [Gartner, 2025](https://www.gartner.com/en/newsroom/press-releases/2025-11-24-gartner-survey-finds-90-percent-of-non-executive-directors-lack-a-measure-of-confidence-in-cybersecurity-value) |

**A leitura.** Há dois "intuitivos". O **de relance** responde a uma pergunta com poucos estados (Wallet, Maps, a Home do Stripe). O **de quem já sabe** é denso e com atalho (Wiz, Datadog, CrowdStrike), e o novato acha esmagador. A Torre é do primeiro tipo. Os pares de segurança servem de modelo para a fila e o caminho, não para a primeira tela.

---

## 4. Os design systems concordam no essencial e divergem no tooltip

**Onde todos concordam**

| Regra | Quem diz | Tipo | Fonte |
|---|---|---|---|
| O texto não conserta o desenho | SAP ("o Companion não é muleta"), Apple ("rethink the interaction"), Polaris (muitos tooltips denunciam o desenho) | [Esp] [For] | [SAP Companion](https://www.sap.com/design-system/fiori-design-web/v1-148/foundations/writing-and-wording/web-assistant); [Apple HIG](https://developer.apple.com/design/human-interface-guidelines/writing); [Polaris](https://cdn.jsdelivr.net/npm/@superops/polaris-react-styleguide@5.1.0/dist/docs/components/Tooltip/README.md) |
| A cor nunca vem sozinha | SAP, Carbon, NHS, Oracle | [Esp] | [SAP Semantic Colors](https://www.sap.com/design-system/fiori-design-web/v1-142/foundations/best-practices/ui-elements/how-to-use-semantic-colors); [Carbon](https://carbondesignsystem.com/patterns/status-indicator-pattern/) |
| O botão começa com verbo; um só primário | Apple, Polaris, Shopify | [Esp] | [Apple HIG](https://developer.apple.com/design/human-interface-guidelines/writing); [Polaris EmptyState](https://cdn.jsdelivr.net/npm/@superops/polaris-react-styleguide@5.1.0/dist/docs/components/EmptyState/README.md) |
| Nenhum termo próprio do produto | Carbon ("Don't use product-specific terms"), Shopify (uma palavra por coisa), Apple | [Esp] | [Carbon Empty states](https://carbondesignsystem.com/patterns/empty-states-pattern/); [Shopify](https://shopify.dev/docs/apps/design/content) |
| O vazio diz o próximo passo; o erro, em linguagem simples, sem código | SAP, Carbon, Apple, Stripe | [Esp] | [SAP Empty States](https://www.sap.com/design-system/fiori-design-web/v1-148/foundations/best-practices/global-patterns/designing-for-empty-states); [Carbon](https://carbondesignsystem.com/patterns/empty-states-pattern/) |
| Mande a pessoa direto ao lugar, com link, e não descreva onde fica | Apple | [Esp] | [Apple HIG](https://developer.apple.com/design/human-interface-guidelines/writing) |

**As regras do Carbon que servem ao painel** ([Carbon Status indicators](https://carbondesignsystem.com/patterns/status-indicator-pattern/)) [Esp]:
- o grupo leva a cor do item de maior atenção;
- sem ação a tomar, não há indicador: vai texto simples;
- mais de 5 ou 6 indicadores sobrecarregam;
- dois de três sinais (cor, forma, símbolo).

**As regras SAP que valem para um app UI5 no S/4**
- O tooltip só nomeia o botão sem rótulo. Ele não explica ([SAP Tooltips](https://www.sap.com/design-system/fiori-design-web/v1-154/foundations/best-practices/ui-elements/using-tooltips)) [Esp].
- O vazio não leva botão primário: leva botão secundário ou link ([SAP Empty States](https://www.sap.com/design-system/fiori-design-web/v1-148/foundations/best-practices/global-patterns/designing-for-empty-states)) [Esp].
- A IA tem três níveis de explicação. Só o aviso é fixo; o porquê abre sob demanda ([SAP XAI](https://www.sap.com/design-system/fiori-design-web/v1-148/foundations/ai-and-joule-design/guidelines/explainable-ai-building-explanations)) [Esp] *(resumo)*.
- A barreira de adoção mais citada é o catálogo: "milhares" de tiles, e o usuário não sabe qual é o dele ([Protiviti, 2021](https://tcblog.protiviti.com/?p=2367)) [consultoria].

---

## 5. Onde as fontes discordam, e o que vale para nós

| O tema | Um lado | O outro lado | O que vale para o AI Governance |
|---|---|---|---|
| **Minimalismo ou enfeite** | Few e Tufte: tirar o que não é dado [Esp] ([Few, 2011](https://webspace.science.uu.nl/~telea001/uploads/VACourse/Few11.pdf)) | O gráfico enfeitado foi lembrado melhor após 2 a 3 semanas (n = 20) [E] ([Bateman et al., 2010](https://vis.csail.mit.edu/classes/6.859/readings/pdfs/Bateman-UsefulJunk.pdf)) | Few. O ganho do enfeite é a memória de semanas; o painel de monitoramento precisa de velocidade. Um estudo de 2020 achou que o enfeite aumenta o tempo de interpretar [E] *(resumo)* ([IJSW](https://journals.shareok.org/ijsw/article/view/54)) |
| **A redundância sempre atrapalha?** | Sim, quando o texto repete o visual [E] ([Kalyuga, 1999](https://tecfa.unige.ch/tecfa/teaching/methodo/Kalyuga99.pdf)) | Não sempre: a metanálise de 48 efeitos depende do conhecimento prévio e do ritmo [E] ([Adesope e Nesbit, 2012](https://rex.libraries.wsu.edu/esploro/outputs/journalArticle/Verbal-Redundancy-in-Multimedia-Learning-Environments/99900601157101842)) | Atrapalha. O gestor controla o ritmo e conhece o negócio, o caso desfavorável ao texto |
| **Para quem é o intuitivo?** | O novato: rótulo e orientação visíveis [E] ([Wiedenbeck](https://scilit.com/publications/69a8ee4f1d6cf726a650945daf8a929a)) | O especialista quer atalho e código; a orientação o atrapalha [Esp] ([Hurtienne e Blessing](http://joernhurtienne.com/Publications_files/Paper_386_HurtienneBlessing.pdf)); Cooper otimiza para o "intermediário perpétuo" [Esp] ([About Face](https://learn.microsoft.com/en-us/archive/blogs/nnaderi/what-would-alan-cooper-do)) | Otimizar para quem abre todo dia; o novato é atendido sob demanda |
| **O tooltip pode explicar?** | Não: a explicação vai para o Companion [Esp] ([SAP](https://www.sap.com/design-system/fiori-design-web/v1-154/foundations/best-practices/ui-elements/using-tooltips)) | Sim, para definir um termo [Esp] ([Carbon](https://carbondesignsystem.com/components/tooltip/usage/); [Polaris](https://cdn.jsdelivr.net/npm/@superops/polaris-react-styleguide@5.1.0/dist/docs/components/Tooltip/README.md)) | A regra SAP. O termo nosso não se "salva" com tooltip |
| **Botão primário no vazio** | Proibido [Esp] ([SAP](https://www.sap.com/design-system/fiori-design-web/v1-148/foundations/best-practices/global-patterns/designing-for-empty-states)) | Um primário [Esp] ([Polaris](https://cdn.jsdelivr.net/npm/@superops/polaris-react-styleguide@5.1.0/dist/docs/components/EmptyState/README.md)); o botão responde ao título [For] ([Stripe](https://docs.stripe.com/stripe-apps/patterns/empty-state.md)) | A regra SAP: secundário ou link |
| **Tudo cinza** | O cinza de fundo e só um vermelho [Esp] ([Few, 2007](https://blogs.ischool.berkeley.edu/i247s13/files/2013/02/WhyMostDashboardsFail.pdf)) | A urgência em tons de cinza não passou a prioridade: 2,67 de 5 (n = 3) [E] ([Leal Díaz](https://arxiv.org/html/2310.13079v1)) | Não se contradizem. O cinza é o fundo; a urgência tem cor |
| **O canto superior esquerdo** | Concentra a atenção [E] [For] ([Tableau, 2017](https://www.tableau.com/blog/eye-tracking-study-5-key-learnings-data-designers-everywhere-72395)) | "Not Always Top-Left" [E] [For] ([Sultanum e Setlur, 2026](https://www.tableau.com/sites/default/files/2026-08/2026-vis-reading-order-cr-preprint_1.pdf)) | A ênfase visual pesa tanto quanto a posição |
| **Familiar ou novo** | Ser conservador; inovar só com ganho claro [Esp] ([NN/g](https://www.nngroup.com/articles/mental-models/)) | "Intuitivo" favorece o status quo [Esp] ([Raskin](https://www.asktog.com/papers/raskinintuit.html)) | Inventar só onde não há padrão (o desenho do caminho da IA), nunca na palavra |
| **O vazio do Linear** | Workspace em branco [Esp] ([925 Studios](https://www.925studios.co/blog/linear-design-breakdown-saas-ui-2026)) | Dados de demonstração [For] ([Candu](https://www.candu.ai/blog/linear-onboarding-teardown)) | Contestado: tirar o Linear como contraexemplo |
| **Simplificar ajuda?** | Ajuda o usuário eventual | Reduz a vazão do usuário avançado [Esp] ([HEFLO](https://www.heflo.com/blog/sap-fiori-for-power-users)) | A Torre simplifica; a fila do Raio-X precisa de densidade |

---

## 6. Medir a intuição pede usuário, não só print

**Os métodos, com a força de cada um**

| Método | O que mede | Número de referência | O limite | Tipo | Fonte |
|---|---|---|---|---|---|
| **Teste de 5 s** | A primeira impressão: do que trata, o que salta | 5 a 10 pessoas; mais de 80% acertando a mensagem é "bom" | A estética infla a nota; o limiar de 80% é de fornecedor; para tela densa, a Lyssna sugere 8 a 10 s | [For] + [E] *(resumo)* | [Lyssna](https://lyssna.com/guides/five-second-testing); [Gronier, 2016](https://www.list.lu/en/informatics/scientific-publications/scientific-publications-detail/measuring-the-first-impression-testing-the-validity-of-the-5-second-test) |
| **Primeiro clique** | Achar e agir | 87% contra 46% em sites de governo; 78% contra 70% em sites comerciais; 80% contra 14% em árvore | O tamanho do efeito depende do contexto | [E] | [MeasuringU](https://measuringu.com/?p=193) |
| **SEQ** (1 item, após a tarefa) | A facilidade da tarefa | Média de 5,3 a 5,6 | Quem falha às vezes dá nota de fácil | [E] *(resumo)* | [MeasuringU, SEQ](https://measuringu.com/?p=140) |
| **QUESI** (14 itens, 5 subescalas) | As consequências do uso intuitivo: carga, metas, aprendizado, familiaridade, erro | Não há norma aberta | Subjetivo; não há versão validada em português | [E] | [Bayreuth, itens](https://www.ai3.uni-bayreuth.de/pool/dokumente/evaluation_toolkit/COM-C_QUESI_english_01.pdf) |
| **SUS** | A usabilidade percebida do sistema | A satisfação pós-teste correlaciona r = 0,24 com a conclusão, por usuário (2.286 usuários) | Não diagnostica a tela; agregado por sistema, r = 0,9 | [E] | [Sauro e Lewis, 2009](https://measuringu.com/wp-content/uploads/2015/01/2009_CorrelationsAmongPrototypicalUsabilityMetrics_EvidenceForTheConstructOfUsability.pdf); [MeasuringU](https://measuringu.com/task-comp-sus/) |
| **Nota de especialista** (PURE) | O esforço de cada passo, de 1 a 3 | Concordância r = 0,5 na primeira tentativa, de 0,6 a 0,88 com equipe treinada; validade r = 0,48 com a facilidade | Não substitui o teste | [E] | [Rohrer, Wendt e Sauro, 2016](https://measuringu.com/wp-content/uploads/2016/05/CHI-pure2016.pdf) |
| **Rastreamento do olhar** | Onde o olho vai primeiro | — | Ver não é entender; caro para 4 telas | [Esp] | [NN/g](https://nngroup.com/articles/eyetracking-tasks-efficient-scanning) |

**Os números que limitam a nota por print**
- Um avaliador sozinho acha de 20% a 51% dos problemas ([Nielsen e Molich, 1990](https://blogs.fu-berlin.de/hci2023/files/2023/06/Nielsen-and-Molich-1990-Heuristic-evaluation-of-user-interfaces.pdf)) [E].
- Dois avaliadores com o mesmo método concordam de 5% a 65% das vezes ([Hertzum e Jacobsen, 2001](https://forskning.ruc.dk/da/publications/the-evaluator-effect-a-chilling-fact-about-usability-evaluation-m/)) [E].
- A inspeção acha de 30% a 50% do que o teste com usuário acha ([Rohrer et al., 2016](https://measuringu.com/wp-content/uploads/2016/05/CHI-pure2016.pdf)) [E].
- Com 5 usuários e 20% de acerto, o intervalo de 95% vai de 2% a 64% ([MeasuringU](https://measuringu.com/?p=605)) [E].

**O protocolo proposto para as quatro telas, antes e depois** (síntese desta pesquisa, não protocolo publicado)

| Passo | O que fazer | Por quê |
|---|---|---|
| 1. A nota por print | A régua I1 a I12 por **3 avaliadores** que não veem a nota dos outros, com âncoras escritas e a % de concordância por critério | O PURE só chega a r de 0,5 a 0,88 assim ([Rohrer et al.](https://measuringu.com/wp-content/uploads/2016/05/CHI-pure2016.pdf)) |
| 2. O critério que não concorda | Vira pergunta para o usuário, não nota | Os critérios de contar (I1, I2) concordam mais que os de julgar (I3, I7) |
| 3. O teste de 5 s | 5 a 8 gestores que nunca viram a tela. Duas perguntas: "está bem ou com problema?" e "o que faria primeiro?". Tempo fixo nas duas versões. Codificar o acerto, não o "gostei" | Mede o I3 de verdade; a estética infla a primeira impressão ([Gronier](https://www.list.lu/en/informatics/scientific-publications/scientific-publications-detail/measuring-the-first-impression-testing-the-validity-of-the-5-second-test)) |
| 4. O primeiro clique | Uma tarefa por tela, com o alvo definido antes; medir o acerto e o tempo até o clique | Mede o I4 e o I7 |
| 5. O SEQ e o QUESI | O SEQ após cada tarefa; o QUESI no fim, em tradução livre declarada | O pós-tarefa correlaciona melhor com o desempenho (r de 0,44 a 0,51) ([Sauro e Lewis](https://measuringu.com/wp-content/uploads/2015/01/2009_CorrelationsAmongPrototypicalUsabilityMetrics_EvidenceForTheConstructOfUsability.pdf)) |
| 6. A leitura | Reportar contagens ("6 de 8 acertaram o estado"). Só a mudança grande conta (2/8 para 7/8); de 5/8 para 6/8 é ruído | A margem com n pequeno é larga ([MeasuringU](https://measuringu.com/?p=605)) |
| 7. Grupos diferentes | O mesmo participante não vê o antes e o depois da mesma tela | A memória contamina o teste de 5 s |
| 8. A segunda semana | Repetir uma tarefa com quem usou por 1 a 2 semanas | O teste de primeira sessão mede o novato, não o intermediário ([Tognazzini](https://asktog.com/atc/principles-of-interaction-design/)) [Esp] |

---

## 7. As quatro telas: o vocabulário pesa mais que qualquer layout

As notas de hoje (§3.2 e §3.3 da Validação): Torre 7,9 · Raio-X 5,4 · IA & Agentes 5,4 · Guardrails 4,2. O limiar do merge é 8.

**O que vale para as quatro**

| O que fazer | A base |
|---|---|
| **Trocar as cerca de dez palavras nossas** (porta, chamada, achado, IA-dia…) por termos do SAP e do negócio. É decisão do Renato, já marcada como [A ESCLARECER] na Validação | A aparência, que inclui o rótulo, é o que mais pesa ([Blackler, 2010](https://eprints.qut.edu.au/32274/)) [E]; ícone exclusivo do app acerta 34% ([Smashing](https://www.smashingmagazine.com/2016/10/icons-as-part-of-a-great-user-experience)) [E] [For] |
| **Uma escala de cor só, com forma e palavra**, igual nas quatro telas. Nenhuma cor de estado usada também como marca ou categoria | A conjunção não salta ([Healey e Enns](https://research-repository.uwa.edu.au/en/publications/attention-and-visual-memory-in-visualization-and-computer-graphic/)) [E]; [NHS](https://www.turasdesignsystem.nhs.scot/design/data-visualisation/status-palette/) [Esp] |
| **Uma faixa de aviso por tela, no máximo, e só para o crítico** | O que parece anúncio é ignorado, inclusive a faixa crítica ([NN/g, 2018](https://www.nngroup.com/articles/banner-blindness-old-and-new-findings/)) [E] |
| **O título de cada bloco diz a conclusão** | [Borkin et al., 2015](https://vcg.seas.harvard.edu/publications/20150101-beyond-memorability-visualization-recognition-and-recall) [E] |
| **A ajuda abre do próprio item, em passos** ("como resolver"), num popover. O Companion com conteúdo nosso pede licença do Enable Now, não confirmada no S/4 da RIEVO | [Grossman e Fitzmaurice](https://research.autodesk.com/app/uploads/2023/03/toolclips-an-investigation-of.pdf_recbnW20cbxDanglq.pdf) [E]; [SAP Learning](https://learning.sap.com/courses/sap-fiori-system-administration-1/configuring-in-app-help) [For] *(resumo)* |

**Tela a tela**

| Tela | A pergunta | O que a pesquisa pede | A base |
|---|---|---|---|
| **Torre de Controle** (7,9) | "Estou bem?" | Manter a frase vermelha: é o título-resposta. Dar palavra ao filete laranja dos números, ou tirá-lo. Dar a "Ações fora da regra 48,3%" uma comparação e um rótulo de juízo, e trocar "ação" por um termo do negócio. Somar **o que mudou desde a última leitura e um sinal do que vem aí** (o I11). Tirar "3 casos abertos e 0 pendências", que repete a lista | [Few](https://blogs.ischool.berkeley.edu/i247s13/files/2013/02/WhyMostDashboardsFail.pdf) [Esp]; [Hsee](https://econpapers.repec.org/RePEc:eee:jobhdp:v:67:y:1996:i:3:p:247-257) [E]; [IANS](https://www.ians.com/blog/ians-research/boards-give-ciso-cybersecurity-reporting-a-mixed-grade) |
| **Raio-X** (5,4) | "O que aconteceu?" | Tirar as frases que descrevem os blocos ("Cada cartão é um tema…", "Por que importa:"): o visual já se entende. Subir a decisão do caso para o topo, como a única ação primária. Cada achado com o porquê em uma linha, o dono e a saída "é esperado, não avisar de novo", com registro (o I10). Manter o caminho desenhado, curto e de um caso por vez. Tirar o duplo sentido do laranja | [Kalyuga](https://tecfa.unige.ch/tecfa/teaching/methodo/Kalyuga99.pdf) [E]; [Alahmadi](https://ora.ox.ac.uk/objects/uuid%3A0be05f6b-7470-4210-acb6-2018d5dc6ca0/files/rsj139244b) [E]; [Leal Díaz](https://arxiv.org/html/2310.13079v1) [E] |
| **IA & Agentes** (5,4) | "O que existe e quem entra?" | Das três faixas empilhadas, deixar uma, e só se for crítica. Encurtar o cartão de 7 linhas: a frase "Mais vezes: pediu…" vira ícone e número. Só "Conectar uma IA" em azul cheio. O azul deixa de querer dizer "barrada" e "IA de prova" ao mesmo tempo. Trocar "usuário de pessoa ou compartilhado" por linguagem simples. As abas "Conexões de IA" e "Nossos agentes" pedem nomes que não precisem de explicação | [NN/g, 2018](https://www.nngroup.com/articles/banner-blindness-old-and-new-findings/) [E]; [Polaris](https://cdn.jsdelivr.net/npm/@superops/polaris-react-styleguide@5.1.0/dist/docs/components/EmptyState/README.md) [Esp]; [MIT, 2023](https://news.mit.edu/2023/new-study-lawyers-legalese-0529) [E] |
| **Guardrails** (4,2) | "O que vale?" | Trocar "Na porta / No log / Por fora" por um desenho pequeno da IA entrando no SAP, com a regra em cada ponto: é o nível sensório-motor (caminho, barreira), o único que o novato em governança de IA já tem. A frase "Um modelo liga um conjunto de regras…" sai; o botão diz o verbo. Das 40 regras, à vista só as que pedem atenção; as outras sem indicador. A hora da última leitura à vista. A ação fora do menu "…" | [Hurtienne e Blessing](http://joernhurtienne.com/Publications_files/Paper_386_HurtienneBlessing.pdf) [E]; [Carbon](https://carbondesignsystem.com/patterns/status-indicator-pattern/) [Esp]; [Fitts, via MacKenzie](https://www.yorku.ca/mack/hci1992.html) [E] |

**A navegação.** Oito tiles com nomes diferentes para a mesma pergunta repetem, em pequeno, a barreira que a Protiviti viu no Fiori: o usuário não sabe qual é o dele ([Protiviti](https://tcblog.protiviti.com/?p=2367)) [consultoria]. Quatro perguntas, quatro tiles, cada nome igual à pergunta.

---

## 8. A régua I1 a I9 se confirma e pede três critérios novos

**Critério a critério**

| # | O critério hoje | Veredicto | O ajuste | A base |
|---|---|---|---|---|
| I1 | Nenhuma frase que explica (×2) | **Ajustar** | O título que é a própria resposta ("3 IAs fora da regra") não conta. A ajuda sob demanda, aberta do item e em passos, não conta. O texto curto que aponta para o elemento (o realce ao passar o mouse) também não | [Borkin](https://vcg.seas.harvard.edu/publications/20150101-beyond-memorability-visualization-recognition-and-recall) [E]; [Kalyuga, exp. 2](https://tecfa.unige.ch/tecfa/teaching/methodo/Kalyuga99.pdf) [E]; [ToolClips](https://research.autodesk.com/app/uploads/2023/03/toolclips-an-investigation-of.pdf_recbnW20cbxDanglq.pdf) [E] |
| I2 | Nenhuma palavra nossa (×2) | **Confirmar e rebasear** | O peso 2 se sustenta. A base passa da lei de Jakob (opinião) para Blackler, IUUI e Raskin. O termo do SAP que o usuário já usa (transação, perfil, código de status) conta como familiar | [Blackler](https://eprints.qut.edu.au/32274/) [E]; [Raskin](https://www.asktog.com/papers/raskinintuit.html) [Esp] |
| I3 | A resposta em 5 s (×2) | **Confirmar; medir com usuário** | No print, é julgamento e concorda pouco entre avaliadores. A nota definitiva vem do teste de 5 s, com a pergunta de estado e o tempo fixo | [Hertzum e Jacobsen](https://forskning.ruc.dk/da/publications/the-evaluator-effect-a-chilling-fact-about-usability-evaluation-m/) [E]; [Lyssna](https://lyssna.com/guides/five-second-testing) [For] |
| I4 | A ação principal no primeiro clique | **Confirmar** | Somar: o alvo grande e perto (Fitts). No vazio, a ação é secundária ou link (regra SAP), e isso não tira ponto | [MacKenzie](https://www.yorku.ca/mack/hci1992.html) [E]; [SAP](https://www.sap.com/design-system/fiori-design-web/v1-148/foundations/best-practices/global-patterns/designing-for-empty-states) [Esp] |
| I5 | A cor diz o estado, com uma palavra | **Ajustar** | Pedir também: a **forma** por estado; o **limiar** escrito; a cor **só** onde há ação (sem indicador no que está bem); o grupo leva a cor do maior item; no máximo 5 estados; no máximo uma faixa de aviso. Medida no print: contar os elementos coloridos que não são estado pedindo atenção | [NHS](https://www.turasdesignsystem.nhs.scot/design/data-visualisation/status-palette/) [Esp]; [Carbon](https://carbondesignsystem.com/patterns/status-indicator-pattern/) [Esp]; [Few](https://blogs.ischool.berkeley.edu/i247s13/files/2013/02/WhyMostDashboardsFail.pdf) [Esp]; [Healey](https://vis.cs.brown.edu/docs/pdf/Healey-1996-CEC.pdf) [E] |
| I6 | Todo número tem comparação | **Confirmar, agora com base empírica** | O rótulo de juízo ("abaixo da meta") conta como comparação. Cada número declara se subir é bom ou ruim | [Hsee](https://econpapers.repec.org/RePEc:eee:jobhdp:v:67:y:1996:i:3:p:247-257) [E]; [Peters, via revisão](https://par.nsf.gov/servlets/purl/10371704) [E] |
| I7 | A próxima ação onde o olho para | **Confirmar** | A ordem da fila soma sinais de risco (o ativo, o dado sensível, a repetição), e não só a severidade | [Uetz et al.](https://arxiv.org/pdf/2609.02465) [E] |
| I8 | A relação é desenhada | **Ajustar** | O desenho é curto, filtrado e de um caso por vez. Para a visão geral, a árvore ou o Sankey | [Leal Díaz](https://arxiv.org/html/2310.13079v1) [E]; [Springer](https://rd.springer.com/chapter/10.1007/978-3-030-29381-9_31) [E] *(resumo)* |
| I9 | O vazio, o erro e a última leitura | **Confirmar** | O erro em linguagem simples, sem código, dizendo por quê e o que fazer | [Carbon](https://carbondesignsystem.com/patterns/empty-states-pattern/) [Esp]; [Apple](https://developer.apple.com/design/human-interface-guidelines/writing) [Esp] |

**Os critérios novos**

| # | O critério | Como se mede no print | 2 | 1 | 0 | A base |
|---|---|---|---|---|---|---|
| **I10** | **O achado se explica e se dispensa** | Cada achado traz o porquê em uma linha, o dono e a saída "é esperado", que vira regra registrada | os três | dois | um ou nenhum | O gatilho benigno e o alarme REACTable ([Alahmadi et al., 2022](https://ora.ox.ac.uk/objects/uuid%3A0be05f6b-7470-4210-acb6-2018d5dc6ca0/files/rsj139244b)) [E] |
| **I11** | **O que mudou e o que vem aí** | A tela mostra a variação desde a última leitura e um sinal para a frente (o risco que cresce, a IA nova) | os dois | um | nenhum | [IANS, 2026](https://www.ians.com/blog/ians-research/boards-give-ciso-cybersecurity-reporting-a-mixed-grade); [NACD](https://www.nacdonline.org/all-governance/governance-resources/governance-research/director-handbooks/2026-cyber-risk-oversight/principles/principle-5-guide-cybersecurity-risk-measurement-reporting/) [Esp] |
| **I12** | **A tela responde à ação** (fora do print) | Clicar responde em menos de 1 s, ou mostra o progresso | sim | só o progresso | nem um nem outro | Os limites de 0,1, 1 e 10 s ([Nielsen](https://www.nngroup.com/articles/response-times-3-important-limits/)) [Esp]; o golfo de avaliação de Norman |

**O que fica de fora, de novo.** O SUS fica fora da nota da tela: ele mede o sistema, e por usuário explica pouco do desempenho ([Sauro e Lewis, 2009](https://measuringu.com/wp-content/uploads/2015/01/2009_CorrelationsAmongPrototypicalUsabilityMetrics_EvidenceForTheConstructOfUsability.pdf)) [E]. Ele pode acompanhar o produto entre versões, onde agregado segue a conclusão ([MeasuringU](https://measuringu.com/task-comp-sus/)) [E].

**Os pesos e o limiar.** A Validação decide. Esta pesquisa não acha razão para mudar os pesos de I1, I2 e I3. Com I10 e I11 a nota máxima muda, e a divisão (hoje por 2,4) precisa ser refeita. O I11 só se aplica à Torre de forma plena; nas outras telas, a Validação decide se vale "não se aplica = 2", como no I8.

---

## 9. O que o estudo novo faz com o estudo 1.0

| Afirmação do estudo 1.0 | Agora | Por quê |
|---|---|---|
| "Intuitivo = familiar" (§1.1) | **Confirma, com mais base** | A definição literal do IUUI e os experimentos de Blackler ([Hurtienne e Blessing](http://joernhurtienne.com/Publications_files/Paper_386_HurtienneBlessing.pdf); [Blackler](https://eprints.qut.edu.au/32274/)) |
| A palavra nossa é o maior inimigo (I2) | **Confirma, com nuance** | A aparência do controle (forma, tamanho, rótulo) pesa mais; a palavra é parte dela |
| "Lê-se 20 a 28%" (§1.2) | **Confirma e precisa** | É estimativa por tempo de permanência na web aberta, não leitura medida ([Nielsen, 2008](https://www.nngroup.com/articles/how-little-do-users-read/)) |
| O texto que repete atrapalha (§1.3) | **Confirma, com ressalva** | O efeito é condicional ([Adesope e Nesbit](https://rex.libraries.wsu.edu/esploro/outputs/journalArticle/Verbal-Redundancy-in-Multimedia-Learning-Environments/99900601157101842)); vale para o gestor que controla o ritmo |
| O signifier substitui a instrução (§3.1) | **Confirma como princípio, rebaixa como prova** | É tese de Norman; a prova direta é um estudo de indústria com 71 pessoas ([Moran](https://www.nngroup.com/articles/flat-ui-less-attention-cause-uncertainty/)) |
| "Cada opção custa tempo de decisão" (lei de Hick, §3.4) | **Contesta** | A lei fala contra o "menos é melhor" ([Liu et al., 2020](https://researchportal.ip-paris.fr/en/publications/how-relevant-is-hicks-law-for-hci/)); o custo é a leitura |
| A lei de Jakob como base do I2 (§3.6) | **Corrige** | É opinião; a base empírica é Blackler e o IUUI |
| O tour é pulado (§3.8) | **Confirma, agora com experimento** | O tour não melhorou o sucesso e fez parecer difícil ([NN/g, 2020](https://www.nngroup.com/articles/mobile-tutorials/)) |
| "Sem explicação" vale para todos | **Contesta em parte** | O especialista quer atalho e código ([Hurtienne e Blessing](http://joernhurtienne.com/Publications_files/Paper_386_HurtienneBlessing.pdf)) |
| O primeiro clique: 87% contra 46% (§1.5) | **Confirma, com ressalva** | Vale para sites de governo; em sites comerciais, 78% contra 70% ([MeasuringU](https://measuringu.com/?p=193)) |
| O SUS com r ≈ 0,24 | **Confirma e corrige a origem** | O 0,24 é da satisfação pós-teste (SUS, SUMI, PSSUQ), por usuário; agregado, r = 0,9 ([Sauro e Lewis](https://measuringu.com/wp-content/uploads/2015/01/2009_CorrelationsAmongPrototypicalUsabilityMetrics_EvidenceForTheConstructOfUsability.pdf)) |
| O ano do teste de 5 s, não confirmado | **Fecha a lacuna** | Perfetti, 2005, por fonte secundária ([Doncaster, UXPA 2013](https://es.slideshare.net/UXPA/the-fivesecond-rules-ensuring-a-healthy-fivesecond-test-25181725)) |
| O Linear como contraexemplo do vazio (G10) | **Contesta** | Há quem diga que ele pré-popula dados de demonstração ([Candu](https://www.candu.ai/blog/linear-onboarding-teardown)) |
| Wiz, CrowdStrike e Datadog como referência de intuição (G7, G8) | **Confirma em parte** | O mecanismo da fila vale; os usuários acham as telas densas ([G2, Wiz](https://g2.com/products/wiz-wiz/reviews)) |
| Poucos estados, com nome e cor (G4, I5) | **Confirma e amplia** | Sete cores no limite ([Healey](https://vis.cs.brown.edu/docs/pdf/Healey-1996-CEC.pdf)); forma e limiar ([NHS](https://www.turasdesignsystem.nhs.scot/design/data-visualisation/status-palette/)) |
| QUESI no piloto | **Mantém, com aviso** | A confiabilidade e as normas seguem sem fonte aberta; não há versão em português validada |

---

## 10. O que ainda não se sabe

- **Nenhum estudo é de tela SAP, Fiori ou governança de IA.** Toda aplicação às quatro telas é inferência.
- **Nenhum experimento compara, num painel de negócio, o sinal visual contra a instrução escrita**, medindo tempo e acerto.
- **Não há eyetracking de analista de SOC**, nem de tela corporativa em tarefa recorrente.
- **O QUESI** segue sem alfa de Cronbach e sem normas em fonte aberta.
- **O teste de 5 s** não tem confiabilidade teste-reteste publicada; o limiar de 80% é de fornecedor.
- **Os números de Blackler** (r = 0,72, o efeito da idade) vieram do trecho do buscador; os PDFs completos não foram lidos.
- **O limiar pré-atentivo de 200 a 250 ms** não foi conferido no texto de Healey e Enns (a página deu 403).
- **Os números do G2 e do Gartner** vieram do resumo de busca e mudam com o tempo.
- **A licença do Enable Now no S/4 da RIEVO** não está confirmada; ela decide se a ajuda pode morar no Companion.

---

## Conclusão

A pesquisa muda onde mora o problema. O estudo 1.0 tratava a intuição como uma questão de tirar texto. Esta mostra que tirar texto é a metade fácil. A metade difícil é **trocar o que se aprende pelo que já se sabe**: o termo do SAP no lugar do nosso, o controle Fiori no lugar do inventado, o desenho do caminho no lugar do conceito novo. Por isso a palavra pesa mais que o layout, e a decisão do vocabulário, que é do Renato, vale mais pontos que qualquer ajuste de tela.

A segunda mudança é de método. A nota por print, com um avaliador, é triagem, não medida: dois avaliadores podem concordar só 5% das vezes. A régua só vira prova com três avaliadores e uma rodada pequena de gestores no teste de 5 s e no primeiro clique. E o produto de governança tem um desafio que os apps de consumo não têm: o alarme que não se explica perde a confiança. O I10 e o I11 levam para a régua o que o analista e o conselho pedem, o porquê do achado e o que vem pela frente, sem uma frase a mais de explicação.

## Histórico de versões

| Versão | Data | O que mudou |
|---|---|---|
| 1.0 | 27/11/2026 | O estudo profundo: cinco pesquisas (a ciência do uso intuitivo, as leis e o texto na tela, os dashboards e a segurança, os design systems e os casos, e como medir), o que confirma, corrige e contesta o estudo 1.0, e a régua I1 a I12 proposta |
