# O desenho da página do projeto

Versão 2.14 · 29/11/2026

A página única do AI Governance ([a decisão](../../docs/decisoes/2026-11-26-uma-pagina-so-para-o-projeto-e-nada-de-artefato-por-pedido.md)) é gerada dos `.md` pelo `montar6.py` e pela casca `shell6.html`, e publicada em https://claude.ai/artifact/1C3VELFUCJHS9t6TqPEPE1. Este arquivo diz **como ela se organiza**; o conteúdo continua só nos `.md` de cada assunto.

O pedido (26/11, depois da versão 34): "o site é ruim de navegação, de clareza... tem que ter tudo do que estamos construindo... daria 15 sites, mas o foco é ser um... ta muito ruim em organização, em visual". A página passa pela nossa própria régua ([UX_PRINCIPIOS](../../docs/UX_PRINCIPIOS.md)).

## As áreas e as abas

| Área | A pergunta | As abas | O visual no topo | Fonte |
|---|---|---|---|---|
| Início | Onde estamos e o que vem? | — | A nota com barras por camada, o próximo passo, os três números de "onde estamos", o norte em linha do tempo e um cartão por área | ROADMAP, AUDITORIA |
| O produto | O que estamos construindo, para quem? | A dor · Os apps · Por dentro · O desenho · A Central de agentes · Onde rodam os agentes · A tese · Como mostrar · O que não fazemos | Os cartões de pergunta, os 8 apps clicáveis, o diagrama, a fórmula | ROADMAP, AGENTES_A_CENTRAL, AGENTES_ONDE_RODAM |
| As telas | Como as telas devem ser? | Para aprovar · Hoje e a proposta · A intuição · A régua · Por que assim | A decisão das versões (a V1 fica, a V2 nasce ao lado) e os 4 apps com o estado da aprovação; a galeria das 4 telas com a nota de limpeza; os princípios em cartões; as 10 regras da ciência e os 10 gestos dos pares em cartões | APROVACAO_DAS_QUATRO_TELAS (as tabelas inteiras, app por app, com a caixa de aprovação), UX_ANALISE_DAS_TELAS, UX_PRINCIPIOS, UX_ESTUDO_RIQUEZA, UX_REFERENCIAS_VISUAIS |
| O caminho | O que está feito e o que vem? | O norte · Feito e radar | A linha do tempo dos 6 passos; a matriz como mapa de calor (peça × camada) | ROADMAP, MATRIZ_FEITO_E_RADAR |
| A prova | Quanto vale hoje, e o que falta? | A nota · O que corrigir · Os riscos | O mapa de calor da nota (o que foi construído × camada); os itens a corrigir em cartões | AUDITORIA_DE_PRODUTO, ROADMAP |

## As regras do desenho

- **Um visual no topo de cada aba; o texto atrás de um clique** (um quadro que abre). Nenhuma aba é o `.md` corrido.
- **A lista "**título.** texto" do `.md` vira cartão**; a tabela de nota vira mapa de calor; a tabela de ✅ ⏳ 🟡 ⬜ vira grade de cor com o símbolo.
- **Um esqueleto de cartão** e a cor só para o estado (verde provado, laranja em andamento, cinza no papel).
- **Cada dado em um lugar só:** a nota mora na área A prova e aparece resumida no Início; "Onde estamos" e a matriz são a mesma aba.
- **O menu é uma barra de 5 áreas** no topo, e as abas da área logo abaixo. Nada de lista lateral de 16 itens.
- **Cada aba diz de qual `.md` e versão saiu.**

## O aceite

- [x] A ficha da régua aplicada à página: **8,3 de 10** e o C0 em 2 (26/11, a IA, a ficha abaixo). A revisão pode refazer.
- [x] Toda aba abre com um visual: cartões, diagrama, mapa de calor ou linha do tempo (26/11, a IA, conferido no navegador).
- [x] As 5 áreas e as 16 abas renderizam sem erro no desktop (26/11, a IA, `show()` em todas). O celular segue os quebra-linhas de 900 px; não foi conferido num aparelho.
- [ ] O print real e a maquete das telas continuam no link publicado (a revisão confere).

