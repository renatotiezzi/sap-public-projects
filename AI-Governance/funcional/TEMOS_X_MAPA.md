# O que temos e o que o mapa pede

Entregável: A008

Versão 1.1 · 25/11/2026

O que existe hoje no S/4 comparado com o que o [mapa](../docs/ROADMAP.md) (versão 7.3) pede: app por app, objeto por objeto. Mais o calendário com datas para fechar a distância e a opinião da conversa de funcional e arquitetura sobre o mapa. O detalhe de cada "já temos" conferido está no [fit-gap](FIT_GAP_DO_MAPA.md).

## O tamanho da distância

O mapa tem **98 funcionalidades em 8 apps**:

| Estado no mapa | Quantas | % |
|---|---|---|
| Já temos | 8 | 8% |
| Parcial | 17 | 17% |
| Novo | 73 | 75% |

| Onda | Quantas | Quando |
|---|---|---|
| Hoje | 8 | já existe |
| Onda 1 | 28 | até 22/12 (o piloto) |
| Onda 2 | 48 | sem data |
| Onda 3 | 14 | sem data |

## App por app: o que temos e o que o mapa pede

| App do mapa | O que existe hoje (no S/4) | Já temos | Parcial | Novo | Na onda 1 |
|---|---|---|---|---|---|
| **Torre de Controle** (o Painel) | O app Painel (`ZAIG_VISAO`), com os números de 1, 7 e 30 dias, que batem com o log | 1 | 3 | 6 | 3 |
| **IA & Agentes** (o Inventário) | O app "IAs e agentes", cujo BSP se chama `ZAIG_GUARDRAILS`; a Central (RAP) por trás; o cadastro com dono e validade; o bloqueio, só em simulação | 0 | 6 | 7 | 3 |
| **Guardrails** (as Regras) | O app Regras, o catálogo único (P, L, F), os modelos, a regra da empresa por função; o motor por classe em construção ([EF](EF_MOTOR_DE_REGRAS.md)) | 3 | 4 | 11 | 4 |
| **Raio-X** (Ocorrências e Investigação) | O Raio-X no S/4 (provado), os apps do Raio-X em Fiori elements, a Investigação, o Monitor, a lupa | 3 | 2 | 6 | 1 |
| **Central de Ação** (as Pendências) | Nada | 0 | 1 | 7 | 3 |
| **Escudo LGPD** (a Privacidade) | Só a máscara de CPF e CNPJ na porta | 0 | 1 | 8 | 3 |
| **Cofre de Evidências** | Só o registro de cada chamada (`ZAIG_CHAMADA`) | 1 | 0 | 9 | 0 |
| **Cyber Security** (novo em 25/11) | Nada | 0 | 0 | 19 | **11** |

**A base que nenhum app mostra, mas todos usam:**

| Peça | Estado | O que falta |
|---|---|---|
| A porta MCP | Construída; 24 de 29 testes | As reservas do Speed Up (itens 1, 4 e 6 da [auditoria](../docs/AUDITORIA_DE_PRODUTO.md)) |
| O motor de regras | `CASE` hoje; interface de regra em construção | A [EF do motor](EF_MOTOR_DE_REGRAS.md), CA01 a CA09 |
| As categorias de dado | Provadas (30 de 30) | — |
| A segurança do produto | O item 3 validado; o 5 em parte | Os itens 4, 6 e 7 |
| Os agentes do produto | 1 de 6 com classe, nenhum rodou | A decisão de onde rodam |

**Um choque de nomes a resolver:** no mapa, "Guardrails" agora é o app das Regras. Mas o app que hoje mostra as IAs se chama `ZAIG_GUARDRAILS` no SAP. Quando os apps forem refeitos, cada BSP ganha o nome do app novo, senão quem mantém o produto se perde (já era o item 7 da [revisão do produto](../docs/REVISAO_DO_PRODUTO.md)).

## Objeto por objeto (o vocabulário do GRC)

