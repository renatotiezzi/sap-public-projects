# O mapa do AI Governance

Entregável: A008

Versão 8.7 · 26/11/2026

Nota do produto: 5,3 de 10 · 26/11/2026, média por camada · [a auditoria de produto](AUDITORIA_DE_PRODUTO.md) (versão 3)

O mapa diz o que estamos construindo, para quem, o que gera valor, onde estamos com prova e qual é o próximo passo. A IA cuida dele e o atualiza a cada entrega ([a decisão](decisoes/2026-11-25-o-codigo-escrito-por-ia-entra-no-nucleo-o-mapa-do-produto-pa.md)). Desde a versão 7.0, ele parte do [catálogo dos apps](CATALOGO_DOS_APPS.md): sete apps, um por pergunta, com as funcionalidades estudadas no GRC da SAP e no mercado. A versão 6.0 trouxe o [estudo das frentes](ESTUDO_DAS_FRENTES.md): o produto governa o ambiente, não só a porta ([a decisão](decisoes/2026-11-25-o-produto-governa-o-ambiente-nao-so-a-porta-as-frentes-do-es.md)). A nota do produto vem da [auditoria de produto](AUDITORIA_DE_PRODUTO.md), feita por quem não construiu, e muda a cada revisão. Ele é a fonte da [página do mapa](https://claude.ai/artifact/1C3VELFUCJHS9t6TqPEPE1): cada seção `##` vira uma página do menu, e a primeira tabela de cada seção vira o desenho da página. Os documentos de cada peça estão no [README](../README.md).

## A dor

**O gerente de SAP não sabe o que acontece no SAP dele.** As IAs entram com o usuário de uma pessoa ou com um usuário técnico, e no log aparece só o nome da pessoa. E o risco não depende só de quem entra: o mesmo dado está protegido em PRD e exposto num QAS copiado de PRD, com SAP_ALL para os consultores. Quando a auditoria, o encarregado de dados (DPO) ou a diretoria pergunta, ele não tem o que mostrar.

| A pergunta | Hoje, sem o produto | O que responde | Estado |
|---|---|---|---|
| Que IA está no meu SAP, por qual caminho, e isso é permitido pela SAP? | Ninguém sabe. No log, a IA aparece como a pessoa; a política de API da SAP de 2026 proíbe agentes fora dos caminhos que ela endossa | Os caminhos de cada agente: qual IA, por onde (Joule, MCP, RFC, OData, Eclipse), com que volume, e se o caminho é endossado | Parcial |
| O que ela leu, e o que saiu do SAP? | A IA herda tudo o que o usuário dela pode | As Regras: o acesso por categoria de dado, o CPF escondido, o teto por dia, o registro de cada chamada. Ainda com furo: o CPF escrito com espaço escapa | Parcial |
| O meu QAS tem gente de verdade? | A cópia de PRD é mascarada só na hora, quando é; ninguém confere depois | A varredura do dado pessoal real fora de PRD | Falta |
| Que código a IA escreveu, e alguém revisou? | Nada separa o código feito por IA do código feito por gente | O código escrito por IA: o que cada IA criou ou mudou, em qual ordem, com qual chamado, e se passou pela checagem de segurança | Falta |
| A produção esteve aberta, e quem mexeu? | A SCC4 mostra só a última mudança; o resto se perde | A linha do tempo da produção: as janelas abertas, as edições diretas, o debug que muda valor e a ação da IA no mesmo eixo | Falta |
| Meu SAP está blindado contra ataque? | A SAP publica dezenas de notas de segurança por mês; o atacante explora em dias, e a empresa leva semanas para aplicar | Cyber Security: as notas que valem para este SAP, as usadas e exploradas primeiro, a superfície exposta e o ataque por IA no log | Falta |
| Estou dentro da LGPD, e consigo provar? | Semanas juntando print e planilha; o incidente tem 3 dias úteis para ser comunicado | A lei por ambiente, artigo por artigo, com a prova e a força de cada achado, e o relógio do incidente | Falta |

**Quem compra:** o gerente de SAP ou de TI que quer liberar a IA sem perder o controle, o diretor de segurança (CISO), o encarregado de dados (DPO) e a auditoria interna. **O que o produto vende:** o "sim, pode usar IA no SAP, com controle", e a prova de que o SAP inteiro está em ordem, não só a porta. **Sem vender medo:** a ANPD aplicou uma única multa até hoje (R$ 14.400); o argumento forte é o atenuante de 20% na multa para quem tem programa de governança, que o produto demonstra todo dia ([o estudo](ESTUDO_DAS_FRENTES.md)).

## O produto

Oito apps no launchpad do SAP do cliente, cada um com um nome de peso e uma única pergunta do usuário como subtítulo ([a decisão dos nomes](decisoes/2026-11-25-os-apps-ganham-nomes-de-peso.md)): Torre de Controle, IA & Agentes, Guardrails, Raio-X, Central de Ação, Escudo LGPD, Cofre de Evidências e Cyber Security ([o estudo da cibersegurança](CIBERSEGURANCA_NO_SAP.md) e [a decisão](decisoes/2026-11-25-o-oitavo-app-se-chama-cyber-security.md)), e oito objetos que o comprador do GRC da SAP já conhece, iguais em todos eles. O desenho vem do [catálogo dos apps](CATALOGO_DOS_APPS.md), que estudou o GRC da SAP, os GRCs de mercado (ServiceNow, Vanta, Drata, Hyperproof), as plataformas de privacidade (OneTrust, Purview), as de governança de IA e as ferramentas de segurança SAP (SecurityBridge, Onapsis, Pathlock), com a fonte de cada ideia. Nenhuma dessas ideias é exclusiva; **o exclusivo é onde elas rodam**: dentro do S/4, onde se vê ao mesmo tempo o que a IA fez e em que estado estava o sistema. Oito apps, e não os mais de dez produtos do GRC da SAP, porque a queixa número um do GRC é a complexidade: cada pessoa usa dois ou três apps, e o launchpad mostra só os do papel dela.

| App | A pergunta | Para quem | O que muda em relação a hoje |
|---|---|---|---|
| Torre de Controle | Estou bem? | Diretoria, CISO, DPO, gerente de SAP | Ganha a nota única, a prontidão por norma e as cinco coisas que mais pesam |
| IA & Agentes | O que existe e quem entra? | Gerente de SAP, dono de cada IA, CISO | O "IAs e agentes" de hoje cresce para terceiros, caminhos de entrada, sistemas e saídas de dado |
| Guardrails | O que vale? | Segurança, gerente de SAP, DPO | Ganha a saúde do controle, a simulação no histórico e as regras de uso |
| Raio-X | O que aconteceu? | Analista de segurança, gerente de SAP | Junta a Investigação e o Raio-X numa linha do tempo só |
| Central de Ação | O que falta fazer? | Todos (cada um vê as suas) | Novo: a caixa única de corrigir, aprovar, revisar e renovar |
| Escudo LGPD | Estou dentro da LGPD? | DPO/encarregado, jurídico | Novo: a lei por ambiente, os relógios do titular e do incidente |
| Cofre de Evidências | Consigo provar? | Auditor interno e externo, compliance | Novo: uma evidência para várias normas, pacote do auditor, assinatura do período |
| Cyber Security | Meu SAP está blindado? | CISO, Basis, gerente de SAP | Novo: as notas de segurança da SAP cruzadas com o uso real, a exploração de verdade, o dado pessoal e o caminho de cada IA; a superfície exposta e a postura contra a régua da SAP; o ataque por IA no próprio log |

| Objeto | Em uma frase | Como o comprador do GRC chama | Estados que aparecem na tela |
|---|---|---|---|
| Identidade | Quem age no SAP: uma IA, um agente, um usuário técnico, um usuário de terceiro, sempre com um dono humano | Usuário, Firefighter ID; a SAP já fala em "identidades humanas e de IA" ([SAP Connect 2026](https://www.sap.com/topics/events/connect/innovation-news-guide-2026)) | Gerenciada, Descoberta, Suspensa, Vencida |
| Controle | O que a empresa promete que acontece, com dono e saúde (ex.: "nenhuma IA escreve em produção sem aprovador nomeado") | Controle (Process Control), controle mitigador | Saudável, Em risco, Crítico |
| Regra | A verificação que o produto roda sozinho, na porta da IA, no log do SAP ou no estado do ambiente, e que mantém o controle de pé | Regra do rule set, regra de negócio do monitoramento contínuo | Observando, Alertando, Escondendo, Barrando |
| Risco | O que pode dar errado, com probabilidade e impacto, antes e depois dos controles | Risco de acesso (segregação de funções, ação crítica), risco do Risk Management | Célula do mapa de calor; inerente, residual, alvo |
| Caso | Quando uma regra dispara sobre uma identidade: uma ocorrência a olhar, com gravidade e linha do tempo | Alerta (Business Integrity Screening, Threat Detection), investigação | Novo, Em análise, Fechado como esperado, Virou pendência |
| Pendência | Algo que alguém tem de fazer, com dono, prazo e o passo sugerido: corrigir, aprovar, revisar, renovar | Issue e plano de remediação (Process Control), "My Findings" (Audit Management) | No prazo, Vence esta semana, Vencida |
| Exceção | O aceite temporário e aprovado de um risco, com motivo, dono e data de fim; o acesso de emergência é uma exceção curta | Controle mitigador com "válido de/até"; o "Compliant with Exception" da ServiceNow | Vigente, Vence em breve, Vencida, Sem prova |
| Evidência | A prova guardada e travada: o que se leu, de onde, quando, por qual regra, e para quais normas ela serve | Evidência, papel de trabalho, sign-off | Coletada, Validada, Congelada no período |

| App | Funcionalidade | O que o usuário vê e faz | Só nós, dentro do SAP | Hoje | Complexidade | Onda |
|---|---|---|---|---|---|---|
| Torre de Controle | Números de 1, 7 e 30 dias | IAs ativas, chamadas, fora da política, barradas, entradas por fora, com gráfico | Os números vêm da porta e do log do próprio SAP, não de um conector | Já temos | — | Hoje |
| Torre de Controle | Nota única com faixas e tendência | Um número de 0 a 100, a cor da faixa, a seta contra 30 dias; o clique abre o que compõe a nota | A nota soma três fontes que ninguém junta: a porta da IA, o log do SAP e o estado do ambiente | Parcial | Média | 1 |
| Torre de Controle | Prontidão por norma | Uma barra por norma com o % de controles saudáveis; a norma ainda não começada aparece em cinza, não em vermelho | Cada controle é testado por um sinal lido no SAP, não por questionário | Novo | Média | 1 |
| Torre de Controle | Mapa de calor do inerente ao residual | Os riscos na matriz probabilidade por impacto, com a seta de onde estavam antes dos controles | O residual cai só quando a regra de fato barrou na porta (a prova, não a declaração) | Novo | Média | 2 |
| Torre de Controle | Indicadores de risco com faixa de gatilho | "% de chamadas de IA sem aprovador", "CPFs lidos por IA por dia", "acessos de emergência no mês", cada um com verde, amarelo e vermelho; passar do limite abre uma pendência | Calculados das chamadas reais da IA no SAP | Parcial | Baixa | 2 |
| Torre de Controle | Conformidade e uso efetivo por IA | Duas notas por IA: riscos sem tratamento e quanto do acesso ela de fato usa ("usa 12% do que pode") | O "pode" sai da autorização real do SAP e o "fez" do log | Novo | Média | 2 |
| Torre de Controle | As cinco coisas que mais baixam a nota | Lista curta com o ganho de pontos de cada correção e o botão para a pendência | A correção proposta é uma ação no próprio SAP | Novo | Baixa | 1 |
| Torre de Controle | Visão por papel | O DPO abre na lente de privacidade, o gerente de SAP na de sistemas, a diretoria na de risco; cada um vê só o que a autorização dele permite | Usa os papéis do próprio SAP, sem cadastro de usuário à parte | Novo | Baixa | 2 |
| Torre de Controle | Calendário regulatório | Faixa com as datas duras (31/03 relatório ao conselho do BCB; 31/12/2027 fim da manutenção do GRC 12; 02/12/2027 alto risco do AI Act), cada uma ligada às regras que preparam para ela | Cada data aparece com o quanto o cliente já cumpre | Novo | Baixa | 2 |
| Torre de Controle | Resumo semanal em vez de e-mail por item | Um e-mail por semana para a diretoria e um por dia para quem tem pendência; só o crítico avisa na hora | — | Parcial | Baixa | 2 |
| IA & Agentes | Cadastro da IA com dono, validade, usuário técnico e acesso por função | A ficha com o dono obrigatório e a data de fim; sem dono, a IA não liga | O acesso é dado por função de negócio e vira autorização real do SAP | Parcial | — | 2 |
| IA & Agentes | Assistente "Conectar uma IA" com classificação de risco | Perguntas simples (para quê, que dados, quem é o dono) que dão Alto, Médio ou Baixo; o Alto vai a um aprovador antes de ligar | O assistente sugere o acesso já sabendo quais funções e dados existem naquele SAP | Parcial | Média | 2 |
| IA & Agentes | Suspender e restaurar com um clique | Um botão vermelho na ficha; a IA para na hora e volta com outro clique, tudo registrado | A suspensão vale para o usuário do SAP, inclusive por caminhos fora da porta | Parcial | — | 2 |
| IA & Agentes | Descobertas e gerenciadas | A IA que entrou por fora aparece em "Descobertas" com o que fez; o gerente adota (dá dono e regras) ou bloqueia | A descoberta lê o próprio SAP (a regra F01), não a rede | Parcial | Baixa | 1 |
| IA & Agentes | Pode fazer contra o que fez | Duas colunas por IA: o que a autorização permite e o que ela usou em 90 dias; o produto propõe tirar o que nunca foi usado | Lido da autorização e do log do SAP; vira menor privilégio proposto | Novo | Média | 1 |
| IA & Agentes | Nota de confiança e desvio | Um número por IA e o aviso quando ela foge do próprio normal (horário, volume, objetos novos) | O normal da IA é medido em objetos de negócio do SAP | Parcial | Média | 2 |
| IA & Agentes | Por onde cada IA entra | No diagrama dos caminhos, cada IA com o caminho, o volume e o selo "endossado" ou "a confirmar" pela política de API da SAP | O tráfego que não passa pela nuvem da SAP, visto de dentro do S/4 | Novo | Média | 1 |
| IA & Agentes | Quanto a IA custa em licença SAP | Na aba "Quanto custa", os documentos criados por aquela IA nos tipos cobráveis, o valor estimado e o aviso antes do teto | Cada documento atribuído à IA que o criou, pelo registro da porta | Novo | Média | 2 |
| IA & Agentes | Revisão periódica do dono | A cada 6 meses o dono responde "esta IA ainda é necessária e com este acesso?"; sem resposta, a IA é suspensa | A revisão já mostra o "pode contra fez" | Novo | Baixa | 2 |
| IA & Agentes | Terceiros e operadores com acesso a dado pessoal | Aba com usuários de fábrica, AMS, consultoria e IAs de terceiros: validade aberta, sem revisão, sem registro de operador | O acesso do terceiro cruzado com o dado pessoal real fora da produção | Novo | Baixa | 2 |
| IA & Agentes | Sistemas: DEV, QAS e PRD em cartões | Um cartão por sistema com quatro perguntas em verde ou vermelho; o clique leva ao achado | Lido direto, sem Solution Manager nem Cloud ALM | Novo | Média | 2 |
| IA & Agentes | Para onde vai o dado | O mapa das conexões para fora: destino, país, se guarda senha, que dado pessoal pode passar, incluindo as chamadas a modelos de IA | Cada saída ligada ao dado pessoal que de fato passou e à IA que o levou | Novo | Média | 2 |
| IA & Agentes | Os agentes do próprio produto | Aba com o Investigador e os demais, governados pelas mesmas regras que os de fora | O produto se governa com a própria régua, o que é a melhor demonstração dela | Parcial | Média | 2 |
| Guardrails | Catálogo único de regras | Uma lista só, com as regras da porta da IA (P01 a P18), do log do SAP (L00 a L18) e da IA por fora (F01) | A mesma regra vale na porta e no log | Já temos | — | Hoje |
| Guardrails | Modelos prontos | Ligar "LGPD" ou "Financeiro" com um clique e começar no dia um | O conteúdo é SAP: funções, documentos e dados de negócio | Já temos | — | Hoje |
| Guardrails | Regra criada pela tela, por função e contexto | Escolher "pagar fornecedor" e "fora do horário" em vez de listar objetos técnicos | As funções vêm do próprio SAP | Já temos | — | Hoje |
| Guardrails | Categorias de dado achadas pelo SAP, com confiança | Cada categoria (CPF, conta bancária, saúde) com o nível de confiança e o porquê (formato, dígito verificador, nome do campo) | O contexto é o significado do campo no SAP, sem copiar o dado para fora | Parcial | Média | 2 |
| Guardrails | Efeito barrar, alertar, esconder, mais o modo observar | Um seletor por regra; o "observar" registra sem incomodar ninguém | Esconder o campo no ponto de saída do SAP, antes de o dado ir ao modelo | Parcial | Baixa | 1 |
| Guardrails | Simular no histórico antes de ligar | "Teria barrado 37 chamadas de 4 IAs"; a lista de cada uma; ligar só depois de ver | O histórico é a porta e o log do próprio SAP | Novo | Média | 1 |
| Guardrails | Saúde do controle em três cores | Saudável, Em risco ou Crítico, com a frase do porquê ("sem prova há 40 dias") | A prova é coletada sozinha no SAP, o que mantém o controle "atualizado" sem esforço | Novo | Média | 1 |
| Guardrails | Regras de uso, não só de teto | Volume máximo por IA por dia; IA barrada ao ler dado pessoal real fora da produção; escrita em produção só com aprovador nomeado; máscara conforme a finalidade | A decisão por campo, ambiente e volume dentro do S/4, para qualquer IA | Parcial | Média | 1 |
| Guardrails | A IA nunca passa do humano que a acionou | Uma regra padrão ligada: o acesso efetivo é o que a IA tem e o humano tem ao mesmo tempo | Conferido na autorização do SAP no momento da chamada, já agora | Novo | Média | 2 |
| Guardrails | Elevação temporária da IA (o "firefighter" da IA) | A IA pede mais acesso com motivo e prazo; um humano aprova; a sessão fica gravada e vai à revisão do dono | O mesmo ciclo que o comprador já conhece, aplicado à IA | Novo | Alta | 3 |
| Guardrails | Aprovação humana antes da ação de risco | A IA para e pede; o dono aprova ou recusa pelo celular; sem resposta, a ação não acontece | A ação esperando é um documento do SAP, que o aprovador vê como vê no dia a dia | Novo | Alta | 3 |
| Guardrails | Ferramenta travada à versão aprovada | Se a descrição de uma ferramenta da IA muda, ela volta a pedir aprovação | — | Novo | Baixa | 2 |
| Guardrails | Portão do código escrito por IA | O código que entrou por IA leva um selo e passa pela checagem de segurança antes de liberar o transporte; a tela compara a taxa de achados da IA com a humana | Saber qual código veio de IA e medir quanto do código da casa ela escreveu | Novo | Média | 2 |
| Guardrails | Modelo pronto da reforma tributária | Ligar o pacote: quem mudou o fiscal em produção, se passou pelo QAS, se as notas da reforma estão iguais nos três sistemas | A mudança fiscal ligada ao ambiente aberto e à ação da IA | Novo | Média | 3 |
| Guardrails | Exceções com validade e renovação reaprovada | A exceção mostra dono, motivo, fim e o controle compensatório; vencida, o controle volta a valer; renovar exige nova aprovação | A exceção só vale se a prova de que o controle compensatório rodou estiver no SAP | Parcial | Baixa | 2 |
| Guardrails | Silenciar o ruído conhecido e medir o alarme falso | Marcar "esperado em DEV" e ver, por regra, quanto do que disparou foi fechado como esperado | — | Novo | Baixa | 2 |
| Guardrails | Política em português que vira regra | O DPO escreve "nenhuma IA lê salário fora do RH"; a IA do produto rascunha a regra; um humano revisa, simula e liga | O rascunho já usa as funções e os dados que existem naquele SAP | Novo | Média | 3 |
| Guardrails | Conteúdo atualizado com revisão | "Atualização disponível no modelo LGPD: 3 regras mudam, a nota vai cair 4 pontos"; aceitar ou adiar | — | Novo | Baixa | 2 |
| Raio-X | Raio-X: casos por usuário e dia com gravidade | O log do SAP lido de hora em hora vira uma lista curta de casos, não milhares de linhas | Roda dentro do SAP, sem levar o log para fora | Já temos | — | Hoje |
| Raio-X | Dossiê da IA | Linha do tempo das chamadas, objetos tocados, "o que está construindo" | Os objetos são documentos de negócio do SAP, não chamadas genéricas | Já temos | — | Hoje |
| Raio-X | A lupa | Ligar o registro completo só para um suspeito, por um prazo, sem ligar para todos | Feito no próprio SAP, com o custo de disco só onde precisa | Já temos | — | Hoje |
| Raio-X | Uso anormal medido contra o próprio normal | O caso diz "esta IA leu 8 vezes mais que a média dela, fora do horário" | O normal medido em objetos de negócio | Parcial | Média | 2 |
| Raio-X | Caso que soma sinais fracos | Três sinais pequenos (horário, volume, dado sensível) somam pontos e viram um caso forte; o caso mostra a conta | Sinais da porta, do log e do ambiente na mesma conta | Novo | Média | 2 |
| Raio-X | Motivo, categoria e fechamento em um clique | Fechar o caso simples com "esperado" e o motivo; ver o tempo médio de tratamento e quanto cada regra acerta | O motivo de fechamento volta à regra como medida de alarme falso | Novo | Baixa | 2 |
| Raio-X | Linha do tempo da produção | Faixa com as janelas em que a produção ficou aberta, as edições diretas de dados, a depuração que mudou valor e as ordens que pularam o QAS, no mesmo eixo das ações da IA; sem histórico possível, o aviso em vermelho | Ninguém junta abertura, edição direta e ação da IA ligadas ao dado afetado | Novo | Baixa | 1 |
| Raio-X | Revisão da sessão de emergência | O dono recebe a sessão gravada da elevação, revisa o que foi feito e aprova ou abre pendência | A sessão da IA é gravada inteira, inclusive o que ela leu | Novo | Média | 2 |
| Raio-X | Nome protegido no caso | O analista vê "Usuário 47"; o nome só aparece para quem tem autorização, com motivo registrado | Protege o empregado investigado, que também é titular na LGPD | Novo | Média | 3 |
| Raio-X | Pergunte ao Investigador | O agente do produto resume o caso, cita cada evidência e sugere o próximo passo; quem decide é o analista | O resumo cita objetos e documentos do SAP | Parcial | Média | 2 |
| Raio-X | Mandar o caso à central de segurança | O caso grave segue para a central de segurança da empresa com um botão, ou sozinho | — | Novo | Baixa | 2 |
| Central de Ação | Pendência com dono, prazo e passo de correção | Cada achado vira um cartão com o que fazer, até quando e por quê | O passo é escrito em termos do SAP do cliente | Novo | Média | 1 |
| Central de Ação | Correção pronta para aprovar | "Tirar da IA X as 14 funções que ela não usa em 90 dias", "expirar o acesso do terceiro Y"; um aprova, o produto executa e registra | A correção é uma ação real no SAP, com a trilha dela | Novo | Alta | 3 |
| Central de Ação | Fecha com a prova | A pendência fecha com a prova; quem corrigiu pode fechar; a verificação automática fecha sozinha quando consegue. "Outra pessoa confere" é uma opção da empresa, desligada de fábrica ([menos é mais](decisoes/2026-11-25-menos-e-mais-sem-segundo-aprovador-e-sem-virar-um-novo-grc.md)) | — | Novo | Baixa | 1 |
| Central de Ação | Minhas pendências | O dono de uma IA no negócio vê só o que é dele, em linguagem de negócio | Aparece no launchpad que ele já usa | Novo | Baixa | 2 |
| Central de Ação | Aprovação com o risco na frente do aprovador | O pedido de nova IA ou de exceção já mostra o que ela vai poder, o que a simulação encontrou e o risco | O risco é calculado no SAP de verdade, não num espelho | Novo | Média | 2 |
| Central de Ação | Campanhas de revisão | "Revisão semestral das IAs": cada dono atesta as dele; o gestor revisa os terceiros; a tela mostra o progresso | A campanha mostra o uso real de cada acesso | Novo | Média | 2 |
| Central de Ação | Renovar, com prova de que o compensatório rodou | A exceção que vence pede renovação; a que não tem prova do controle compensatório vira alerta | A prova é lida no SAP | Parcial | Baixa | 2 |
| Central de Ação | Escalonamento e resumo diário | Um resumo por dia; a vencida sobe ao gestor depois de X dias; nunca um e-mail por item | A pendência nunca se apaga, só se fecha com motivo | Novo | Baixa | 1 |
| Escudo LGPD | A lei por ambiente | A matriz artigo por ambiente com cor, frase de prova e selo de força; o clique abre a leitura feita, a data e quem corrige | A célula é preenchida por leitura do SAP, não por questionário | Novo | Média | 2 |
| Escudo LGPD | O QAS tem gente de verdade? | Por sistema: se recebeu cópia da produção, se houve embaralhamento depois, quantos CPFs com dígito verificador válido existem e se coincidem com a produção; o resultado diz "real" ou "pseudonimizado, ainda dado pessoal", nunca "anonimizado" sem prova | Verificação contínua depois da cópia, cruzada com "a IA leu dado real neste QAS"; a comparação usa a impressão digital do dado, que nunca sai de nenhum sistema | Novo | Média | 1 |
| Escudo LGPD | As proteções do SAP estão ligadas e cobrindo o quê? | O registro de leitura de dado pessoal, o log de segurança e as regras de retenção e bloqueio, por sistema: o que está ligado, o que cobre, o que chegou desligado depois do transporte | A comparação entre DEV, QAS e PRD e a ligação com o que a IA leu sem registro | Novo | Baixa | 1 |
| Escudo LGPD | O que a IA leu de dado pessoal | Por IA e por finalidade: quais categorias de dado pessoal, quanto e em qual sistema. Não diz de qual pessoa: o produto não grava o titular lido ([a decisão](decisoes/2026-11-25-o-produto-nao-grava-de-qual-pessoa-a-ia-leu-os-dados.md)); quem quiser esse rastro usa o Read Access Logging da SAP | Vem da porta e do log, com a categoria achada pelo SAP | Parcial | Média | 2 |
| Escudo LGPD | Relógio do incidente com o formulário pronto | A contagem de 3 dias úteis a partir da data em que se soube; o formulário da ANPD já com a categoria dos dados, o total de titulares nas atividades afetadas e as medidas em vigor; o registro de 5 anos de todos os incidentes, comunicados ou não | A categoria, o total de titulares nas atividades afetadas e as medidas saem do sistema afetado; o número de titulares que a IA leu não, porque o produto não grava o titular lido | Novo | Média | 1 |
| Escudo LGPD | Atendimento ao titular com relógio de 15 dias | O pedido entra, o produto junta o que o SAP tem daquela pessoa, inclusive o que está bloqueado, e o relógio conta. O que a IA leu dela só aparece se o cliente usa o Read Access Logging da SAP | Mostra o bloqueado, que nenhuma ferramenta de fora vê | Novo | Alta | 3 |
| Escudo LGPD | Transferência internacional por destino de IA | Cada modelo de IA com o país e o mecanismo do art. 33 a documentar; aviso quando dado pessoal foi para fora sem as cláusulas-padrão | O dado pessoal que de fato saiu, por destino | Novo | Média | 2 |
| Escudo LGPD | Registro das operações e RIPD montados do SAP | Um rascunho do registro do art. 37 e do RIPD com o que o SAP de fato trata: processos, dados, saídas e usos de IA, com os de alto risco (RH, crédito) marcados | O registro sai do sistema e se atualiza quando o SAP muda, em vez de entrevista | Novo | Alta | 3 |
| Escudo LGPD | Exposição em reais | Simulador com o faturamento, a gravidade e o atenuante de 20% por programa de governança; ao lado, o histórico real das sanções e o aviso de que a regra está em revisão | O atenuante pede demonstrar o programa, e o produto é essa demonstração contínua | Novo | Baixa | 2 |
| Cofre de Evidências | Registro de cada chamada da IA | A trilha completa: quem, qual ferramenta, que dado, qual decisão | Guardada no próprio SAP auditado | Já temos | — | Hoje |
| Cofre de Evidências | Uma evidência, várias normas | O diagrama de ligações e, por norma, a lista do que cada sinal prova (SOX, ISO 27001, ISO 42001, AI Act, BCB, PCI, LGPD) | As ações da IA entram como evidência de controle | Novo | Média | 2 |
| Cofre de Evidências | Pacote do auditor por controle e período | Um clique gera o pacote no formato que o auditor pede, com a lista da SOX ou a não conformidade da ISO | A prova não precisa sair do SAP para ser lida | Novo | Média | 2 |
| Cofre de Evidências | Acesso de leitura para o auditor | O auditor entra no launchpad do cliente, vê só o período e a norma dele, comenta | Papel de leitura do próprio SAP | Novo | Baixa | 2 |
| Cofre de Evidências | Evidência travada e avaliador separado | Depois do veredito, a evidência não se apaga; quem valida não é quem coletou | — | Novo | Baixa | 2 |
| Cofre de Evidências | Assinatura do período | Donos, gestores e diretoria confirmam que os controles operaram; o período congela | A assinatura cobre também os controles da IA | Novo | Média | 3 |
| Cofre de Evidências | Atestação do dono para o controle manual | Um questionário curto ("o controle operou neste trimestre?"); a resposta negativa abre pendência | — | Novo | Baixa | 2 |
| Cofre de Evidências | Retenção do próprio registro por norma | O registro guardado pelo tempo que cada norma pede (no mínimo 6 meses pelo AI Act, 5 anos pelo BCB e para incidentes) e eliminado depois, porque também guarda dado pessoal | — | Novo | Média | 3 |
| Cofre de Evidências | Relatório ao conselho | O relatório anual (o do BCB vence em 31/03) montado da nota, da tendência, dos riscos e das pendências vencidas | Os números vêm do SAP, sem planilha | Novo | Média | 3 |
| Cofre de Evidências | Resumo da auditoria escrito pela IA | A IA do produto rascunha o resumo a partir das evidências e dos achados, com cada frase citando a prova; um humano revisa | As citações apontam para evidências do SAP | Novo | Média | 3 |
| Cyber Security | Relógio do Patch Day | Contagem até a segunda terça do mês. Depois dela, o dia do ciclo de cada nota que se aplica ("dia 15 de 43") contra a meta interna (por exemplo, explorada e exposta em 72 horas, alta em 30 dias) | O relógio conta só as notas que valem para este SAP e para quando a nota entra ou o patch virtual liga | Novo | Baixa | 1 |
| Cyber Security | O boletim do mês, já filtrado | No Patch Day, o boletim chega sozinho: "39 itens, 11 valem para os seus componentes, 4 usados, 1 explorado" | O filtro usa o componente e a versão lidos no próprio sistema, sem Solution Manager nem Cloud ALM | Novo | Baixa | 1 |
| Cyber Security | Selo "explorada de verdade" | Selo vermelho na nota com CVE no KEV ou com exploração relatada por CERT; a ordenação passa à frente do CVSS | O selo é público; o valor está em juntá-lo ao uso e à exposição | Novo | Baixa | 1 |
| Cyber Security | Aplicada, falta ou aplicada com passo pendente | Por sistema, o estado de cada nota lido do assistente de notas e, nas que pedem configuração depois, a conferência do passo | "Aplicada e efetiva" conferida lá dentro, inclusive o parâmetro que a nota pede depois | Novo | Média | 1 |
| Cyber Security | Usado e vulnerável, ou instalado sem uso | Cada nota aberta responde "foi chamado nos últimos 30 dias? por quem? de dentro ou de fora?". O que ninguém usa vira "desligar", não "parar o sistema" | A estatística de workload que o produto já lê de hora em hora, sem Solution Manager | Novo | Média | 1 |
| Cyber Security | Postura contra a Security Baseline, por área | Barras por área com a faixa e o nível do controle (Crítico, Padrão, Estendido); o clique abre o item, o valor encontrado, o esperado, a régua de origem e o passo | Leitura contínua, explicada em português. O gateway que o EarlyWatch deixa no máximo amarelo vira vermelho quando a regra é trivial e a porta tem uso de fora | Novo | Média | 1 |
| Cyber Security | Superfície exposta | O sistema no centro e as portas em volta: serviços web ativos e quantos sem chamada em 90 dias, funções remotas abertas sem a proteção de chamadas remotas ligada, gateway com regra trivial ou em modo de simulação, usuários padrão com senha conhecida, as IAs conectadas | Cada porta com o uso real ao lado, que é o que decide entre fechar e proteger | Novo | Média | 1 |
| Cyber Security | DEV, QAS e PRD lado a lado | A mesma configuração nos três sistemas, com o desvio em destaque ("log de segurança ligado no PRD e desligado no QAS que tem CPF real") e a data da mudança | O desvio ligado ao dado pessoal real fora da produção, que o Escudo LGPD já mede | Novo | Média | 2 |
| Cyber Security | Falha que alcança dado pessoal | "Esta falha alcança a tabela de parceiros com 1,2 milhão de CPFs": a nota sobe na fila e o DPO recebe o achado | As categorias de dado (CPF, CNPJ, telefone) que o Escudo LGPD já reconhece no próprio SAP | Novo | Alta | 2 |
| Cyber Security | O que cada IA alcança | Na ficha de cada IA: as ferramentas, as funções e serviços do SAP que elas tocam, as notas abertas nesse caminho e o privilégio efetivo. A IA que entra fora da porta aparece como achado de ataque | A porta MCP sabe o que cada IA chama. Nenhum fornecedor tem esse lado | Novo | Média | 1 |
| Cyber Security | Regras de ataque tipo SAPMAP | Regras prontas no Raio-X: comando de sistema operacional disparado pelo SAP, usuário criado direto nas tabelas, transporte fora da janela, varredura de serviços web, IA nova entrando por fora. Cada regra passa pela simulação no histórico antes de ligar | Detecta dentro do sistema, sem levar o log para fora, e separa a IA legítima da porta da que chega pelo MCP do atacante | Novo | Média | 1 |
| Cyber Security | Patch virtual que vira pendência | Para a nota que não entra já: o controle que fecha a porta até o patch (desligar o serviço web, travar a função remota, bloquear o usuário, cortar a ferramenta da IA), com dono, prazo e data de fim na Central de Ação. Quem aplica não fecha, e o fechamento exige a prova | O controle é uma ação no próprio SAP e na porta da IA, com aprovação e trilha, e vale como exceção com validade | Novo | Média | 1 |
| Cyber Security | Código Z vulnerável | Lista curta do código da casa com padrão perigoso (função remota sem checagem de autorização, comando de sistema operacional com entrada de fora, consulta montada com texto externo), ordenada pelo uso real | O padrão cruzado com o uso: a função Z remota, sem checagem e chamada de fora, sobe ao topo | Novo | Média | 2 |
| Cyber Security | Código escrito por IA | O mesmo exame com o selo do código que veio de IA, e a taxa de achados da IA contra a humana | Saber qual código veio de IA, pela porta | Novo | Média | 2 |
| Cyber Security | O que não enxergamos daqui | Cartão cinza fixo com Java, Portal, Web Dispatcher, SAProuter, HANA e BTP, e as notas do mês que caem ali | A honestidade como regra: nunca pintar o cenário inteiro de verde | Novo | Baixa | 1 |
| Cyber Security | Versão do kernel e da biblioteca de telas | Kernel e biblioteca UI5 do servidor comparados com as faixas de versão das notas | — | Novo | Média | 2 |
| Cyber Security | Pergunte ao Investigador | "Por que esta nota está vermelha?" O agente do produto explica em português, cita cada sinal e recomenda; não executa | A resposta cita sinais do próprio SAP, e o Investigador é uma IA governada pelo mesmo app | Novo | Média | 2 |
| Cyber Security | Enviar à central de segurança | O caso de ataque e a nota explorada seguem para o SIEM da empresa | O app vira a fonte enriquecida, não o concorrente | Novo | Baixa | 3 |
| Cyber Security | Banco de dados HANA | Senha, auditoria e privilégios críticos do banco | — | Novo | Alta | 3 |

O acesso por função vale hoje só na porta (o papel do SAP não é gerado), e a suspensão fora da porta só rodou em simulação: os dois estão como "Parcial" ([o fit-gap](../funcional/FIT_GAP_DO_MAPA.md)). Simular no histórico, o modo observar e o conteúdo atualizado com revisão dependem da [especificação do motor de regras](../funcional/EF_MOTOR_DE_REGRAS.md). **Menos é mais** ([a decisão](decisoes/2026-11-25-menos-e-mais-sem-segundo-aprovador-e-sem-virar-um-novo-grc.md)): o AI Governance não vira um novo GRC, cheio de regras, etapas e aprovações. Mudar uma regra não pede segundo aprovador. Cada funcionalidade nova passa por uma pergunta: quantos casos de verdade precisam disso? As funcionalidades do catálogo que só servem a poucos casos ficam nas ondas de baixo, e saem se ninguém pedir.

**Por baixo, um motor e várias lentes** ([a opinião de produto](../funcional/TEMOS_X_MAPA.md)): os sensores leem o SAP (a porta, o Raio-X, o ambiente e, depois, a segurança), o conhecimento diz o que o dado é, as regras disparam e os objetos guardam o que elas produzem; cada app é uma lente sobre os mesmos objetos. Uma área nova é um sensor novo, um pacote de regras e uma lente, e é assim que o Cyber Security pode virar uma segunda área sobre o mesmo motor. **Onda** diz a prioridade dentro de cada lente: "Hoje" é o que já existe no S/4 de teste (construído, não usado); a onda 1 vem primeiro dentro da lente; a ordem do produto está no norte. As normas (LGPD, SOX, ISO 27001, ISO 42001, AI Act, BCB, PCI) não são um app: são lentes sobre os mesmos controles.

## Por dentro

Como cada app funciona por dentro do S/4, o que já é possível e o que depende do cliente ou de uma decisão. Cada linha resume uma pesquisa com fontes (documentação da SAP, sites dos fornecedores e fóruns) em `docs/apps/`, e a visão única, com as peças comuns e as decisões consolidadas, está em [Os apps por dentro](APPS_POR_DENTRO.md). A conclusão: **o produto cabe dentro do S/4**; o difícil é a prova (o registro que não perde linha), executar no SAP do cliente sem brigar com as ferramentas de identidade dele, e o conteúdo que só nós mantemos (o mapa das normas, o Patch Day nota a nota).

| App | Por dentro, em uma frase | Possível agora | Depende | Documento |
|---|---|---|---|---|
| IA & Agentes | Um cadastro das conexões de IA com patrocinador humano, o pedido de usuário ao Basis, o modelo de cada um dos nossos agentes e a aprovação da escrita da IA pelo My Inbox | Conectar uma IA, suspender, as descobertas, escolher o modelo por agente, aprovar a escrita por workflow | O Basis aprovar o usuário; um servidor de autorização para "em nome de quem usa"; uma conta SAP AI Core para o modelo da SAP | [IA & Agentes por dentro](apps/IA_E_AGENTES.md) |
| Guardrails | O motor de regras com o ciclo de vida da regra (rascunho, observar, ligar, versão, volta atrás), sem segundo aprovador, a simulação no histórico e a saúde do controle | Observar, simular as regras da porta, versão, a ferramenta travada à versão aprovada | As ferramentas de escrita da porta, para a aprovação antes da ação e o acesso de emergência da IA; o login integrado da pessoa, para o teto do humano completo | [Guardrails por dentro](apps/GUARDRAILS.md) |
| Raio-X | Um detetive de hora em hora que lê os logs do SAP, soma sinais fracos em pontos e abre casos com dono e uma linha do tempo de três faixas: a IA, o usuário e a produção | Casos com dono e prazo, soma de sinais, as regras de ataque depois do logon (tipo SAPMAP), o nome protegido, o envio ao SIEM | O Basis ligar o log de tabelas e o RFC no log de auditoria; o modelo do Investigador | [Raio-X por dentro](apps/RAIO_X.md) |
| Central de Ação | A pendência como objeto nosso, que fecha com a prova, a correção executada só depois da aprovação, com a foto do antes, e o resumo diário em vez de um e-mail por item | Tudo, dentro do S/4 2023, sem BTP | Quem concede acesso no cliente (GRC, IdM): ali a correção vira pedido, não mudança direta | [Central de Ação por dentro](apps/CENTRAL_DE_ACAO.md) |
| Escudo LGPD | Um coletor diário do que o SAP já registra (as cópias de mandante, o log de leitura, a busca do titular, a retenção), a matriz da lei por ambiente, os relógios e os rascunhos | O rastro da cópia no QAS e o estado das proteções (provados no S/4 da RIEVO), o dígito do CPF, o incidente com a ficha da ANPD, o simulador da multa | A busca do titular liberada no cliente; o RFC seguro para comparar PRD e QAS; gravar de qual pessoa a IA leu | [Escudo LGPD por dentro](apps/ESCUDO_LGPD.md) |
| Cofre de Evidências | A prova só de inclusão, encadeada em blocos, com uma âncora diária assinada pelo certificado do próprio SAP, a evidência que se reproduz e o pacote do auditor | 13 de 16 peças, a começar por corrigir o registro que perde linha | O certificado configurado no SAP; o armazenamento que não se regrava; o serviço de PDF assinado | [Cofre de Evidências por dentro](apps/COFRE_DE_EVIDENCIAS.md) |
| Torre de Controle | A nota do dia, calculada por um teste por controle, com peso por tipo, prova obrigatória e travas visíveis | Tudo | O envio de e-mail configurado; quem assina o mapa de cada controle para cada norma | [Torre de Controle por dentro](apps/TORRE_DE_CONTROLE.md) |
| Cyber Security | Lê o estado das notas de segurança, o uso real e a configuração dentro do SAP e cruza com o boletim mensal e o catálogo da CISA, que a nossa porta traz de fora | O boletim, o catálogo da CISA, o estado da nota, a configuração, as regras de ataque, a começar pelo usuário fantasma | O download das notas em lote pelo Basis; o UCON; um analista que escreva o conteúdo de cada nota a cada Patch Day | [Cyber Security por dentro](apps/CYBER_SECURITY.md) |

**Duas linhas se leem juntas:** a Central de Ação é o destino de quase todo achado dos outros apps, e o Cofre de Evidências é a prova de todos eles. Por isso a pendência e a evidência estão no ciclo inteiro do norte, antes das lentes.

## A tese

O risco é o acesso multiplicado pelo estado do ambiente. Hoje o produto vê o primeiro; a SAP e o mercado veem pedaços do segundo. Só um componente dentro do S/4 junta os dois numa frase que o DPO entende: **"a IA leu 4.000 CPFs reais no QAS, que recebeu cópia de PRD em março, sem mascaramento, com o log de leitura desligado"** (exemplo ilustrativo).

| Lente | A pergunta | O que lê no SAP | Quem já olha |
|---|---|---|---|
| Quem | Quem fez o quê, por qual caminho? | A porta, o log de auditoria, a estatística de cada passo | A SAP, só para os agentes dela |
| O quê | Onde está o dado pessoal, o código, a configuração? | As categorias de dado, os objetos, o RAL e o ILM | Ninguém mede a cobertura sobre o dado pessoal |
| Onde | Em que ambiente está, e para onde sai? | A cópia de mandante, as opções de mudança, os destinos RFC e HTTP | Ninguém verifica depois da cópia |
| A norma | Que lei ou controle isso atende ou quebra? | A mesma evidência pela lente de cada norma | GRC e Big Four, sem a IA e sem o ambiente |

**Cada achado mostra a sua força:** **fato** (texto de lei ou fato documentado), **interpretação** (leitura jurídica sem decisão da ANPD) ou **a provar no SAP** (o sinal ainda tem de ser lido e confirmado no S/4 da RIEVO). Vender interpretação como obrigação destrói a confiança do jurídico, que é quem destrava o orçamento.

**Se a SAP fechar a porta própria,** o produto continua de pé: o Raio-X e as frentes do ambiente leem o próprio S/4 e valem para qualquer caminho, inclusive o Joule e o MCP Gateway da SAP.

## O desenho

Tudo roda dentro do SAP do cliente, instalado por ordem de transporte, com os apps no launchpad dele ([a decisão](decisoes/2026-11-25-o-produto-roda-todo-no-sap-do-cliente-so-os-agentes-rodam-fo.md)). Só os agentes do produto rodam fora, no nosso servidor, e eles entram no SAP pela mesma porta, como qualquer IA.

| Peça | Onde roda | O que faz | Estado |
|---|---|---|---|
| A porta MCP | No SAP, em `/sap/bc/zaig/mcp` | A IA conecta pelo padrão MCP. A porta descobre de qual IA é a chamada e aplica as regras antes de ler. A busca de objeto ainda ignora a autorização do usuário | Construído |
| As regras | No SAP | Um catálogo só: P01 a P18 na porta, L00 a L18 no log e F01 para a IA por fora. Por categoria de dado e por função, nunca por lista de tabelas | Construído |
| O registro | No SAP | Cada chamada: a IA, a pessoa, o alvo, o resultado e a regra. Hoje o erro ao gravar é ignorado em silêncio | Construído |
| O Raio-X | No SAP, de hora em hora | Lê o que o SAP já grava (SM20, STAD, usuários) e acha a IA e o robô que entram por fora da porta | Provado |
| O estado do ambiente | No SAP | O dado pessoal real fora de PRD, a produção aberta, a cobertura do RAL e do ILM, o que sai do SAP | Desenhado |
| Os quatro apps | No launchpad do S/4 de teste | Painel, Regras, IAs e agentes, Investigação. O pacote sobe por ordem de transporte; o papel do launchpad ainda se chama ZRIEVO | Construído |
| Os agentes do produto | No nosso servidor | O Investigador lê o caso, olha o SAP pela porta e escreve o parecer. A pessoa decide | Desenhado |

**A regra em três frases:** o job acha, com regra fixa, sempre igual e refazível na frente do auditor. O agente investiga e prepara o parecer. A pessoa decide. Nenhuma IA decide uma regra na hora da chamada.

## Como mostrar

O gerente de SAP pensa por sistema e por transporte, o DPO por artigo e por prazo, o auditor por controle e por evidência. A mesma base de achados vira uma vista para cada um, e cada vista se explica sozinha, com a força de cada achado visível.

| Vista | Para quem | O que mostra |
|---|---|---|
| A lei por ambiente | DPO | Os artigos nas linhas e DEV, QAS e PRD nas colunas; cada célula com cor, uma frase de evidência e a força (fato ou interpretação). Clicar abre a prova |
| A exposição em reais | DPO, CFO | O simulador da dosimetria da ANPD com o faturamento do cliente, e quanto o atenuante de 20% por programa de governança desconta; ao lado, o histórico real das sanções, para não vender medo |
| O relógio do incidente | DPO | A contagem de 3 dias úteis com o formulário da ANPD já preenchido pelo que o SAP sabe, e o registro de 5 anos |
| O mapa do ambiente | Gerente de SAP | Um cartão por sistema com quatro perguntas: tem gente de verdade aqui? a produção esteve aberta? o log de leitura cobre o quê? o que sai daqui? |
| Os caminhos de cada agente | Gerente de SAP, CIO | O fluxo de cada IA até o S/4, com a espessura pelo volume e a cor pelo caminho endossado ou não, e o custo em licença ao lado |
| Uma evidência, várias normas | Auditor, CISO | Cada sinal lido no SAP ligado às normas que ele atende, e o pacote de evidência por controle |
| O calendário regulatório | Todos | As datas duras (o fim do ECC e do GRC 12 em 2027, o AI Act de alto risco em 02/12/2027, a CBS cheia em 2027) ligadas às regras que preparam para cada uma |

## Os riscos

| Risco | O que é | O que fazemos | Força |
|---|---|---|---|
| A política de API da SAP | A seção 2.2.2 da política de 2026 proíbe agentes de IA fora dos caminhos endossados e cita gateways e proxies como contorno. O FAQ permite o servidor MCP do próprio cliente, sem suporte, mas o FAQ não é vinculante | Posicionar o produto como controle e evidência operados pelo cliente, nunca como atalho; ler o texto original e pedir um parecer; avaliar a certificação de parceiro da SAP; garantir que o valor não dependa só da porta | Fato, por fontes secundárias |
| A SAP entrando no espaço | O AI Agent Hub é gratuito; o Governance Assistant vem no fim de 2026 e o assistente de acesso e segurança no início de 2027 | Ficar onde a SAP não vai: o ambiente, o dado pessoal, a LGPD em português e os agentes que não passam pelo BTP; ler o que a SAP produz em vez de competir | Fato |
| Afirmar demais | Não há decisão da ANPD sobre dado em teste; o guia de anonimização não é final; a dosimetria está em revisão | Cada achado com a sua força; os prazos legais como parâmetros com fonte | Fato |
| O produto como alvo | Um componente que lê dado pessoal e guarda o registro de toda chamada de IA atrai ataque; kits como o SAPMAP já atacam por MCP | A segurança do próprio produto vem na base | Fato |
| A semana de 24/11 travada | A construção depende das reservas do Speed Up, que ainda não chegaram ao main que roda; os itens 1, 4 e 6 da auditoria esperam por elas | O [calendário do plano](PLANO.md) mostra a dependência; a data em que a correção chega é pergunta aberta | Fato |
| O nome Guardrails em dois lugares | No mapa, Guardrails é o app das regras; no SAP de teste, o app das IAs se chama `ZAIG_GUARDRAILS` por dentro | Renomear por dentro quando os apps forem refeitos; até lá, quem mantém confere o nome antes de mexer | Fato |
| O atrito de ligar tudo | Ligar o log de leitura sobre campos sensíveis custa disco e administração | Mostrar o buraco e o custo de fechá-lo, sem exigir que o cliente ligue tudo | Fato |

## Onde estamos

**Provado** é o que tem prova no S/4 (o teste automático verde, a chamada real na `ZAIG_CHAMADA` ou a evidência do Speed Up) e foi validado pela sessão de funcional e arquitetura ([os papéis das três conversas](decisoes/2026-11-25-tres-conversas-tres-papeis-funcional-e-arquitetura-desenvolv.md)). A tela mostra que um app abre, não que ele faz o que diz. **Construído** existe, sem a prova completa. **Desenhado** só existe no papel. **O uso real ainda é zero:** as 639 chamadas da `ZAIG_CHAMADA` são todas de IAs de prova (26/11).

| O quê | Estado | A prova ou o que falta |
|---|---|---|
| As categorias de dado e as funções de IA, sem lista de tabelas | Provado | A amostra de 30 objetos no S/4, 30 na categoria certa ([evidências](evidencias/2026-11-25-categorias/)) |
| O Raio-X de hora em hora no S/4 de teste | Provado | Os ataques pelo Eclipse, RFC e OData pegos no S/4. Falta teste automático nas 22 regras L |
| Um Claude Code de verdade pela porta | Provado | Em 24/11, a porta listou só as ferramentas do perfil Consulta |
| Os números dos apps contra o log bruto | Provado | Tudo bate ([a auditoria dos números](AUDITORIA_DOS_NUMEROS.md)) |
| Um catálogo de regras só: P na porta, L no log, F para a IA por fora | Provado | O atacante com 24 de 24 e o modo REGRAS com 14 de 14 já com os IDs novos. Falta tirar as linhas R01 a R19 da `ZAIG_RG_EST` |
| As regras no SAP, com os modelos, e a porta aplicando | Provado | A porta roda 29 de 29 testes no S/4 e o atacante cai na regra certa; validado pela revisora em 26/11 ([a auditoria de produto](AUDITORIA_DE_PRODUTO.md), versão 3) |
| O motor de regras: as regras que o cliente estende, por classe | Provado | Validado pela revisora no S/4 ([a EF do motor](../funcional/EF_MOTOR_DE_REGRAS.md)) |
| Os oito objetos (identidade, controle, regra, risco, caso, pendência, exceção, evidência) | Provado | 10 de 11 critérios validados pela revisora no S/4, com chamadas reais e 13 de 13 testes ([a EF dos objetos](../funcional/EF_OS_OITO_OBJETOS.md)) |
| O registro de cada chamada | Construído | Grava cada chamada, mas o erro ao gravar é ignorado em silêncio |
| A IA nunca pode mais do que o usuário dela | Construído | A leitura de tabela confere a autorização do SAP; a busca de objeto confere a `S_DEVELOP` com tudo `DUMMY` |
| Os quatro apps no launchpad, numa seção só | Construído | Abrem no S/4 de teste; o papel do launchpad ainda se chama ZRIEVO e foi gravado direto na tabela |
| A instalação | Construído | O pacote ZAIG sobe por ordem de transporte; falta o papel do launchpad com o nome ZAIG |
| O aviso por e-mail e o bloqueio de quem sai do caminho | Construído | Só rodaram em simulação, por decisão |
| A segurança do próprio produto | Desenhado | Nas APIs de Regras e Guardrails, ver e mudar pedem a mesma autorização |
| As frentes do ambiente (o QAS com dado real, a produção aberta, a privacidade ligada, o que sai do SAP) | Desenhado | Nenhum sinal lido ainda. Os sinais do estudo estão marcados "a provar no SAP": primeiro o rastro da cópia de mandante e a amostra de CPF no S/4 da RIEVO |
| Os caminhos de cada agente e a política de API | Desenhado | O Raio-X e a F01 já veem quem entra por fora; falta o caminho de cada um e o enquadramento na política |
| O Investigador e os outros cinco agentes | Desenhado | 1 de 6 tem classe; nenhum rodou com modelo |

## O norte

O norte é uma **sequência**: o que vem antes do quê, e por quê. A data é detalhe e pode nem existir ([a decisão](decisoes/2026-11-25-a-sequencia-vale-mais-que-a-data.md)). A sequência segue a [opinião de produto da conversa de funcional e arquitetura](../funcional/TEMOS_X_MAPA.md), pedida pelo Renato: **um motor e várias lentes**, o motor antes das lentes e **um cliente de verdade antes da largura**. Cada entrega que entra em construção aponta a especificação funcional dela (EF), escrita em `funcional/`, e toda EF de app inclui os testes e o front end. As datas indicativas e as dependências estão no [plano](PLANO.md).

| Ordem | A entrega | Por que nesta posição | Quem age | Complexidade | Item | EF |
|---|---|---|---|---|---|---|
| 1 | O produto confiável: os testes da porta verdes, a segurança do próprio produto, o registro que não perde linha, o papel de leitura técnica do produto e o papel do launchpad com o nome ZAIG | Sem isso, a segurança do cliente não deixa instalar; tudo o que vem depois roda em cima | DEV, validado pela F&A | Média | A014, A019, A008 | [motor de regras](../funcional/EF_MOTOR_DE_REGRAS.md) (A014) |
| 2 | O motor comum: as regras que o cliente estende, os oito objetos numa especificação que unifica o que as pesquisas propuseram em separado, o fato de cada chamada (os objetos, o achado com a versão da regra e o humano que acionou, que é o dono cadastrado), o evento normalizado e o pedido de aprovação genérico, com a retenção definida pelo cliente | Sem o motor, cada app inventa o seu e a tela volta a ser casca; com ele, uma área nova é um sensor, um pacote de regras e uma lente | DEV, pela EF da F&A | Média | A014, A025 | [motor de regras](../funcional/EF_MOTOR_DE_REGRAS.md); [os oito objetos](../funcional/EF_OS_OITO_OBJETOS.md) |
| 3 | O sensor que só nós temos, além da porta: o QAS tem gente de verdade? Começa pelo rastro da cópia e pelo dígito do CPF (já provados no S/4 da RIEVO); a comparação entre PRD e QAS vem depois | É o achado que o DPO não teria sozinho, e vale mesmo se a SAP apertar a porta pela política de API de 2026 | DEV, pela EF da F&A | Média | A020 | a escrever |
| 4 | Um ciclo inteiro, de ponta a ponta: o sensor acha, a regra dispara, o caso vira pendência com dono, a correção é provada e a evidência fica guardada na cadeia. A primeira correção é sobre dado nosso (tirar da IA a ferramenta que ela nunca usou), com o sino e o resumo diário; o My Inbox vem depois | Um ciclo inteiro vale mais que oito apps pela metade, e é ele que o auditor compra | DEV, pela EF da F&A | Média | A024, A005 | a escrever |
| 5 | Um cliente de verdade antes da largura: a oferta, o ensaio com o gerente e a primeira IA real de um cliente passando pela porta, levando as perguntas que só o cliente responde (quem concede acesso, BTP, login integrado, SIEM, versão do SAP) e o parecer jurídico sobre a porta | O uso real é zero e o mapa nasceu da pesquisa; um gerente de SAP real precisa dizer qual achado o faria pagar | Renato e o cliente | — | A007, A006 | — |
| 6 | As lentes e as áreas: Guardrails e IA & Agentes completos, Raio-X, Central de Ação, Torre de Controle, Cofre de Evidências, o resto do Escudo LGPD e o Cyber Security. As regras de ataque, a começar pelo usuário fantasma, podem vir antes; as ferramentas de escrita vêm antes da aprovação da ação e do acesso de emergência da IA; o Investigador vem por último no Raio-X | Só depois que o cliente disse o que vale; as regras de ataque tipo SAPMAP no Raio-X podem vir antes, porque são só mais regras do log | DEV, pela EF da F&A | Alta | A015, A017, A018, A021, A022, A023, A026 | a escrever, uma por lente |

**Feito:** o catálogo de regras só, com um ID único (P, L e F), em 25/11; o motor de regras por classe e os oito objetos (10 de 11 critérios), validados no S/4 em 26/11.

**A coluna Onda, na página O produto,** passa a dizer a prioridade dentro de cada lente, e não a ordem do produto.

**Decidido em 25/11:** menos é mais, sem segundo aprovador para mudar regra ([a decisão](decisoes/2026-11-25-menos-e-mais-sem-segundo-aprovador-e-sem-virar-um-novo-grc.md)); os agentes do produto rodam dos dois jeitos, e o cliente escolhe: fora, com a LLM pela API (o caminho que tem de funcionar já), ou no S/4 pelo ISLM ([a decisão](decisoes/2026-11-25-o-agente-roda-dos-dois-jeitos-fora-com-a-llm-pela-api-e-no-s.md)). Também decididos: a retenção definida pelo cliente com um job de limpeza e 1 ano de padrão; o humano que acionou a IA é o dono cadastrado; o caso do Raio-X por pontos numa janela de 24 horas; o produto não grava de qual pessoa a IA leu os dados; o registro é protegido pelo log de tabela do SAP, com o Raio-X alertando quem mexer nele, e o lacre assinado só se um auditor pedir ([as decisões](decisoes/README.md)).

**O que depende do Renato:**
- as decisões consolidadas das oito pesquisas, com a recomendação de cada uma, em [Os apps por dentro](APPS_POR_DENTRO.md) (seção 5); as que travam os próximos passos vêm primeiro;
- se o Cyber Security vira uma área com vida própria, como a Governança de IA, sobre o mesmo motor. É a opinião do Renato, e a conversa de funcional e arquitetura concorda; o mapa o trata assim como direção possível, sem mudar a sequência até a decisão. [A ESCLARECER: o Cyber Security como segunda área]
- o texto original da política de API da SAP de 2026 e um parecer jurídico sobre o enquadramento da porta;
- o OK para apagar os objetos ZRIEVO antigos ([SEM_RIEVO.md](SEM_RIEVO.md));
- a empresa dona do produto e a versão mínima do SAP que a oferta promete.

## O que não fazemos

O que o mercado faz e nós decidimos não fazer, do [catálogo](CATALOGO_DOS_APPS.md) e do [estudo das frentes](ESTUDO_DAS_FRENTES.md). A segurança SAP clássica com mercado dono (segregação de funções de pessoas, todo o código Z da casa, o check-up de configuração) fica fora: o produto lê o que essas ferramentas e o EarlyWatch produzem, e se diferencia pela ponte com a IA e o dado pessoal.

| O que | Quem faz | Por que não |
|---|---|---|
| Manter o conjunto de regras como trabalho à parte | O GRC da SAP | A regra vale assim que liga; o alarme falso se trata pela simulação, não por configuração |
| Fluxo de aprovação de muitas etapas desde o dia um | O GRC da SAP | No piloto bastam um aprovador e um substituto por tipo de pendência |
| Módulo vendido à parte para o cenário avançado | Process Control, Hyperproof | Os sete apps são um produto só, com a mesma regra de saúde para todos |
| Risco em dinheiro por simulação estatística | LogicGate | Precisão aparente; usamos só a dosimetria da ANPD, a única fórmula com base legal |
| Inventário de privacidade por questionário | Plataformas de privacidade | Envelhece no dia seguinte; o rascunho sai do próprio SAP |
| Levar o dado para fora para analisar | Microsoft Purview | Destrói o "só nós" e exige servidor à parte |
| Filtro de prompt e avaliação de cada resposta por outro modelo | Noma, Lakera, ServiceNow | É da rede e do modelo; integramos, não refazemos |
| Vender o que o EarlyWatch já entrega | SAP | Senha padrão, log desligado e perfil total já vêm no contrato de manutenção; o Cyber Security lê e cita esses itens, e o valor está nos cruzamentos |
| Página pública de confiança | Vanta | Com uso real zero, expor a postura do cliente é risco sem benefício |
| Mascarar na hora da cópia | EPI-USE, Libelle, Pathlock, Qlik | Mercado com dono; nós verificamos depois e apontamos onde mascarar |
| A IA decidindo cada chamada | Lakera, Generative AI Hub | Deixa a chamada lenta e não se explica ao auditor |
| Ser visto como atalho para a IA contornar a SAP | — | A política de API de 2026 cita gateways e proxies como contorno; o produto é a camada de controle e evidência do cliente |

## Histórico de versões

| Versão | Data | O que mudou |
|---|---|---|
| 1.0 | 20/11/2026 | A página do roadmap: a linha das etapas e o desenho de cada um dos 14 apps |
| 2.0 | 24/11/2026 | O roadmap ganha a fonte em `.md`: a ideia, a governança ativa, as três peças, o usuário Sistema e o nominal, as 14 frentes |
| 2.1 | 24/11/2026 | A página vira um app com oito áreas, diagramas e fluxos |
| 3.0 | 24/11/2026 | Só o núcleo: Ver, Controlar e Provar; "agente" quer dizer a IA do cliente |
| 4.0 | 24/11/2026 | Em profundidade: a governança ativa, o Raio-X, a Central, os guardrails, a IA que grava, as outras áreas, a prova e os agentes próprios, uma página por seção |
| 4.1 | 24/11/2026 | A ordem dos guardrails decidida |
| 4.2 | 24/11/2026 | Os agentes próprios refeitos com o estudo da SAP e do mercado |
| 4.3 | 24/11/2026 | A matriz dos agentes refeita área por área; seis agentes |
| 4.4 | 24/11/2026 | Os seis agentes aprovados; tudo pronto em 2026, em semanas |
| 5.0 | 25/11/2026 | O roadmap vira o mapa: parte da dor do gerente de SAP (as cinco perguntas), o desenho de hoje (a porta, as regras por categoria, o registro, o Raio-X, os quatro apps e os agentes fora), o estudo do que entra na governança (18 candidatos com valor, horas, quem já vende e o veredito), onde estamos com a prova, o norte das próximas oito entregas e a lista de depois; o código escrito por IA entra no núcleo. O detalhe de cada peça sai daqui e fica no documento dela |
| 5.1 | 25/11/2026 | O catálogo único entregue: as regras com os IDs novos (P na porta, L no log, F01 para a IA por fora), o item marcado como feito no estudo e provado em onde estamos, e o norte começa pela cobertura; cada entrega do norte ganhou o item no [plano](PLANO.md) |
| 5.2 | 25/11/2026 | A auditoria de produto (nota 4 de 10) no mapa: a nota no topo; "provado" só com prova no S/4; a porta, as regras, o registro e os quatro apps rebaixados para construído; a segurança do próprio produto, o motor por BAdI, a instalação e os testes verdes entram no estudo e abrem o norte; o marco da primeira IA real de um cliente |
| 5.3 | 25/11/2026 | A página fica autoexplicativa: cada candidato ganha um nome curto, o gráfico de bolas sai e entram os blocos com nomes (fazer agora, já feito, depois, fora); sem estimativa de horas, a complexidade (baixa, média, alta) no lugar |
| 5.4 | 25/11/2026 | A auditoria de produto versão 2: a nota como média por camada; a instalação já sobe por transporte (falta só o papel do launchpad, complexidade baixa); a segurança do produto sem o que contrariava decisão (o objeto Z novo, o cofre, barrar por falha, o teto); a pergunta nova sobre onde rodam os agentes |
| 6.0 | 25/11/2026 | O mapa parte do [estudo das frentes](ESTUDO_DAS_FRENTES.md): o produto governa o ambiente, não só a porta. Entram a tese (o acesso multiplicado pelo estado do ambiente), as frentes com para quem, quem já vende e o que só nós vemos, como mostrar, os riscos (a política de API da SAP de 2026); o norte começa pela base e pelo dado real fora de PRD; a lista de depois encolhe |
| 7.0 | 25/11/2026 | O mapa parte do [catálogo dos apps](CATALOGO_DOS_APPS.md): sete apps, um por pergunta (Painel, Inventário, Regras, Ocorrências, Pendências, Privacidade, Evidências), o vocabulário de oito objetos do GRC e as funcionalidades de cada app com o que só nós fazemos, o que já temos e a onda; sai a página das frentes e a lista de depois vira "o que não fazemos"; o norte segue as ondas do catálogo; nenhum detalhe de engenharia no mapa |
| 7.1 | 25/11/2026 | O fit-gap do mapa: o acesso por função e a suspensão fora da porta passam a "Parcial"; o modelo dos oito objetos entra no norte antes da onda 1 (A025); cada entrega aponta a especificação funcional; "provado" só com a validação da sessão de funcional e arquitetura; a pergunta do tamanho da onda 1 |
| 7.2 | 25/11/2026 | Os apps ganham nomes de peso: Torre de Controle, IA & Agentes, Guardrails, Raio-X, Central de Ação, Escudo LGPD e Cofre de Evidências, com a pergunta como subtítulo |
| 7.3 | 25/11/2026 | O oitavo app, Cyber Security ("Meu SAP está blindado?"), do [estudo da cibersegurança](CIBERSEGURANCA_NO_SAP.md): as notas de segurança da SAP cruzadas com o uso real, a exploração, o dado pessoal e o caminho de cada IA; a pergunta na dor; a onda 1 no norte (A026) |
| 7.4 | 25/11/2026 | O calendário com datas no plano (de "o que temos e o que o mapa pede"); dois riscos (a semana de 24/11 travada pelas reservas do Speed Up e o nome Guardrails em dois lugares); a regra dos testes e do front end em toda EF; a proposta de onda 1 mínima para o Renato decidir |
| 8.0 | 25/11/2026 | O norte vira sequência, não data nem onda ([a decisão](decisoes/2026-11-25-a-sequencia-vale-mais-que-a-data.md)): o produto confiável, o motor comum, o sensor que só nós temos, um ciclo inteiro de ponta a ponta, um cliente de verdade antes da largura e, só então, as lentes e as áreas ([a opinião de produto](../funcional/TEMOS_X_MAPA.md)); a forma "um motor e várias lentes"; o Cyber Security como segunda área, em direção possível |
| 8.1 | 25/11/2026 | A página "Por dentro": como cada app funciona dentro do S/4, o que já é possível e o que depende, das oito pesquisas em `docs/apps/` e da visão única [Os apps por dentro](APPS_POR_DENTRO.md); cada passo do norte carrega o que as pesquisas pediram (o registro sem perda, o fato de cada chamada, o rastro da cópia primeiro, a primeira correção sobre dado nosso, as perguntas ao cliente) |
| 8.2 | 25/11/2026 | As decisões de 25/11 no norte: os agentes dos dois jeitos (fora pela API e no S/4 pelo ISLM, o cliente escolhe), a retenção, o humano que acionou, o caso por pontos e o titular lido não gravado; sai a pergunta de onde rodam os agentes |
| 8.3 | 25/11/2026 | A EF dos oito objetos no passo 2 do norte; sem gravar o titular lido, o Escudo LGPD perde "de qual pessoa a IA leu" (fica o Read Access Logging da SAP); a retenção definida pelo cliente substitui os 30 dias do Raio-X; os dois aprovadores e a assinatura da evidência abertos |
| 8.4 | 25/11/2026 | Decidida a proteção do registro: o log de tabela do SAP e o alerta do Raio-X agora, o lacre assinado só se um auditor pedir ([a decisão](decisoes/2026-11-25-o-registro-do-produto-e-protegido-pelo-log-de-tabela-do-sap.md)) |
| 8.5 | 25/11/2026 | Menos é mais: sem segundo aprovador para mudar regra e o princípio de não virar um novo GRC ([a decisão](decisoes/2026-11-25-menos-e-mais-sem-segundo-aprovador-e-sem-virar-um-novo-grc.md)); sai a última pergunta que travava o motor |
| 8.6 | 25/11/2026 | "Quem corrige não fecha" vira "fecha com a prova": quem corrigiu pode fechar, a verificação automática fecha sozinha, e outra pessoa conferir é opção da empresa, desligada de fábrica ([menos é mais](decisoes/2026-11-25-menos-e-mais-sem-segundo-aprovador-e-sem-virar-um-novo-grc.md)) |
| 8.7 | 26/11/2026 | A nota do produto medida de novo: 5,3 de 10 ([a auditoria de produto](AUDITORIA_DE_PRODUTO.md), versão 3); provados no S/4 o motor de regras por classe, os oito objetos (10 de 11) e a porta com as regras (29 de 29); o uso real segue zero (639 chamadas de prova) |