**A ficha aplicada (26/11)**, só os critérios que se aplicam a uma página de projeto:

| Critério | Nota | Por quê |
|---|---|---|
| C0 Não empobrecer | 2 | Toda aba abre com visual; nada rico saiu (a maquete e o print das telas continuam) |
| C1 Grupos acima da dobra | 1 | O Início tem 5 grupos (nota, próximo passo, onde estamos, o norte, as áreas); as abas, até 4 |
| C2 Uma pergunta | 2 | Cada área tem a sua pergunta no topo; cada aba, um título que responde |
| C3 Superfície curta e uniforme | 1 | Um esqueleto de cartão em todas as abas; os cartões da ciência e da régua ainda têm 3 a 5 linhas de texto |
| C4 A prova perto | 2 | Cada aba diz o `.md` e a versão, a um clique |
| C7 Cor | 2 | A cor diz o estado ou a nota; a legenda está na própria aba |
| C9 A língua do usuário | 1 | Restam códigos de item (A014) e nomes técnicos em algumas linhas do `.md` |
| C11 Aviso uma vez | 2 | A nota aparece no Início (resumo) e na Prova (detalhe), sem repetir a explicação |
| C13 Contadores | 2 | Cada número do Início leva à lista dele (a coluna certa de "Feito e radar") |
| **Soma** | **15 de 18** | **8,3** |

## Histórico de versões

