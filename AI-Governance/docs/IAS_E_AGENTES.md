# IAs e agentes: quem entra no SAP e quem trabalha para a governança

Entregável: A013

Versão 5.0 · 25/11/2026

O app **IAs e agentes** (`#AigGuardrails-manage`, o app `ZAIG_GUARDRAILS`; até a 4.0 era "Regras e agentes", e este documento era o `GUARDRAILS.md`) mostra duas das três coisas que a [separação de 25/11](REGRAS_DE_GOVERNANCA.md) pôs cada uma no seu lugar:
- **as IAs conectadas:** os programas de fora que entram no SAP pela porta MCP (Claude Code, Copilot, um robô), cada uma com o dono, o usuário técnico, a validade e o **acesso**;
- **os agentes do produto:** a nossa IA, que trabalha para a governança.

As **regras de governança** (o combinado da empresa, que vale para todas as IAs) saíram desta tela e moram no app **Regras**. O que era a "política" de uma IA passou a se chamar **acesso**: é configuração da conexão (as ferramentas, as tabelas, os sistemas, o teto), e não regra.

**Por que a 5.0.** Em 25/11 o Renato olhou o "Regras e agentes" e disse que não entendia quais agentes havia: "agent pra ler tabela? isso não é um agent". A tela misturava a regra, a IA de fora e o agente do produto, e o agente do produto não aparecia.

## A tela

| Parte | O que mostra |
|---|---|
| **O topo** | **Uma frase do estado**, por exemplo: "4 IAs passaram de uma regra hoje. A que mais passou: IA curiosa, 9 vezes hoje… Dos 6 agentes do produto, 0 funcionando: 76 casos esperando o Investigador."<br>**Cinco números**, cada um clicável: IAs ativas (de quantas cadastradas), chamadas em 7 dias (com as barradas), IAs que passaram de uma regra hoje (filtra os cartões), IAs com usuário de pessoa ou compartilhado (filtra os cartões) e agentes do produto funcionando (abre a segunda aba). |
| **Aba "IAs conectadas"** | **O botão grande "Conectar uma IA".**<br>**O aviso do usuário**, sempre visível quando há: "6 IAs usam o usuário de uma pessoa ou um usuário compartilhado: 6 com o RXTIEZZI (as IAs de prova e o Investigador)…" É a regra P02.<br>**Um cartão por IA**, com:<ul><li>o nome, o tipo (Claude Code, Copilot, Robô, IA de prova, Agente do produto, Cliente MCP) e o código;</li><li>o selo: vermelho "Passou de uma regra N× em 7 dias", com o motivo mais frequente e a última vez embaixo; verde "Dentro do combinado"; cinza "Sem uso em 7 dias"; laranja "Suspensa";</li><li>o dono, o usuário técnico com o tipo dele (de pessoa, técnico, não existe) e a validade (amarela a 30 dias de vencer);</li><li>o aviso do usuário no próprio cartão, quando é de pessoa, compartilhado ou não existe;</li><li>**o acesso resumido:** o que pode (as ferramentas e as tabelas), onde (os sistemas e o horário) e quanto (o teto por dia, as linhas por resposta, o CPF e o CNPJ);</li><li>os botões "A ficha" e "Investigar" (abre a Investigação na IA).</li></ul> |
| **Aba "Agentes do produto"** | **O que falta para funcionar**, num quadro vermelho no topo: hoje, a chave da IA. Diz o que acontece sem ela (o motor roda de 5 em 5 minutos, vê a fila e espera; nada sai do SAP e nada é gasto), quantos casos já esperam, quem faz (o Renato) e o botão que abre o `ZAIG_AG_CONTA`.<br>**O Investigador em destaque**, com o fluxo em quatro passos: o caso marcado (o Raio-X ou a porta), a leitura dos objetos, o parecer humano e a evidência. Cada passo diz como está agora (76 casos na fila; parado: falta a chave; 0 pareceres). Embaixo, o gatilho, a agenda, a última execução e os últimos casos esperando por ele.<br>**Os outros cinco**, em cartões: o que fazem em linguagem de negócio, um exemplo, o gatilho, a agenda, o que entregam, ligado ou desligado, a última execução, os pareceres e o que falta. Quem ainda não tem classe aparece como **"Em construção"**, com o cartão tracejado. |
| **A ficha da IA** (clicar no nome) | O tipo, o usuário com o tipo dele e o aviso da P02; **o acesso** (o que pode, onde e quanto, e com quantas IAs ele é dividido), a validade e o uso de 7 dias; por que passou de uma regra, com o que fazer. Ações: editar (nome, dono, acesso e validade, com "Renovar por 90 dias"), **ajustar o acesso**, suspender ou reativar, **desconectar** e investigar. |
| **Ajustar o acesso** | O assistente de 8 passos de antes (propósito, modelo, onde, o quê, quanto, dados protegidos, revisão com o teste "esta chamada passaria?" e as IAs ligadas), agora falando de acesso. Aberto da ficha, a IA já vem marcada. Se o acesso é de várias IAs, o aviso diz quais e oferece **"Fazer um acesso só desta IA"**: nasce um acesso novo, com os mesmos valores, ligado só a ela. |
| **Conectar uma IA** | O assistente de 7 passos (abaixo). |
| **Configuração** (link discreto no topo) | Coisa de quem instala: os modos do bloqueio de quem entra por fora da porta, a simulação, as ferramentas da porta com o risco e o "Testar uma chamada" contra o acesso de uma IA. |

