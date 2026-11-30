# A intuição e o produto dos apps

Entregável: A008

Versão 2.1 · 27/11/2026

Este documento é a análise de cada app, os quatro desenhados e os que faltam criar, em três perguntas:

1. **A dor:** o app resolve a dor de quem usa?
2. **O fundo:** o back end aguenta ser produto?
3. **A intuição:** quem vê a tela entende sem explicação?

A régua da intuição segue a [decisão de 27/11](../docs/decisoes/2026-11-27-intuitivo-e-ver-e-entender-sem-texto-que-explique.md): a tela se entende só de olhar. Texto que explica para que serve cada coisa conta contra.

As três notas (intuição, UX e fundo) estão no §3, medidas com a régua escrita a partir do estudo do Roadmap. O §1 e o §2 são a leitura da Validação, com o que se vê nos prints de [docs/evidencias/2026-11-26-telas-v2](../docs/evidencias/2026-11-26-telas-v2/) e o que a [aprovação](APROVACAO_DAS_QUATRO_TELAS.md) §9.2 provou do back end.

## 1. Os quatro apps desenhados (a V2)

| App | A dor | O fundo | A intuição |
|---|---|---|---|
| **Torre de Controle**: "Estou bem?" | **Atende.** O gestor vê numa frase se está bem e, logo abaixo, o que pede ele | Bom. A conta é feita no banco. Falta o que vale para todos (a autorização própria, a instalação por request e o idioma) | **A melhor das quatro.** A frase vermelha e o "Pedem você" se entendem sozinhos. **O que fere:** "Ações fora da regra 48,3%" (o que é uma ação?); "Chamadas" e "porta" são palavras nossas; a linha "números de…, atualizados de hora em hora" explica em vez de mostrar; "3 casos abertos e 0 pendências abertas" repete o que a lista já mostra |
| **Raio-X**: "O que aconteceu?" | **Atende, e é a dor mais valiosa:** quem, por qual IA, chegou a qual dado, com um caso que se fecha | **O mais forte:** o caso por pontos, a pior janela de 24 h, o caminho e o ciclo inteiro (as cinco classificações, a pendência e a evidência) | **A mais fraca das quatro.** Há texto explicando quase todo bloco: "IAs e pessoas com atividade nos últimos 7 dias, do mais arriscado…", "Quem, por meio de qual IA, chegou a qual dado…", "Por que importa:", "Cada cartão é um tema…", "Do mais recente para o mais antigo…". São 7 ou mais blocos. A história em uma frase grande, no topo, é ótima; o resto precisa perder metade do texto |
| **IA & Agentes**: "O que existe e quem entra?" | **Atende:** o inventário, com dono, por onde entra e o que pode contra o que fez | Bom depois da conta no banco e do pedido pelo RAP | **Média.** Três faixas de aviso empilhadas (vermelha, laranja e amarela) competem entre si. O cartão tem 7 linhas, e "Mais vezes: pediu uma tabela ou objeto fora…" é uma frase para ler, não para ver. "Usuário de pessoa ou compartilhado" é jargão. As abas "Conexões de IA" e "Nossos agentes" pedem explicação: qual a diferença entre IA e agente? |
| **Guardrails**: "O que vale?" | **Atende** quem configura | **Bom:** o motor de regras é a parte mais sólida do produto | **Média.** "Na porta / No log / Por fora" são três conceitos que só nós sabemos. "Um modelo liga um conjunto de regras de uma vez" explica em vez de mostrar. Os modelos têm frases longas. Quarenta regras é muito para o olho, e o filtro "Pedem atenção" salva. O painel lateral é bom |

**A navegação entre eles:**
- **O que é bom:** os quatro apps são quatro perguntas. A Torre e a IA & Agentes levam ao Raio-X da IA certa.
- **O que fere:**
  - O vocabulário. O usuário precisa aprender cerca de dez palavras nossas: porta, chamada, barrada, alerta, achado, caso, pendência, evidência, exceção, modelo e IA-dia. Esse é o maior inimigo da intuição, maior que qualquer tela.
  - Não há como ir de um app a outro sem voltar ao launchpad.
  - Hoje há 8 tiles, da V1 e da V2, com nomes diferentes para a mesma pergunta ("Visão geral" e "Torre", "Investigações" e "Raio-X"). Isso se resolve no merge.

## 2. Os apps que faltam criar (do [catálogo](../docs/CATALOGO_DOS_APPS.md))