| Objeto | Existe hoje? | Onde |
|---|---|---|
| Identidade | Sim | `ZAIG_AGENTE` (a IA cadastrada); a descoberta pela F01 |
| Regra | Sim | `ZAIG_REGRA` e o estado (`ZAIG_RG_EST`) |
| Exceção | Sim | `ZAIG_RG_EXC`, com validade |
| Caso | Em parte | Dois casos diferentes: o do Raio-X e o risco da porta (`ZAIG_RG_RISCO`) |
| Evidência | Em parte | O registro da chamada; sem trava, sem norma e sem período |
| Controle | Não | — |
| Risco | Não | — |
| Pendência | Não | — |

Sem esses três objetos (e o Caso e a Evidência unificados), a Central de Ação, a Torre de Controle e o Cofre de Evidências seriam só telas. Por isso a EF do modelo dos objetos vem antes da onda 1 dos apps.

## O calendário, com datas

**É uma proposta.** O calendário oficial mora no [PLANO.md](../docs/PLANO.md), e quem o grava é a conversa do mapa. A coluna "Quem" segue os [papéis](../AGENTS.md): **F&A** é a conversa de funcional e arquitetura, **DEV** é a AI Governance DEV.

| Data | O quê | Quem | Depende de |
|---|---|---|---|
| ✅ 25/11 | Auditoria, item 3: mudar pede AUDA | DEV, validado por F&A | — |
| ✅ 25/11 | Auditoria, item 5: CPF e CNPJ em qualquer formato (o telefone age com o motor) | DEV, validado por F&A | — |
| 27/11 | A EF do modelo dos oito objetos | F&A | — |
| 27/11 | Auditoria, itens 1, 4 e 6: os testes da porta, a `S_DEVELOP` por objeto, o registro sem perda | DEV | A correção das reservas no Speed Up. [A ESCLARECER: a data em que a correção do Speed Up chega ao main que roda] |
| 28/11 | O motor de regras por classe: a EF, CA01 a CA09; o item 10 da auditoria vem junto (RF12) | DEV, validado por F&A | Os itens 1 e 4 |
| 28/11 | Auditoria, item 7: o papel do FLP com o nome ZAIG | DEV | — |
| 28/11 | A EF do Escudo LGPD, onda 1 | F&A | A EF dos objetos |
| 30/11 | **Portão:** o produto pronto para entrar num cliente (o norte 1) | F&A valida, o mapa marca | Tudo acima |
| 01/12 a 05/12 | O modelo dos objetos construído; o Escudo LGPD, onda 1 | DEV | As duas EF |
| 04/12 | As EF de Guardrails e IA & Agentes, onda 1 | F&A | — |
| 08/12 a 12/12 | Guardrails e IA & Agentes, onda 1 | DEV | As EF |
| 11/12 | As EF de Raio-X, Central de Ação, Torre de Controle e Cyber Security, onda 1 | F&A | — |
| 15/12 a 19/12 | Raio-X, Central de Ação, Torre de Controle e Cyber Security, onda 1 | DEV | As EF |
| 22/12 | A oferta e o ensaio | Renato | — |
| Janeiro | O piloto | Renato e o cliente | A autorização por escrito do cliente ([AGENTS.md](../AGENTS.md), "Limites") |

Os itens 8 e 9 da auditoria (testes e front end) não ganham data própria. Eles viram regra de toda EF de app: cada app refeito nasce com i18n, modelo OData, OPA e ABAP Unit. Corrigir os 4 apps de hoje seria trabalho jogado fora, porque eles vão ser refeitos nos 8 do mapa.

## A minha opinião sobre o mapa

**A pergunta certa não é a data nem a onda** ([a decisão](../docs/decisoes/2026-11-25-a-sequencia-vale-mais-que-a-data.md)). É se o que vemos e o que planejamos gera valor e se está na sequência certa.

**Faz sentido e gera valor.** O problema existe: a empresa quer deixar a IA trabalhar no SAP, e a segurança e a auditoria dizem não, porque ninguém vê nem prova o que ela fez. O produto vende o "sim, com controle". A [tese](../docs/ROADMAP.md) é o que só nós temos: o que a IA fez, cruzado com o estado do ambiente e com o dado pessoal, lido de dentro do S/4. Nenhum concorrente junta isso. O estudo do mapa (a dor, o vocabulário do GRC, "só nós, dentro do SAP", "o que não fazemos") é de primeira.

**Eu mudaria um pouco a forma e bastante a sequência.**