## Conectar uma IA

| Passo | O que pede | O que confere |
|---|---|---|
| 1. Que IA é | Claude Code, Copilot, Robô ou script, ou Outro cliente MCP | O tipo muda o jeito de ligar e entra no código (`CLAUDE-…`, `COPILOT-…`, `ROBO-…`), de onde o cartão tira o tipo |
| 2. Quem é e quem responde | O nome, o código (sai do nome) e o dono | O código livre, de 2 a 20 caracteres |
| 3. O usuário técnico | O usuário SAP com que a IA entra | O SAP responde (`GET /usuario`): não existe ou já é de outra IA = não passa; de pessoa (diálogo) = passa com o aviso da P02; técnico e livre = ok |
| 4. O acesso | Um dos acessos que existem, com as frases do que libera e barra | Recomenda a Consulta; ajustar depois é na ficha |
| 5. A validade | 30 dias, 90 dias ou o fim do ano | Data futura |
| 6. Como ligar | Os passos e o arquivo para o tipo escolhido: o `.mcp.json` do Claude Code, o `.vscode/mcp.json` do Copilot, a chamada `curl` do robô ou a configuração genérica | A senha fica na máquina do dono; nunca passa pela tela |
| 7. A revisão | Tudo numa lista | Grava pelo serviço da Central (`ZUI_AIG_CENTRAL`, RAP), com as validações dele |

## Os números

Seguem o dicionário de [TRES_APPS.md](TRES_APPS.md) e saem prontos da `ZCL_AIG_GR_API`: o app só formata. Conferidos na tela em 25/11/2026, às 15:05:

| Número | Valor | Bate? |
|---|---|---|
| IAs ativas | 7 de 8 cadastradas (o Copilot de vendas está suspenso) | Sim |
| Chamadas e barradas em 7 dias | 116 e 73 | Sim |
| Chamadas das IAs cadastradas | 84, +32 sem agente (31 da falta de licença e 1 de usuário sem cadastro) | Sim |
| IAs que passaram de uma regra hoje | 4 | Sim |
| Por IA (chamadas/barradas em 7 dias) | AGENTE-TESTE 41/22, PROVA-CURIOSA 18/9, INVESTIGADOR 9/3, CLAUDE-CODE-TESTE 8/4, PROVA-DENTRO 5/0, PROVA-FORA-SIST 3/3 | Sim |
| IAs com usuário de pessoa ou compartilhado | 6, todas no RXTIEZZI | Novo |
| Agentes do produto funcionando | 0 de 6; 76 casos na fila do Investigador | Novo |

## A prova de ponta a ponta, pela tela (25/11)

