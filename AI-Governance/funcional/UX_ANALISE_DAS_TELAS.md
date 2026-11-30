# UX: o que a pesquisa diz, o double check e a poluição visual das telas de hoje

Entregável: A008

Versão 1.4 · 26/11/2026

A análise de experiência da conversa de funcional e arquitetura. Ela **não muda nada**: entende o que estamos construindo, do ponto de vista técnico e de processo, e diz onde a tela de hoje se afasta da pesquisa. A pesquisa é da conversa do Roadmap: [as dores reais e a resposta mínima](../docs/DORES_E_RESPOSTA_MINIMA.md), seções 3 a 5.

## 1. O que a pesquisa diz, em uma tabela

| Princípio | O número | A base |
|---|---|---|
| A primeira tela cabe na memória | 4 blocos: a nota, a tendência, até 3 ações, a prova | Memória de trabalho de cerca de 4 blocos (Cowan) |
| Padrão em vez de parâmetro | No máximo 5 ajustes visíveis no produto [Inferência] | Menos de 5% mudam uma configuração |
| Um número e as ações por impacto | 1 nota de 0 a 100; ações ordenadas pelo ganho | O Secure Score da Microsoft |
| Alerta só para a combinação perigosa | Cerca de 1 aviso imediato por pessoa por semana; o resto no resumo [Inferência] | A fadiga de alerta (35% a 63% ignorados) |
| A prova a um clique | 1 clique do número à prova, 2 até a linha original | Revelação progressiva (NN/g) |
| Um aprovador, só no alto impacto | 1 aprovador | Já decidido ("menos é mais") |
| A língua do usuário | Zero código de regra na tela | "A IA do João leu 4.000 CPFs", nunca "a L07 disparou" |
| Silêncio quando está tudo bem | O verde é uma frase | Só o alerta raro continua sendo lido |
| A forma | A sugestão era um app com 3 telas e cerca de 15 funcionalidades. **Superada pela decisão de 26/11** ([menos complexidade, não menos valor](../docs/decisoes/2026-11-26-menos-complexidade-nao-menos-valor-so-se-corta-o-que-nao-ger.md)): não se corta o que gera valor, corta-se a complexidade | 80% das funcionalidades raramente usadas (Pendo) |

## 2. O double check: eu concordo?

| Diretriz | Concordo? | Por quê, do ponto de vista técnico e de processo |
|---|---|---|
| 4 blocos na primeira tela | **Sim** | O motor e os objetos já entregam isso: a nota sai da saúde dos controles, e as ações saem das pendências abertas. Não falta dado, falta a tela |
| No máximo 5 ajustes | **Sim, e é o ponto que mais exige mudança.** Hoje a tela Regras expõe 39 regras, cada uma com interruptor, efeito, parâmetros e exceção | O motor por classe permite isso: as regras ligadas de fábrica viram o padrão, e o catálogo vai para a segunda camada sem perder nada |
| Uma nota de 0 a 100 | **Sim, com uma condição:** a fórmula tem de ser refazível na frente do auditor | O próprio estudo corta o mapa de calor por "precisão aparente". A nota só escapa disso se for a soma da saúde dos controles, que já é calculada e testada (CA07 dos objetos) |
| 1 aviso por semana | **Sim, e o S/4 mostra que hoje estamos longe.** Com a P02 ("usuário compartilhado", 3 pontos por chamada), uma IA que use o usuário de outra abre um caso a cada 4 chamadas. Na prova de 25/11, o RXTIEZZI somou 371 pontos em 24 horas | O mecanismo certo existe (o caso por pontos em 24 horas). Falta calibrar: os pontos e o limiar viram critério de aceite, medidos contra um dia de uso, antes do piloto |
| A prova a 1 clique | **Sim** | A evidência já está ligada ao achado, e o achado à chamada (os objetos). O clique é só a navegação |
| 1 aprovador | Sim | Já decidido |
| Zero código de regra | **Sim, sem ressalva. Hoje é violado nos dados, não só na tela** | Veja a seção 3: os textos vêm do catálogo (`ZAIG_REGRA-COMO`) com nome de tabela, de função e de regra |
| Silêncio quando está tudo bem | Sim | — |
| Cortar funcionalidade (1 app, 3 telas, cerca de 15) | **Não se aplica mais.** A decisão de 26/11 ([menos complexidade, não menos valor](../docs/decisoes/2026-11-26-menos-complexidade-nao-menos-valor-so-se-corta-o-que-nao-ger.md)) manda manter o que gera valor e cortar a complexidade | Pela arquitetura, isso cabe: com o motor e as lentes, a funcionalidade fica no motor, e a tela mostra pouco por vez. É o modelo que o Renato citou, o "Criar uma regra" com opções prontas que o cliente só ativa: as regras de fábrica ligadas, o catálogo a um clique |