### A forma: um motor e várias lentes, não oito apps independentes

Por baixo dos oito apps, o produto é sempre a mesma máquina:

| Camada | O que é | Hoje |
|---|---|---|
| Sensores | Onde o produto lê o SAP: a porta (a IA que entra pela porta), o Raio-X (o log, quem entra por fora), o ambiente (o QAS com dado real, a produção aberta) e, depois, a segurança (notas, patch, exposição) | A porta e o Raio-X existem; o ambiente e a segurança, não |
| Conhecimento | O que o dado é: as categorias de dado e as funções | Provado |
| Regras | O motor por classe, com os pacotes de regras (LGPD, Financeiro, Desenvolvimento com IA, e um dia Cyber) | Em construção ([EF](EF_MOTOR_DE_REGRAS.md)) |
| Objetos | O que a regra produz: o Caso, a Pendência, a Exceção, a Evidência, o Controle, o Risco | Faltam 3 e meio (EF a escrever) |
| Lentes | Os apps: cada um olha os mesmos objetos por uma pergunta | 4 apps, a refazer nos 8 |

Com o motor pronto, uma área nova é **um sensor novo, um pacote de regras e uma lente**, e não um app construído do zero. É assim que o Cyber Security pode ganhar vida própria (a opinião do Renato, e eu concordo): é a mesma máquina com outros sensores (as notas de segurança da SAP, o patch, a exposição, as assinaturas de ataque tipo SAPMAP) e outro pacote de regras. Dá para vender como área separada, sobre o mesmo motor, sem dobrar o custo. Sem o motor, o Cyber vira um segundo produto inteiro.

O mesmo vale para o Escudo LGPD: sensor do ambiente, pacote LGPD e a lente do DPO.

### A sequência: o motor antes das lentes, e um cliente antes da largura

1. **O produto confiável:** seguro e instalável (a [auditoria](../docs/AUDITORIA_DE_PRODUTO.md)). Sem isso, a segurança do cliente não deixa instalar.
2. **O motor comum:** as regras por classe e os oito objetos. Sem isso, cada app inventa o seu, e o click dummy volta.
3. **Um sensor que só nós temos, além da porta:** "o QAS tem gente de verdade?". É o achado que o DPO não teria sozinho, e ele vale mesmo se a SAP fechar a porta própria (a política de API de 2026).
4. **Fechar o ciclo uma vez, de ponta a ponta:** o sensor acha, a regra dispara, o caso vira pendência com dono, a correção é provada e a evidência fica guardada. Um ciclo inteiro vale mais que oito apps pela metade, e é ele que o auditor compra.
5. **Um cliente de verdade (design partner) antes da largura.** O mapa nasceu da pesquisa de mercado, não de um usuário. O uso real é zero. Antes das outras 70 funcionalidades, um gerente de SAP real precisa dizer qual achado o faria pagar.
6. **Só então, as lentes e as áreas:** Torre de Controle, Central de Ação, Cofre de Evidências, e o Cyber Security como segunda área sobre o mesmo motor. As assinaturas de ataque no Raio-X podem vir antes, porque são só mais regras L.

### O que eu não mudaria

- O núcleo da IA no SAP: ver, controlar e provar.
- A regra em três frases: o job acha, o agente investiga, a pessoa decide.
- Tudo dentro do SAP do cliente.
- Os oito objetos do GRC como língua.
- "O que não fazemos".

### O risco que mais pesa no valor

A porta pode ser apertada pela política de API da SAP de 2026. O que continua valendo, aconteça o que acontecer, são os sensores que leem o próprio S/4 (o Raio-X e o ambiente). Por isso eles vêm logo depois do motor na sequência, e não depois dos apps.

## Histórico de versões

| Versão | Data | O que mudou |
|---|---|---|
| 1.0 | 25/11/2026 | A primeira versão, sobre o mapa 7.3: a distância app por app e objeto por objeto, o calendário com datas e a opinião |
| 1.1 | 25/11/2026 | A opinião refeita pela sequência, não pela data: um motor e várias lentes, o Cyber Security como área sobre o mesmo motor, o ciclo inteiro antes da largura e um cliente antes das outras 70 funcionalidades |