- [x] 25/11/2026, IA, Chrome: o app abre com as duas abas, o tile do launchpad diz "IAs e agentes" e os números batem com o dicionário.
- [x] 25/11/2026, IA, Chrome: "Conectar uma IA" de ponta a ponta. A IA `ROBO-TESTE-TELA` (tipo Robô, dono "Renato (teste da tela)", usuário técnico `ZKA_CAP_FI`, acesso Consulta, 90 dias) foi gravada pelo assistente. Antes, o RXTIEZZI no passo 3 foi recusado (já é de 6 IAs). A ficha abriu com o tipo, o usuário técnico e o acesso.
- [x] 25/11/2026, IA, Chrome: "Ajustar o acesso" na ficha avisou que a Consulta é de 5 IAs, e "Fazer um acesso só desta IA" montou o acesso novo (sem gravar).
- [x] 25/11/2026, IA, Chrome: a IA de teste foi desconectada pela ficha. Conferido no banco: nada na `ZAIG_AGENTE` nem no rascunho `ZAIG_AGENTE_D`; voltaram as 8 IAs. O bloqueio de quem entra por fora estava em "Detectar", com a simulação ligada: o `ZKA_CAP_FI` não foi travado.
- As capturas estão em [evidencias/2026-11-25-ias-e-agentes](evidencias/2026-11-25-ias-e-agentes/).

## O que esta entrega não faz

- Não implementa nenhum agente nem chama a IA. A aba mostra o que existe no `ZAIG_AG_CAD`, no `ZAIG_AG_EXEC`, no `ZAIG_AG_RELAT` e no `ZAIG_AG_FILA`.
- A chave da IA não passa pelo app: o app só sabe se ela existe (a `ZAIG_AG_CHAVE` com o segredo preenchido), nunca o valor.
- Não mexe nas regras de governança nem na porta (`ZCL_AIG_PORTA`): isso é do app Regras.
- O tipo da IA não tem campo próprio: sai do código e do nome (`ZCL_AIG_GR_API=>tipo_de`). O assistente põe o prefixo do tipo no código para isso funcionar.

## O porquê de cada parte do acesso

O texto mora no backend, na `ZCL_AIG_GR_PORQUE`. O app não tem texto próprio.

| Grupo | Parte | Por que existe | Efeito |
|---|---|---|---|
| Onde | Sistemas permitidos | Em produção, a IA lê e pode expor dado real; prender ao DEV e ao QAS mantém os experimentos longe do dado verdadeiro | Barra a chamada |
| Quando | Horário | Uso fora do expediente é o padrão clássico de credencial roubada ou de robô esquecido | Barra a chamada |
| O quê | Ferramentas liberadas | Cada ferramenta é uma porta para um tipo de dado; liberar só o que o trabalho pede diminui o estrago se a IA errar ou for enganada | Barra o que não está na lista |
| O quê | Tabelas e objetos | A lista é o perímetro: salários, pagamentos e senhas nunca chegam à IA | Barra o que não está na lista |
| Quanto | Linhas por resposta | Ler um cliente é trabalho; ler o cadastro inteiro é cópia da base | Corta a resposta no limite |
| Quanto | Chamadas por hora | Pico de chamadas é robô em laço ou raspagem | Barra ao passar do teto |
| Quanto | Chamadas por dia | Limita o custo e o volume total que sai do SAP | Barra ao passar do teto |
| Dados protegidos | Campos escondidos | CPF, telefone, endereço e conta são dado pessoal (LGPD); a IA trabalha sem vê-los | Esconde; barra se pedido de propósito |
| Dados protegidos | CPF e CNPJ em qualquer campo | Aparecem onde ninguém espera (texto livre, observação) | Esconde (***) ou barra a resposta |
| Quem | Agente cadastrado e válido | IA sem dono, suspensa ou vencida não tem a quem responder | Barra a chamada |

**As tabelas sensíveis** (a mesma classe) ganham o aviso em todas as telas: USR02, USH02, USR\*, AGR\*, UST\*, BSEG, ACDOCA, BKPF, REGU\*, PAYR, LFBK, KNBK, BNKA, PA0\*, PB0\*, HRP\*, ADR6, ADRC e RSAU\*. O `*` sozinho também ganha, porque libera qualquer tabela.

## Como ajustar o acesso de uma IA

1. **Abra a ficha:** Governança de IA → IAs e agentes → clique no nome da IA.
2. **"Ajustar o acesso".** Se o acesso é de várias IAs e a mudança é só para esta, clique em "Fazer um acesso só desta IA".
3. **O propósito em uma frase.** O código sai do nome.
4. **O modelo mais perto do propósito.** Para IA de usuário de negócio, o recomendado é Consulta.
5. **Onde:** deixe DEV e QAS. Produção só com um dono que responda pela IA.
6. **O quê:** ligue só as ferramentas necessárias. Busque as tabelas pelo nome ou pela descrição e adicione com "Ler dados" ou "Só a estrutura". Tabela sensível só com motivo forte, e lembre que as regras de governança barram por cima.
7. **Quanto:** use os valores recomendados, a não ser que o trabalho peça mais.
8. **Dados protegidos:** CPF/CNPJ em "esconder" e os campos pessoais padrão.
9. **Revisão:** leia o acesso em frases e teste uma tabela que deveria passar e uma que deveria ser barrada.
10. **Salve.** O acesso vale na próxima chamada de cada IA ligada.