| App | A dor | A recomendação | Por quê |
|---|---|---|---|
| **Evidências**: "Consigo provar?" | **Real, e é a de quem compra.** O auditor e o compliance precisam provar que o controle operou | **Criar agora, pequeno.** As evidências por período, a evidência ligada às normas que ela prova, o pacote do auditor e o papel só de leitura. Ficam para depois a assinatura do período, o relatório ao conselho e o resumo escrito pela IA | O fundo já existe: a `ZAIG_EVID`, validar, reprovar e congelar. É o app que transforma o que fazemos em prova, e sem ele a auditoria pede planilha |
| **Pendências**: "O que falta fazer?" | Real, mas a Torre já responde ("Pedem você", com o painel lateral) | **Não criar um app.** O "Minhas pendências" vira um filtro da Torre. Campanhas de revisão e aprovação com risco ficam para outra onda | [Menos é mais](../docs/decisoes/2026-11-25-menos-e-mais-sem-segundo-aprovador-e-sem-virar-um-novo-grc.md): um app a mais é mais um lugar para o usuário procurar a mesma coisa |
| **Privacidade**: "Estou dentro da LGPD?" | Real para o encarregado de dados, mas o catálogo pede relógios, formulário da ANPD, RIPD e atendimento ao titular: é virar uma OneTrust | **Só o que só nós vemos:** "o que a IA leu de dado pessoal" (a porta e o log já têm) e "o QAS tem gente de verdade?". Entra como uma visão dentro do Raio-X e da IA & Agentes, não como um app | O resto é produto de outra empresa. Quantos clientes compram governança de IA no SAP para ter o relógio da ANPD? |
| **Monitor de ambientes**: "Meus ambientes estão iguais?" | Real: a diferença de configuração entre DEV, QAS e PRD | **Segunda onda** ([a decisão](../docs/decisoes/2026-11-27-o-monitor-de-ambientes-entra-na-segunda-onda-e-roda-no-dev-l.md)). Ele roda no DEV e lê o QAS e o PRD | — |

## 3. A régua e as notas (27/11/2026)

O estudo do Roadmap está pronto ([UX_ESTUDO_INTUICAO](../docs/UX_ESTUDO_INTUICAO.md) 1.0), com a régua candidata no §5. Ele confirma as cinco hipóteses do §1 (§6 do estudo), com um ajuste: a hora da leitura escrita como dado ("há 12 min") informa e não conta contra.

### 3.1 A régua da intuição (I1 a I9)

Os critérios são os do estudo, e cada um vale 0, 1 ou 2 no print da primeira tela.

| # | O critério | Peso | Por que esse peso |
|---|---|---|---|
| I1 | Nenhuma frase que explica | **2** | É a regra do Renato: o texto que explica conta contra |
| I2 | Nenhuma palavra nossa para aprender | **2** | O estudo confirma que é o maior inimigo: intuitivo é familiar |
| I3 | A resposta em 5 segundos | **2** | É o teste mais barato de intuição |
| I4 | A ação principal no primeiro clique | 1 | — |
| I5 | A cor diz o estado, com uma palavra e numa escala só | 1 | — |
| I6 | Todo número tem comparação | 1 | — |
| I7 | A próxima ação onde o olho para | 1 | — |
| I8 | A relação é desenhada, não descrita | 1 | Onde a tela não mostra relação, vale 2 |
| I9 | O vazio, o erro e a hora da última leitura | 1 | — |

**A nota de intuição** é a soma dos pontos com peso, dividida por 2,4 (o máximo é 24, que dá nota 10). **O limiar** é 8: abaixo disso, o app não vai para o merge (critério A9 da aprovação).

**Como ela convive com as outras réguas:**
- A **C0** continua eliminatória: nada rico sai.
- A **E7**, "o glossário de cinco palavras", mede o mesmo que a I2. Na nota vale a I2, e a E7 é a lista de palavras que a I2 usa.
- **Sem explicação não quer dizer sem rótulo.** O rótulo, o título, o status e o dado não contam contra (Wiedenbeck; o Fiori não aceita a cor sozinha).
- **A ajuda, quando houver, abre sob demanda.** Ela serve ao novato e pesa no gestor que abre o app todo dia, pela reversão de expertise.

### 3.2 As três notas de cada app

A intuição foi medida nos prints da V2 de 26 e 27/11 ([docs/evidencias/2026-11-26-telas-v2](../docs/evidencias/2026-11-26-telas-v2/)). O I9 vem do código e do teste local, porque a tela com o serviço desligado espera o login. O fundo usa a régua P1 a P10 da [aprovação](APROVACAO_DAS_QUATRO_TELAS.md) §9.2: OK vale 2, Lacuna 1 e Bloqueia 0, e a soma se divide por 2,0. É o estado de 27/11 à tarde, depois dos itens 1 a 7 e do P10. Essa conta troca a nota de produto que eu dava a olho.

| App | Intuição | UX (C0 a C17) | Fundo (P1 a P10) |
|---|---|---|---|
| Torre de Controle | **7,9** | 9,0 | 7,0 (era 5,0) |
| Raio-X | **5,4** | 9,0 | 7,5 (era 5,6) |
| IA & Agentes | **5,4** | 8,5 | 6,5 (era 6,1) |
| Guardrails | **4,2** | 8,5 | 6,5 (era 5,6) |