| Versão | Data | O que mudou |
|---|---|---|
| 1.0 | 26/11/2026 | 16 páginas num menu lateral (o `montar5.py`) |
| 2.0 | 26/11/2026 | 5 áreas com abas, o Início e os `.md` virando visual; o pedido do Renato depois da versão 34 |
| 2.1 | 26/11/2026 | A aba "Para aprovar" em As telas: o documento de aprovação da Validação, app por app, com o print, as tabelas inteiras, as perguntas e a caixa (marcada no `.md`, nunca na página) |
| 2.2 | 26/11/2026 | A aprovação 1.1: os quatro apps em "Aprovado, em construção como V2"; a decisão das versões no topo da aba; a resposta do §7 em cada pergunta; o botão "V1 × V2", que põe os prints lado a lado quando chegarem em `docs/evidencias/<data>-telas-v2/` (publicados como `telas-v2/*.jpg`) |
| 2.3 | 26/11/2026 | A aprovação 1.2: o §9 (a conferência da V2) em cada app, com a nota, o que melhorou e o que ajustar; os cartões em "V2 no ar, nota X, falta o teste dos botões"; os prints V1 × V2 de 1568 px (a V1 do mesmo dia é `v1-<nome>.jpg`, a V2 pelo prefixo do app, o topo primeiro) e o launchpad com a seção "Versão 2"; a aba abre no V1 × V2 |
| 2.4 | 27/11/2026 | A aprovação 2.0: o veredito do §9 no topo da aba (a tela está certa, o produto ainda não), com as duas notas por app; os cartões em "Tela X · Produto Y"; o §9.1 em cada app; a régua P1 a P9 do §9.2 como mapa de calor (Bloqueia, Lacuna, OK), com um veredito por critério até a tabela ganhar coluna por app; a ordem do §9.4 em cartões e o radar do §9.3 num quadro |
| 2.5 | 27/11/2026 | A aprovação 2.2: o §9.5 como diagrama DEV → QAS → PRD (as três camadas do dado: a de fábrica sobe por workbench, a configuração nasce no DEV e sobe por customizing, o dado do sistema fica), as camadas e o que a tela faz ao gravar por mandante (SCC4) em cartões, e a decisão de 27/11 com a frase do Renato. A régua P1 a P9 por app (2.1) já estava na versão 41 |
| 2.6 | 27/11/2026 | A aba "A intuição" em As telas, gerada do UX_ESTUDO_INTUICAO: os 7 achados em cartões, os 12 gestos dos apps que se entendem só de olhar, a régua candidata I1 a I9, a hipótese da Validação contra o estudo e os 9 porquês |
| 2.7 | 27/11/2026 | As três notas da Validação (INTUICAO_E_PRODUTO_DOS_APPS 2.0, §3): na aba A intuição, as notas por app (intuição, UX e fundo, com o limiar 8 da intuição), o mapa de calor I1 a I9 por app com o que pesou em cada célula e o "O que mais sobe a nota"; na aba Para aprovar, os cartões, o topo e o quadro de cada app em "Intuição · UX · Fundo" |
| 2.8 | 27/11/2026 | O estudo profundo da Validação (UX_ESTUDO_INTUICAO_PROFUNDO 1.0) na aba A intuição, antes do estudo 1.0: a resposta direta, as oito coisas que mais sobem a intuição em cartões, o que muda na régua (I1 a I12) com a ação em cor, e as marcas de evidência e os §5, §8 e §9 em quadros. A casca ganhou o `<meta charset="utf-8">`; a pré-visualização local passa a ser o servidor `aig-roadmap` do `.claude/launch.json` |
| 2.9 | 27/11/2026 | A aba "Onde rodam os agentes" em O produto, gerada do AGENTES_ONDE_RODAM: a resposta em cartões, o diagrama do parecer em dois tempos (dentro do SAP; só a chamada à IA sai), os passos em cartões, os sete caminhos como mapa de calor (OK, Lacuna, Bloqueia), os seis agentes no desenho e o resto em quadros |
| 2.10 | 29/11/2026 | A aba "A Central de agentes" em O produto, gerada do AGENTES_A_CENTRAL: a frase (o agente é uma ficha), os diagramas das quatro peças, do caso que vira parecer (só o passo da chamada sai do SAP), dos quatro blocos do contexto e da construção com a volta ao teste; a governança em cartões e a maquete da ficha do Revisor de acessos |
| 2.11 | 29/11/2026 | A aba "A Central de agentes" passa a mostrar o AGENTES_A_CENTRAL 2.0 inteiro, seção por seção, com um índice de atalhos e o desenho com os objetos de verdade (o job com o step user, o motor, o destino SM59); saem as quatro peças e os diagramas abstratos. A página passa a renderizar bloco de código e sublista de 2 espaços |
| 2.12 | 29/11/2026 | A aba "A Central de agentes" mostra o AGENTES_A_CENTRAL 3.0, o desenho para construir. As maquetes das sete telas, no estilo do Fiori (Horizon), com os números em vermelho que batem com a tabela embaixo, e quatro desenhos: os servidores, o caminho do DEV ao PRD, a execução mensagem a mensagem e os estados. Entram onde o documento marca `<!-- tela:... -->` e `<!-- desenho:... -->`. Sai o desenho antigo do topo. O texto da aba usa a largura toda, e o índice de atalhos não herda mais o estilo do menu lateral |
| 2.13 | 29/11/2026 | A aba "A Central de agentes" mostra o AGENTES_A_CENTRAL 3.1: os desenhos novos da fila (quem põe o caso na fila), da observação, do que vai na ordem e do que é de cada sistema, de onde o parecer aparece, do que já existe e se reaproveita e da migração; a maquete da bancada; a tela 6 passa a ser o Caso no Raio-X V2; as maquetes falam IA & Agentes, Caso e ZAG_<ID> |
| 2.14 | 29/11/2026 | O AGENTES_A_CENTRAL 3.2: a maquete da bancada mostra só Casos fechados pela tela e o acerto por grupo ("é problema" e "não é problema"), com o aviso de quando o somado engana; a observação pede o mínimo e a meta por grupo; os cartões e o aviso mostram os dois números |