## Os objetos

| Objeto | O que é |
|---|---|
| `ZCL_AIG_GR_PORQUE` | O porquê e o efeito de cada parte do acesso, os modelos do assistente, as áreas das tabelas, as tabelas sensíveis, os modos do bloqueio e a ajuda de cada passo |
| `ZCL_AIG_GR_API` | O JSON que o app lê e grava. O resumo traz os acessos com os blocos; as IAs, com o tipo, o dono, o usuário e o tipo dele, o aviso da P02, a validade, as chamadas e as barradas de 7 dias e de hoje; quem passou de uma regra, com as últimas vezes; **os agentes do produto**, com o que fazem, o gatilho, a agenda, a última execução, os pareceres, a fila, se a chave existe e o que falta; os números do dicionário. Também confere um usuário (`usuario`), monta o acesso, busca tabela, simula, salva, apaga o acesso da empresa sem IA e grava a configuração |
| `ZCL_AIG_GR_HTTP` | O serviço SICF `/sap/bc/zaig/guardrails` (`resumo`, `usuario`, `tabelas`, `montar`, `simular`, `salvar`, `apagar`, `config`). Exige S_ADMI_FCD AUDD; a gravação exige o cabeçalho `X-Requested-With` |
| `ZCL_AIG_POLITICA` | As frases do acesso e o texto de cada motivo da porta ("fora da lista do acesso") |
| `ZCL_AIG_GR_INSTALAR` | Cria o nó SICF, recalcula o índice UI5 do app, põe o título do tile (pela `ZCL_AIG_FLP_IAS`) e invalida o cache do launchpad. Pode rodar de novo |
| `ZCL_AIG_FLP_IAS` | O tile no catálogo `ZAIG_GOVERNANCA`: "IAs e agentes", com o subtítulo "As IAs conectadas ao SAP e os nossos agentes" (as propriedades `/UI2/PB_C_PROPM` e `PROPMT`, como a `ZCL_AIG_FLP_TRES`) |
| `ZAIG_GUARDRAILS` (app 5.0, IAs e agentes) | UI5 freestyle (`aig.guardrails`), com o intent `AigGuardrails-manage`. Conectar, editar, suspender e desconectar a IA usam o serviço da Central (`ZUI_AIG_CENTRAL_O4`) |

O acesso continua sendo o perfil da porta (`ZAIG_PERFIL` + `ZAIG_PERMIS`). Simular uma IA cadastrada é a mesma conta da porta (`ZCL_AIG_PORTA=>simular`).

**Nota técnica:** o UI5 1.108 deste S/4 não publica as variáveis CSS do tema, e o `var(--sap…)` fica vazio. Por isso o CSS do app usa as cores do Horizon escritas direto.

## Histórico de versões

| Versão | Data | O que mudou |
|---|---|---|
| 2.0 | 25/11/2026 | Fiori elements: a política em frases, a conformidade e o simulador (a F2 do plano da nota 9) |
| 3.0 | 25/11/2026 | UI5 com cartões: a política em blocos com o porquê, o assistente de 8 passos, os agentes fora em cartões, o simulador com a resposta grande e o bloqueio em cartões |
| 4.0 | 25/11/2026 | Regras e agentes: as regras e as IAs em duas colunas, a ligação entre elas, o selo com o motivo, a ficha e o cadastro da IA vindos da Central, "passou da regra" no lugar de "fora da política", a configuração num link e os números do dicionário único |
| 5.0 | 25/11/2026 | IAs e agentes (era `GUARDRAILS.md`): as regras de governança saem para o app Regras; a política vira acesso, ajustado na ficha; duas abas, IAs conectadas (o tipo, o usuário com o aviso da P02, o acesso resumido, "Conectar uma IA" com o como ligar) e Agentes do produto (o que falta, o fluxo do Investigador, os em construção); o tile renomeado |