**A minha conclusão:** concordo com as diretrizes de complexidade, e elas são coerentes com o que já está construído por baixo. A de cortar funcionalidade ficou superada pela decisão de 26/11. Dois números, "5 ajustes" e "1 aviso por semana", são inferência da pesquisa, não medida: viram meta a calibrar com o primeiro cliente.

## 3. A varredura das telas de hoje: a poluição visual

**Medida preliminar.** A conversa do Roadmap está fazendo a avaliação completa, tela por tela (heurísticas de Nielsen, diretrizes do Fiori, as screenshots e as imagens do Renato), em `docs/UX_PRINCIPIOS.md`. Quando ele sair, esta seção é refeita sobre a régua dele, para não termos duas réguas para as mesmas telas.

**Como medi:** contei os elementos de cada tela no XML do repositório (blocos, botões, filtros, diálogos, cores de estado) e li no S/4 o conteúdo que a tela Regras mostra, os 39 textos do catálogo (`evi_b11d7f1e…`). O XML conta o molde: numa lista, o molde se repete por linha, então a tela real é mais carregada que a conta.

| Tela | Blocos | Botões | Filtros e campos | Diálogos e abas | Cores de estado | Textos fixos |
|---|---|---|---|---|---|---|
| Painel | 10 (7 cartões, 2 tabelas, 1 gráfico) | 13 | 2 | 1 | 20 | 72 |
| IAs e agentes (6 views) | 14 | 46 | 26 | 19 diálogos, 4 abas | 59 | 207 |
| Regras | 12, e cada regra é um cartão (39 cartões na lista) | 28 | 18 | 10 diálogos, 3 abas | 17 | 85 |
| Investigação | 5 | 2 | 0 | 0 | 6 | 29 |
| Monitor | 16 (12 cartões, 3 gráficos, 1 tabela) | 20 | 7 | 3 abas | 14 | 67 |
| Central de Agentes | 22 (18 cartões, 4 tabelas) | 26 | 13 | 9 diálogos | 20 | 83 |
| Raio-X (Fiori elements) | O padrão da SAP: lista e objeto | Os do padrão | A barra de filtros do padrão | — | — | — |

**O que a tela Regras mostra por regra** (o print do Renato de 25/11): o ID (P07, L19), o título, o estado, o interruptor, o efeito com ícone, uma frase do efeito, o quadro "Por que existe" com a norma, "Como a porta confere", "Quebrada N vezes em 7 dias", "Última mudança" e os botões. São cerca de **10 informações por cartão, vezes 39 cartões: umas 390 informações num rolar só.**

**O conteúdo que fere "zero código na tela"** (lido no S/4):
- **A mesma frase repetida 19 vezes:** "Lida pelo Raio-X no Security Audit Log e na estatística do SAP, de hora em hora", nas regras L01 a L18. É ruído puro.
- **Código de regra dentro do texto:** a F01 diz "as regras L03, L04, L08 a L11, L13 a L16 e L18".
- **Nome técnico no texto:**
  - a L06 cita `RSAU*` e `SRAL*`;
  - a L11 cita `RFC_READ_TABLE`;
  - a L19 cita `ZAIG_EVID`, `ZAIG_CHAMADA`, `ZAIG_CH_FATO`, `ZAIG_CH_ACHADO` e `DBTABLOG`.
- **Texto sem acento na L19:** "Alguem", "Le", "alteracao", "evidencias".
- **O ID da regra em destaque** em cada cartão (P07, L19, E01), quando o usuário pensa pelo título.

### O score de limpeza visual

A régua vai de 0 a 10, contra os princípios da seção 1: blocos na primeira tela, ajustes visíveis, código técnico, repetição e a prova a um clique.