**A leitura:** a tela é rica (a UX vai de 8,5 a 9), mas só a Torre chega perto de se entender sozinha. As outras três explicam com texto e usam palavras nossas. Nenhuma passa no fundo, porque a instalação por request ainda bloqueia as quatro, e a IA & Agentes também bloqueia no P10: a aba de agentes nunca executou. A intuição é de 26/11 e só muda medindo as telas de novo, depois do estudo profundo.

### 3.3 A intuição critério a critério

| | I1 explica (×2) | I2 palavras nossas (×2) | I3 5 s (×2) | I4 ação | I5 cor | I6 comparação | I7 fila | I8 desenho | I9 vazio/erro/hora | Pontos |
|---|---|---|---|---|---|---|---|---|---|---|
| **Torre** | 1: "O selo diz o estado; o nome abre o Raio-X da IA" | 1: porta, "ações fora da regra", "IAs fora da regra" (sinônimos que a E7 proíbe) | 2: a frase vermelha | 2: a ação no item de "Pedem você" | 1: o filete laranja dos números não tem palavra | 2: "−2 desde ontem", "de 7" e a linha | 2 | 2 (não se aplica) | 2: a hora à vista; o vazio e o erro estão no código | **19** |
| **Raio-X** | 0: "IAs e pessoas com atividade nos últimos 7 dias…", "Quem, por meio de qual IA…", "O gatilho… compara…", "Por que importa:" | 0: porta MCP, foto, pontos, limiar, gatilho, "o normal dela" | 2: a frase grande com "Crítico" | 1: "Atualizar a investigação" no topo compete com a decisão do caso, que fica embaixo | 1: o laranja quer dizer "Médio" e também "Risco alto" | 2 | 1: a lista é ordenada, mas a ação não está no item | 2: o caminho desenhado | 2: "foto de há 22 h" | **13** |
| **IA & Agentes** | 0: "No log, não dá para separar o que a pessoa fez do que cada IA fez…" | 0: porta, agentes do produto, fila do Investigador, "usuário de pessoa" | 2: "7 IAs ativas; 3 pedem você, 1 com caso crítico" | 1: "Conectar uma IA", "Pedir os usuários técnicos" e "Investigar", todos em azul | 1: três faixas (vermelha, laranja e amarela) e o azul de "Barrada" é o mesmo do selo "IA de prova" | 1: "3 com caso aberto" e "7 IAs com o aviso" não comparam | 2: "Investigar" no cartão | 2: o "pode contra fez" desenhado | 2 | **13** |
| **Guardrails** | 0: "Um modelo liga um conjunto de regras de uma vez" e a frase de cada modelo | 0: porta, log, por fora, modelo, IA-dia | 1: a frase do topo responde, mas não tem a cor do estado | 1: "Criar uma regra", "Ativar um modelo" e três "Ativar" | 2 | 2: "18 de 18", "10 de 19" | 1: a ação está no menu "…" | 1: "Na porta / No log / Por fora" são nomes, sem desenho de onde a regra age | 1: a hora da leitura não está à vista | **10** |

### 3.4 O que mais sobe a nota

1. **As palavras (I2), nas quatro telas, e a que mais pesa.** Ponha no ar o glossário de cinco palavras da E7 (barrada, alerta, escondido, caso, pede você) e tire as nossas. Sem isso, nenhuma tela passa de 8. "Porta" e "por fora" pedem um nome do mundo do cliente. É decisão do Renato, porque é o vocabulário do produto. [A ESCLARECER: o glossário da E7 vira regra, e qual nome substitui "porta"?]
2. **As frases que explicam (I1).** Saem do Raio-X, da IA & Agentes e do Guardrails. O que for preciso abre sob demanda, num ícone de ajuda, e não fica na tela.
3. **Uma ação principal por tela (I4).** No Raio-X, a decisão do caso sobe para o topo. Na IA & Agentes, só "Conectar uma IA" fica em azul cheio. No Guardrails, só "Criar uma regra".
4. **Uma escala de cor (I5).** O laranja é só "atenção" em todas as telas, e o azul é só "barrada". Na IA & Agentes, sai a terceira faixa.
5. **O Guardrails desenha onde a regra age (I8).** Um desenho pequeno da IA entrando no SAP, com a regra em cada ponto, no lugar de "Na porta / No log / Por fora".

## Histórico de versões

| Versão | Data | O que mudou |
|---|---|---|
| 1.0 | 27/11/2026 | A primeira análise: a dor, o fundo e a intuição dos quatro apps desenhados e dos que faltam criar, e a recomendação para cada app novo |
| 2.0 | 27/11/2026 | A régua da intuição (I1 a I9, com peso e limiar 8) e as três notas de cada app: intuição, UX e fundo, critério a critério, e o que mais sobe a nota |
| 2.1 | 27/11/2026 | O fundo pela régua P1 a P10 (dividida por 2,0), com o estado de 27/11 à tarde |
