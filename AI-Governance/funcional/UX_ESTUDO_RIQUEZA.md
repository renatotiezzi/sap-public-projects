# UX: riqueza sem poluição, o que a ciência diz e onde está o valor do nosso modelo

Entregável: A008

Versão 1.0 · 26/11/2026

O estudo da conversa de funcional e arquitetura, feito junto com a conversa do Roadmap depois de o Renato recusar um to be que trocou a riqueza por texto ("ficou pior"; [a decisão](../docs/decisoes/2026-11-26-a-tela-continua-rica-tira-o-excesso-nao-os-elementos-visuais.md)). Ele traz duas partes: **o que a pesquisa diz** sobre riqueza e poluição numa tela, e **onde está o valor** do modelo que o Renato aprovou, o assistente "Criar uma regra". A régua que confere as telas é a do Roadmap ([UX_PRINCIPIOS](../docs/UX_PRINCIPIOS.md)), e as referências dos pares e do Fiori estão no [UX_REFERENCIAS_VISUAIS](../docs/UX_REFERENCIAS_VISUAIS.md). Este documento é o "por quê" por trás delas.

**A força de cada fonte:** [PR] pesquisa revisada por pares · [PP] preprint ou piloto · [LR] livro ou autor de referência · [GF] guia de fabricante, norma ou consórcio · [OP] opinião de praticante.

## 1. Em uma página

1. **Poluição não é quantidade, é organização.** A desordem é o excesso de itens **ou a organização deles** que piora a tarefa (Rosenholtz [PR]). Tufte resume: a desordem é falha de desenho, não da informação [LR]. O nosso assistente mostra 13 cartões e é calmo; o cartão de regra mostra 3 e polui.
2. **Tela pobre não ganha.** A complexidade alta derruba a preferência, mas a baixa não ganha da média: há até uma leve queda no extremo baixo (Reinecke et al. 2013, 548 pessoas [PR]). O que mais ajuda é a **cara familiar** (prototipicidade), julgada em 17 ms (Tuch et al. 2012 [PR]).
3. **A beleza é parte do produto.** Uma tela bonita parece mais usável (r ≈ 0,59; Kurosu e Kashimura [PR]), e o visual responde por 46,1% dos comentários sobre credibilidade (Fogg [PR]). Para o CISO e o auditor, confiança é o que se vende. "Tela pouco atraente" é o erro nº 13 de painel de Few [LR].
4. **Ícone, cor e gráfico fazem lembrar.** Cor e objeto reconhecível aumentam a memória da visualização (Borkin 2013 [PR]). O gráfico enfeitado foi lembrado melhor semanas depois, sem perder a compreensão (Bateman 2010 [PR]). Texto e lista perdem isso.
5. **O especialista aguenta densidade, desde que haja ordem.** O que ajuda o novato pode atrapalhar quem domina (Kalyuga [PR]). Mas a maior queixa de 24 analistas de segurança foi a tela "opressiva logo na abertura", e o pedido número um foi o detalhe por clique (11 de 24) [PR].
6. **Visão geral primeiro, detalhe sob demanda** (Shneiderman [PR]). Nada de despejar o detalhe na abertura, e nada de esconder a visão geral.
7. **Cor só para o anormal.** Com base neutra e cor só para o desvio, a detecção antes do alarme foi de 10% para 48% numa sala de controle (ASM [GF]). Se tudo grita, nada se destaca (Few nº 10 e 12 [LR]).
8. **Todo número com contexto:** comparado com quê, bom ou ruim, para onde vai (Few nº 2 [LR]; Endsley: perceber, compreender, projetar [PR]).
9. **O "tudo certo" é um estado com conteúdo:** ilustração, o que foi conferido, quando e o próximo passo. Nunca o painel vazio (NN/g [OP]; Fiori [GF]).
10. **O título diz a conclusão,** e não o nome da métrica (Borkin 2015 [PR]).

## 2. O que a pesquisa diz, com os números