| Tela | Score | O que mais pesa |
|---|---|---|
| Investigação | **7** | Poucos blocos e uma pessoa por vez. Perde pelo texto de fórmula |
| Raio-X | **6** | O padrão Fiori elements é limpo, mas é tabela; não dá "as três ações" |
| Painel | **5** | 10 blocos para uma pergunta que pede 4; 20 cores de estado |
| Monitor | **4** | 16 blocos e 3 abas; repete números do Painel |
| Central de Agentes | **4** | 18 cartões, 26 botões, 13 campos |
| Regras | **3** | 39 cartões de 10 informações, a frase repetida 19 vezes, código e nome de tabela no texto |
| IAs e agentes | **3** | 46 botões, 26 campos, 19 diálogos: é a tela de configuração, e ela está na frente |
| **O conjunto** | **4,6** | Seis telas respondem às mesmas perguntas de lados diferentes: as chamadas aparecem no Painel, no Monitor e na Investigação |

## 4. A leitura de arquiteto: de onde vem a poluição

1. **Cada tela nasceu sozinha e mostra tudo o que sabe.** Não havia o motor comum, então cada tela leu o seu dado e o pôs na frente. Com os oito objetos, a tela pode mostrar só a ação e deixar o resto a um clique.
2. **O texto técnico vem do dado, não da tela.** O "Como a porta confere" é a coluna `COMO` do catálogo, escrita para quem constrói. A correção é de conteúdo, no catálogo e no DESCREVER de cada classe de regra (a frase para o usuário e a frase técnica em campos separados), e não de layout.
3. **Não existe primeira e segunda camada.** A configuração (as regras, os efeitos, os parâmetros, os acessos) está no mesmo plano que a operação (o que aconteceu, o que fazer). A pesquisa põe a configuração nos Ajustes escondidos.
4. **O ruído de alerta é de calibração, não de tela.** A P02 dispara em toda chamada de quem compartilha usuário. Na tela isso vira um caso atrás do outro, e nenhum layout conserta.

## 5. O que proponho, sem mudar nada agora

As diretrizes viram **critério de aceite de toda EF de tela**, a partir do passo 6, e a revisora confere no S/4 como confere o back end:
- até **4 blocos** na primeira tela;
- até **5 ajustes** visíveis no produto inteiro;
- **zero** ID de regra, nome de tabela ou de função no texto da tela;
- **1 clique** do número à prova;
- o verde é **uma frase**;
- **os pontos e o limiar calibrados:** no máximo cerca de 1 aviso imediato por pessoa por semana, medido num dia de uso real ou na rodada do atacante.

O conteúdo do catálogo (a frase repetida, os códigos, os acentos da L19) entra na EF da tela de regras. Ele também pode ser corrigido antes, como dado, se o Renato quiser.

## 6. Riqueza e excesso, elemento por elemento, nos prints reais

Os prints de 26/11 estão em [docs/evidencias/2026-11-26-telas-as-is](../docs/evidencias/2026-11-26-telas-as-is/). O primeiro to be desta conversa trocou a riqueza por texto e foi recusado ("ficou pior"; [a tela continua rica](../docs/decisoes/2026-11-26-a-tela-continua-rica-tira-o-excesso-nao-os-elementos-visuais.md)). A regra daqui em diante: **riqueza fica, excesso sai**. Riqueza é o que ajuda a ver de relance (gráfico, número com ícone, cor de estado, a frase do topo, o cartão com identidade). Excesso é o que se repete, o que ninguém consegue agir e o código técnico.