| Tema | O achado | A fonte |
|---|---|---|
| Complexidade e preferência | A complexidade pesa no julgamento estético em 17 ms; ganham as telas de complexidade baixa e cara familiar | Tuch et al. 2012 [PR] ([link](https://research.google/pubs/the-role-of-visual-complexity-and-prototypicality-regarding-first-impression-of-websites-working-towards-understanding-aesthetic-judgments/)) |
| | 450 sites, 548 pessoas, 500 ms: a complexidade alta é a que mais derruba; a baixa é aceita como a média; há leve queda no extremo baixo; acima de 45 anos, prefere-se menos complexidade | Reinecke et al. 2013 [PR] ([PDF](https://kgajos.seas.harvard.edu/papers/reinecke13aesthetics.pdf)) |
| | A desordem é o excesso de itens ou a organização deles | Rosenholtz 2007 [PR] ([citado em PMC](https://pmc.ncbi.nlm.nih.gov/articles/PMC4528410)) |
| Beleza e usabilidade | Beleza e usabilidade percebida: r ≈ 0,59, mais que os fatores reais | Kurosu e Kashimura 1995 [PR] ([CHI'95](https://chi1995.chistatic.hosting.acm.org/proceedings/shortppr/mk_bdy.htm)); Tractinsky 1997 e 2000 [PR] |
| | O contrário também vale: a usabilidade ruim derruba a beleza depois do uso | Tuch et al. 2012 [PR] ([link](https://research.google/pubs/is-beautiful-really-usable-toward-understanding-the-relation-between-usability-aesthetics-and-affect-in-hci/)) |
| | Meta-análise (25 estudos, 3.025 pessoas): a estética melhora o desempenho pouco (g = 0,12) | Thielsch 2019 [PR] ([PDF](https://www.uni-muenster.de/imperia/md/content/owms/2019_thielsch_et_al.pdf)) |
| | 46,1% dos comentários de credibilidade falam do visual; o apelo se forma em 50 ms | Fogg 2003 [PR]; Lindgaard 2006 [PR] |
| Memória | O gráfico enfeitado: compreensão igual, lembrança melhor depois de 2 a 3 semanas (20 pessoas, amostra pequena) | Bateman et al. 2010 [PR] ([PDF](https://vis.csail.mit.edu/classes/6.859/readings/pdfs/Bateman-UsefulJunk.pdf)); Few critica [OP] |
| | Cor e objeto reconhecível aumentam a memorabilidade; o gráfico comum é o menos lembrado | Borkin et al. 2013 [PR] ([link](https://vcg.seas.harvard.edu/publications/20130101-what-makes-a-visualization-memorable)) |
| | O título com a mensagem melhora a lembrança; o pictograma não atrapalha a compreensão | Borkin et al. 2015 [PR] ([link](https://vcg.seas.harvard.edu/publications/20150101-beyond-memorability-visualization-recognition-and-recall)) |
| Especialista | O que ajuda o novato pode prejudicar o especialista | Kalyuga et al. 2003 [PR] ([link](https://ro.uow.edu.au/edupapers/136)) |
| | 24 analistas de segurança: a maior queixa é a tela opressiva na abertura; o pedido número um é o detalhe por clique | Riverside [PR] ([PDF](https://cs.au.dk/~elm/pdf/riverside.pdf)) |
| | Levantamento com 248 analistas de SOC: preferem contexto a um resultado solto, com a visão inicial curta e a expandida sob pedido | arXiv 2025 [PP] ([PDF](https://arxiv.org/pdf/2503.02065v2)) |
| | O Bloomberg esconde a complexidade nova atrás de uma interface estável | Bloomberg [GF] ([link](https://www.bloomberg.com/company/stories/how-bloomberg-terminal-ux-designers-conceal-complexity)) |
| Cor e atenção | Cor, tamanho e forma são percebidos em menos de 200 a 250 ms | Healey e Enns 2012 [PR] ([PDF](https://www.csc2.ncsu.edu/faculty/healey/download/tvcg.12a.pdf)) |
| | Para comparar valores: posição, depois comprimento, ângulo, área e, por último, cor | Cleveland e McGill 1984 [PR] |
| | Base neutra e cor só para o anormal: a detecção antes do alarme foi de 10% para 48% | ASM e NOVA Chemicals [GF] ([ABB](https://new.abb.com/power-generation/in-control/01-2016/the-key-to-operator-effectiveness)) |
| Painel | Os 13 erros de painel: falta de contexto (nº 2), tudo proeminente (nº 10), decoração inútil (nº 11), cor demais (nº 12), tela pouco atraente (nº 13) | Few [LR] ([PDF](https://www.perceptualedge.com/articles/Whitepapers/Common_Pitfalls.pdf)) |
| | Visão geral primeiro, zoom e filtro, detalhe sob demanda | Shneiderman 1996 [PR] |
| Tudo certo | O contêiner vazio confunde; diga o que ocupa o espaço e o caminho | NN/g [OP] ([link](https://nngroup.com/articles/empty-state-interface-design)) |
| | O estado vazio não pode parecer vazio nem negativo; a mensagem ilustrada comunica melhor | SAP Fiori [GF] ([link](https://www.sap.com/design-system/fiori-design-web/v1-139/foundations/best-practices/global-patterns/designing-for-empty-states)) |

**Lacunas:** não há estudo revisado por pares sobre painel para CISO, DPO ou auditor, nem sobre a tela de "tudo certo". Berlyne e o livro completo de Few foram lidos por fonte secundária, e os números do ASM não têm revisão por pares.

## 3. Onde está o valor do nosso modelo: o assistente "Criar uma regra"

O Renato chamou o assistente de sensacional. Ele foi aberto no S/4 em 26/11, e os 4 passos foram percorridos sem gravar (os prints estão em [docs/evidencias/2026-11-26-telas-as-is](../docs/evidencias/2026-11-26-telas-as-is/), `assistente-*.jpg`). O que ele tem, e qual achado da pesquisa cada coisa confirma:

| O que o assistente faz | Por que funciona (a pesquisa) | Como levar para as outras telas |
|---|---|---|
| **13 cartões ao mesmo tempo, e a tela é calma.** Todos com o mesmo esqueleto (ícone, nome de negócio, uma frase, a seleção), o mesmo tamanho e o mesmo peso. O único destaque é a seleção, uma borda azul | A desordem é a organização, não a quantidade (Rosenholtz); o destaque único (Few nº 10) | O cartão de regra de hoje tem cerca de 9 tipos visuais. Ele volta ao esqueleto do assistente, com o mesmo ícone da função, sem perder nenhum elemento rico |
| **Ícone em cada cartão e na barra de passos** | O objeto reconhecível ajuda a reconhecer e a lembrar (Borkin) | Cada regra, IA e caso com o ícone da sua categoria. O ícone já existe no catálogo das funções |
| **Escolher, nunca digitar.** As funções de negócio em vez de tabela | Reconhecer é mais leve que lembrar (NN/g H6) | Nenhum campo técnico na superfície |
| **Uma pergunta por passo, com nome de pergunta** ("O que a IA faz", "Quando vale", "O que acontece", "Nome e porquê") | Visão geral e passo a passo; o título que diz a coisa (Borkin 2015) | O título de cada tela é a pergunta dela |
| **A língua do comprador:** "como a segregação de funções do GRC" | Cara familiar (Tuch, prototipicidade) | Falar a língua do GRC e do SAP, nunca a de quem constrói |
| **O padrão seguro e os atalhos:** o contexto vazio vale sempre; "Fora do expediente (20h às 7h)", "O dia todo" | O padrão muda o comportamento (UIE, CISA) | As opções prontas no lugar dos campos |
| **"Como a regra fica":** a frase pronta e "nos últimos 7 dias teria pego 11 chamadas de 1 IA", com exemplos reais | Contexto no número (Few nº 2) e projeção (Endsley) | É o elemento mais rico. Todo número da tela com o seu contexto e o seu exemplo |
| **O botão principal só acende quando dá para concluir** | A visibilidade do estado (NN/g H1) | — |

**A lição central:** o assistente prova que o produto já sabe fazer a tela rica e calma. A diferença entre ele (9,4 na régua) e a lista de Regras (1,8) é de **organização e de conteúdo**, não de quantidade nem de riqueza.

## 4. O que muda na régua (a proposta enviada ao Roadmap)

- **E1 (até 4 blocos):** o bloco é o grupo que disputa o olho, e um grupo uniforme conta como um só. Os 13 cartões do assistente são 1 bloco. Nunca se tira o gráfico, o ícone ou a cor para cumprir o E1: a complexidade baixa não ganha da média (Reinecke).
- **E9 (silêncio):** o "tudo certo" é um estado com conteúdo, e não uma frase solta. Leva a ilustração do Fiori (IllustratedMessage), o que foi conferido, quando e o próximo passo, e mantém a tendência e os números do período em neutro.
- **E17 (já gravado pelo Roadmap):** a calma vem da uniformidade, com um esqueleto por tipo e um destaque por vez.
- **Um teste novo de "não empobrecer":** no to be, contar os elementos ricos (gráfico, número com ícone e contexto, cartão com ícone, cor de estado) contra o as is. Se cair sem motivo, reprova. O Roadmap já pôs isso como o critério C0.

## Histórico de versões

| Versão | Data | O que mudou |
|---|---|---|
| 1.0 | 26/11/2026 | A primeira versão: a pesquisa sobre riqueza e poluição, com as fontes; o valor do assistente "Criar uma regra"; a proposta para o E1 e o E9 |