| Tela | Fica (é riqueza) | Sai ou muda (é excesso) |
|---|---|---|
| Painel | A frase do dia no topo; os 4 números com ícone e a comparação com o dia antes; o gráfico por hora; a lista das IAs com o selo de estado | A faixa vermelha quando a porta barrou (barrar é o controle funcionando: outra cor); a lista das IAs com rolagem própria dentro da página (ver todas, ou a página cresce); a subfrase do topo que repete os 4 números |
| Regras | A faixa com a frase; os números com ícone; o gráfico das barradas por dia; os 4 cartões de modelo com o selo "Ativo"; o cartão de regra com a borda de cor do estado (o efeito: barra, alerta, desligada) e o interruptor | O título explicando P, L e F; o número "2.101 achados no log" (ninguém age sobre ele); a lista de códigos "P01 · P02…" nos modelos; no cartão: "antes R01 da governança", "nos modelos ESSENCIAL…", "Como a porta confere" técnico, os parâmetros e o seletor de efeito abertos; a frase repetida em 19 regras; "Nenhuma quebra em 7 dias" em cada cartão; a caixa "Por que existe" vermelha quando não é alerta |
| IAs e agentes | Os 5 números com ícone; os cartões de IA com o ícone, o dono, o usuário técnico e a validade; o selo de estado; o botão "Conectar uma IA" | O título com duas perguntas; a frase longa do topo; o aviso amarelo do usuário compartilhado repetido dentro de cada cartão (ele já está no topo); o selo vermelho "Passou de uma regra" quando a porta barrou |
| Investigação | A lista de sujeitos com o selo; a frase do topo (é a melhor das quatro); os 4 números com ícone; os cartões de "o que pede atenção" com ícone e borda | Os códigos (P08, P16, P18) e os nomes de tabela (USR02, LFA1, BSEG, PA0008) no texto dos cartões; 7 de 8 sujeitos em "Alto" (é calibração do motor, não da tela) |

**A leitura:** o excesso de hoje é pouco no visual e muito no conteúdo. A maior parte sai mexendo no texto e na calibração, sem tirar nenhum gráfico, número ou cartão.

## 7. O to be por tela, rico e sem excesso

Feito junto com a conversa do Roadmap, sobre os prints reais e as referências ([UX_REFERENCIAS_VISUAIS](../docs/UX_REFERENCIAS_VISUAIS.md)), pela ciência ([UX_ESTUDO_RIQUEZA](UX_ESTUDO_RIQUEZA.md)) e pela régua ([UX_PRINCIPIOS](../docs/UX_PRINCIPIOS.md)). A regra: **nada rico sai, nada se repete.** Cada elemento leva o tipo: **[existe]** (já está na tela de hoje), **[visual]** (muda só a forma), **[texto]** (muda a frase) e **[novo]** (funcionalidade nova).

### Torre de Controle (o Painel)
1. **O cabeçalho:** a frase do dia, com ícone, em fundo neutro quando a porta barrou e laranja só quando pede alguém [existe, visual]. O período escrito uma vez (Hoje, 7 dias, 30 dias) [existe].
2. **A faixa de 4 números:** cada um com o número herói, uma linha que diz o que é, a variação em número absoluto ("−4 desde ontem"), um micrográfico de 24 horas e o filete de cor só no anormal. Clicar filtra (`NumericHeader`) [existe, visual]. A cor da tendência segue "bom ou ruim", e não "subiu ou desceu": "IAs fora da regra −4 desde ontem" é bom, então nunca vermelho (o contraexemplo da Cloudflare).
3. **"Pedem você":** até 3 itens no esqueleto do Agent 365 (ícone, frase de negócio, valor à direita, botão) [novo: a ação sugerida a partir do caso e da pendência, que já existem]. A IA que aparece aqui segue na lista "As IAs no período" só com a faixa de estado, sem repetir a frase: nenhum cartão repete outro (a regra da Overview Page).
4. **O gráfico por hora,** como hoje, com o ponto clicável [existe].
5. **As IAs no período:** até 5, com a faixa de estado e "5 de 9 · ver todas", sem rolagem dentro da página [existe, visual].

### Guardrails (as Regras)
1. **O cabeçalho:** "31 de 40 regras ligadas. Nesta semana a porta barrou 145 chamadas e 117 passaram com alerta." Os botões "Criar uma regra" e "Ativar um modelo" [existe, texto].
2. **4 números:**
   - Ligadas, 31 de 40, com o micrográfico de valor contra total (`HarveyBallMicroChart`);
   - Barradas, com a coluna de 7 dias em cor neutra (a barrada é o controle funcionando);
   - Com alerta;
   - Pedem atenção.
   Os "2.101 achados no log" vão para o Raio-X, onde há ação [existe, visual].
3. **Os modelos:** 4 cartões iguais, com ícone, nome, o micrográfico de valor contra total ("18 de 18 ligadas", `HarveyBallMicroChart`), uma frase, o estado e o botão. Sem a lista de códigos [existe, visual].
4. **Os temas** (Identidade, Onde, Dado, Volume, Log): cada cabeçalho com ícone, o valor contra total ("8 de 9 ligadas", `HarveyBallMicroChart`) e "1 pede atenção". A lista abre em "Pedem atenção" [existe, visual].
5. **O cartão de regra no esqueleto do assistente:**
   - o ícone da função e o título de negócio;
   - o interruptor junto com o estado ("[● ligada] Barra");
   - o sinal da semana com a coluna de 7 dias e o número em neutro;
   - "Por que existe" em uma linha, com a norma em cinza;
   - o menu "…" para a exceção e os ajustes.

   São 5 partes, como pede o E3; o ícone e o micrográfico não contam.
   
   Os parâmetros, "Como a porta confere", "antes R02" e "nos modelos…" vão para o detalhe, num painel lateral [visual, texto].
6. **A calibração:** o usuário compartilhado conta uma vez por IA [novo].

### IA e Agentes (IAs e agentes)
1. **O cabeçalho:** uma frase curta e o botão "Conectar uma IA" [existe, texto].
2. **4 contadores que filtram:** IAs ativas, Pedem você, Usuário de pessoa, Agentes do produto [existe, visual].
3. **O aviso do usuário compartilhado uma vez,** numa faixa com a ação em lote ("Criar os usuários técnicos") [existe, visual].
4. **As abas com contagem:** Conexões de IA, Nossos agentes [existe].
5. **O cartão de IA com o mesmo esqueleto:** o avatar com o ícone do tipo, o nome, o dono, a faixa de estado, "por onde entra" (porta ou por fora) e o estado em uma palavra. O acesso inteiro vai para o painel lateral [existe, visual].
6. **O "pode contra fez" no cartão,** num micrográfico de barra ("usou 4 de 12 tabelas") [novo no cartão, com dados que já existem: o "Pode" já está na ficha (Pode, Onde, Quanto) e o uso de 7 dias também].

### Raio-X (a Investigação)
1. **A lista de sujeitos** com o ponto de cor e uma palavra. Depois da calibração, só fica em "Alto" quem soma pontos de verdade [existe, novo: a calibração].
2. **A frase do topo,** como hoje: é a melhor das quatro [existe].
3. **4 números com "o normal dela" em cinza acima** (o estilo do Signavio): a mediana de 7 dias da própria IA, nunca "meta", para não inventar alvo [novo: o normal precisa ser calculado].
4. **O caminho:** pessoa → IA → o que a IA pediu (a ferramenta e a tabela) → dado sensível, em nós com ícone, em que só o nó que importa leva cor e cada um tem uma frase curta [novo, com dados que já existem: o usuário, a IA, a ferramenta, a tabela e a categoria do dado]. A porta grava a ferramenta e a tabela, não a transação SAP.
5. **"O que pede atenção":** até 4 cartões iguais, com ícone, frase de negócio e número. O código e a tabela vão para o detalhe técnico. Os botões "É esperado" e "Virar pendência", e o anterior e o próximo entre IAs [existe, texto, visual].

## Histórico de versões

| Versão | Data | O que mudou |
|---|---|---|
| 1.4 | 26/11/2026 | As sete correções do cruzamento com o Roadmap: o cartão de regra com 5 partes, a borda pelo estado, nada repetido entre cartões, a cor da tendência por bom ou ruim, o "normal dela" no Raio-X, o caminho pela ferramenta e pela tabela, o HarveyBall para valor contra total |
| 1.3 | 26/11/2026 | O to be por tela, rico e sem excesso, feito com o Roadmap, com o tipo de cada elemento |
| 1.2 | 26/11/2026 | Riqueza e excesso, elemento por elemento, sobre os prints reais; o to be que tirou a riqueza foi recusado |
| 1.1 | 26/11/2026 | A decisão "menos complexidade, não menos valor" supera o corte de funcionalidade; "5 ajustes" e "1 aviso por semana" marcados como inferência; a varredura vira medida preliminar até o UX_PRINCIPIOS.md |
| 1.0 | 26/11/2026 | A primeira versão: a pesquisa em uma tabela, o double check, a varredura das seis telas com o score (4,6 de 10), a origem da poluição e as diretrizes como critério de aceite |
