# Revisão do produto

Uma revisão de tudo o que foi construído até 25/11/2026, olhando como produto, e não como prova técnica. Ela diz o que não funciona para um cliente de verdade e como corrigir, alinhado ao jeito que a SAP faz.

Entregável: A013

## Por que esta revisão

Em 25/11 o Renato apontou o que eu deveria ter visto sozinho: "cadastrar regra, a pessoa seleciona a tabela?!". Uma regra montada com uma lista de tabelas não funciona num SAP com mais de 100 mil tabelas. Ao revisar o resto com o mesmo olhar, o mesmo erro aparece em vários lugares.

## O que está errado, área por área

| Área | O que está errado | Por que não funciona num cliente |
|---|---|---|
| **Regras da empresa** | A regra nova é montada com uma lista de nomes de tabela ("VBAK, VBAP") | Ninguém mantém lista de tabelas. Basta uma tabela nova, ou uma Z, e a regra não pega |
| **Regras do produto** (R06, R08, R09, R10; hoje P06, P08, P09, P10) | "Dado de RH", "dado bancário" e "lançamento contábil" são listas fixas de tabelas nos parâmetros | O SAP tem centenas de tabelas de RH (PA\*, PB\*, HRP\*, T5\*, os clusters PCL\*), além das views e dos CDS por cima delas. Uma lista sempre deixa furo |
| **O acesso de cada IA** (o que era "política") | Também é uma lista de tabelas por IA | Para ligar uma IA, alguém teria que listar à mão cada tabela que ela pode ler |
| **Dois catálogos de regras** | O Raio-X tem as regras R1 a R16 (sobre pessoas e o log) e a governança tem as R01 a R19 (sobre as IAs). O "R16" existe nos dois, com sentidos diferentes | Confunde o gerente e o auditor. Uma regra tem que ter um nome só no produto inteiro |
| **Agentes** | Há 6 no catálogo, só o Investigador tem código, e nenhum rodou nenhuma vez. A IA é chamada direto na Anthropic, por fora da SAP | Não é um agente: é um cartão. E o cliente SAP espera a IA pelos motores da SAP (o Generative AI Hub, com o controle de modelo, de custo e de dado que a SAP dá) |
| **Investigação** | O "o que está construindo" é uma frase montada por fórmula sobre contagens | Parece que entende, mas não entende. O gerente percebe na segunda pergunta |
| **Os nomes técnicos** | O app "IAs e agentes" é o BSP `ZAIG_GUARDRAILS`, e o "Painel" é o `ZAIG_VISAO`; a Central e o Monitor seguem vivos por trás; há sobras (ZRIEVO, objetos no $TMP, os 4 objetos da R20) | Para quem mantém o produto, o nome não diz o que é. Sobra vira dúvida na auditoria |

## A regra, do jeito da SAP

A SAP resolveu o problema de "regra sobre milhares de objetos" no **GRC Access Control**. Lá ninguém lista objetos:
- a **função** é uma capacidade de negócio ("pagar fornecedor"), definida por ações e permissões;
- o **risco** é uma função crítica sozinha, ou duas funções juntas (a segregação de funções);
- o **rule set** agrupa os riscos (Global, SOX).

O cliente escolhe funções e riscos; o conteúdo técnico vem pronto e é mantido pelo fornecedor.

O nosso produto segue o mesmo modelo, em três camadas:

| Camada | O que é | Quem mantém | Exemplo |
|---|---|---|---|
| **Categoria de dado** | O que o dado é, achado pelo próprio SAP e nunca por lista | O produto, com regras de classificação | "Dado de RH", "Pagamento", "Credencial", "Dado pessoal", "Contábil", "Cadastro" |
| **Função de IA** | O que a IA faz sobre uma categoria | O produto entrega pronta; a empresa pode criar | "Ler dado de RH", "Exportar volume", "Mudar código standard", "Entrar em produção" |
| **Regra (o risco)** | Uma função crítica, ou uma combinação perigosa, com o contexto (qual IA, sistema, horário) e o efeito | A empresa liga, desliga e cria pela tela | "Nenhuma IA lê dado de RH"; "IA que lê pagamento **e** exporta volume no mesmo dia: alerta crítico" |

**Como o SAP diz a categoria de um dado, sem lista:**
- **o grupo de autorização da tabela** (TDDAT, o mesmo da S_TABU_DIS): é a classificação que a própria empresa já mantém;
- **o componente de aplicação** do pacote da tabela (TADIR, TDEVC e o componente): PA para RH, FI para finanças;
- **o elemento de dados e o domínio dos campos:** CPF, CNPJ, conta bancária, e-mail;
- **a classificação de dado pessoal** que a empresa já tenha feita (Read Access Logging, o bloqueio e a eliminação de dados pessoais);
- **a view e o CDS seguem a tabela de base:** ler o CDS de RH é ler dado de RH.

Uma tabela Z nova entra sozinha na categoria pelo grupo de autorização ou pelo pacote. A empresa só corrige a exceção.

**Regra sob medida, do jeito SAP:** quando a tela não basta, a empresa implementa um **BAdI** nosso (um *enhancement spot* `ZAIG_REGRAS`, com a interface da regra). É o mecanismo padrão de extensão da SAP: transportável, versionado e sem modificação. O produto acha sozinho as implementações e mostra cada uma na tela como regra, com o interruptor e o efeito.

O **acesso de cada IA** passa a ser dado por **funções**, não por tabelas: "esta IA pode ler cadastro de material e de cliente no DEV e no QAS".

## O agente, do jeito da SAP

Um agente é a nossa IA que trabalha para a governança: ele recebe um caso, usa ferramentas para olhar o SAP, raciocina e entrega um parecer com evidência. O Investigador é o primeiro.

**Onde ele roda: nos motores da SAP.**

| Caminho | O que é | Quando usar |
|---|---|---|
| **ISLM com o ABAP AI SDK**, dentro do S/4 | A forma padrão da SAP de o ABAP chamar um modelo do **Generative AI Hub** (SAP AI Core). O agente vira um **cenário inteligente** gerenciado nos apps padrão do ISLM: o modelo, o prompt, a versão e a ativação | O caminho principal. Exige o S/4 2023 com o pacote de suporte que traz o ABAP AI SDK e uma conta de AI Core |
| **Joule Studio** (o *agent builder* da SAP, no BTP) | Agentes da SAP que usam ferramentas MCP. As nossas ferramentas (ler o caso, ler os objetos, ler as ordens) viram ferramentas MCP do agente | Para quem já usa Joule. A SAP também lança o **AI Agent Hub**, um inventário de agentes, modelos e servidores MCP: o nosso produto deve aparecer lá |
| **A Anthropic direto** | O que existe hoje | Só para laboratório, sem BTP |

**O que este S/4 de teste tem:** o ISLM está instalado (pacote `S_INTSCN_LM_API`, interface `IF_ISLM_INTELLIGENT_SCENARIO`). As classes do ABAP AI SDK não foram encontradas: o S4CORE é o 108 sem pacote de suporte. [A ESCLARECER: há conta de SAP AI Core para o laboratório, ou subir o pacote de suporte do S/4? Sem um dos dois, o agente pelo motor da SAP não roda aqui.]

**Como um agente é definido no produto:**
- **o cenário no ISLM:** o modelo e o prompt, versionados e ativados pelo app padrão;
- **as ferramentas:** classes ABAP nossas, determinísticas, que o agente pode chamar (ler o caso do Raio-X, ler o fonte e a versão de um objeto, ler a ordem e o chamado, comparar com o standard, ler o log da chamada). O agente nunca lê o SAP sozinho: só pelas ferramentas, que passam pelas regras;
- **o gatilho:** o que o põe para trabalhar (um caso do Raio-X, um risco da regra, uma ordem liberada);
- **a saída:** o parecer em texto humano, com a evidência por trás de cada frase e o grau de certeza, gravado no SAP.

## A ordem para corrigir

1. [x] **As categorias de dado** (grupo de autorização, componente, domínio do campo) e as **funções** prontas. As R06, R08, R09 e R10 e o acesso de cada IA passam a usar funções. A tela "Criar uma regra" passa a escolher função e contexto, sem nome de tabela. Feito em 25/11/2026, IA. Prova: a amostra de 30 objetos do SAP, 30 na categoria certa; ABAP Unit (classificadora 11, porta 29) sem alerta; o atacante 24 de 24; as telas no Chrome ([evidencias/2026-11-25-categorias](evidencias/2026-11-25-categorias/); o desenho em [REGRAS_DE_GOVERNANCA.md](REGRAS_DE_GOVERNANCA.md), "As categorias de dado e as funções de IA").
2. [x] **Um catálogo de regras só:** as regras do Raio-X e as da governança juntas, com um ID único. Feito em 25/11/2026, IA. O ID diz o que a regra vigia: P01 a P18 na porta, L00 a L18 no log (o Raio-X) e F01 para a IA por fora (a R19 e o cruzamento do Raio-X viraram uma só); tudo na `ZAIG_REGRA`, com o mesmo interruptor, exceção e rastro, e o histórico lido pelo de/para (`ZAIG_RG_DEPARA`), sem apagar nada. Prova: o atacante 24 de 24 e o modo REGRAS 14 de 14, todo registro em ID P; a rodada do Raio-X das 18:05 com os achados em ID L; a vigia 8 de 8; o app Regras nas três partes e o Painel, o Monitor, a Investigação e IAs e agentes com o ID novo, no Chrome ([evidencias/2026-11-25-catalogo-unico](evidencias/2026-11-25-catalogo-unico/); o desenho em [REGRAS_DE_GOVERNANCA.md](REGRAS_DE_GOVERNANCA.md), "Um catálogo só"). [A ESCLARECER: o include de testes da `ZCL_AIG_PORTA` (24 de 29 até subir) e a `ZCL_AIG_INV_TEMA` estão presos numa reserva do Speed Up; o fonte novo está no repositório.]
3. **O BAdI** `ZAIG_REGRAS` para a regra sob medida, com uma implementação de exemplo.
4. **O Investigador como cenário do ISLM,** com as ferramentas ABAP. Isso depende de resolver o motor (o AI Core ou o pacote de suporte).
5. **A limpeza dos nomes e das sobras:** o BSP de cada app com o nome dele, e fora a Central e o Monitor antigos, o ZRIEVO, o $TMP e os objetos da R20. Apagar continua dependendo do OK do Renato.

## Fontes

- **GRC Access Control, como se monta um rule set:**
  - [Building a Rule Set (SAP Learning)](https://learning.sap.com/courses/discovering-the-main-functionalities-of-sap-access-control/building-a-rule-set_b02d61c0-e8aa-48ed-81ae-ea65d320798e)
  - [Rulesets in SAP Access Control (SAP Press)](https://blog.sap-press.com/rulesets-in-sap-access-control)
- **ABAP AI SDK e ISLM:**
  - [Developing AI-enabled applications with ABAP AI SDK powered by ISLM](https://community.sap.com/t5/artificial-intelligence-blogs-posts/developing-ai-enabled-applications-with-abap-ai-sdk-powered-by-islm/ba-p/14252514)
  - [ISLM setup (SAP Developers)](https://developers.sap.com/tutorials/abap-islm-setup-prepare.html)
- **Joule Studio e agentes:**
  - [Joule Studio, agent builder](https://www.sap.com/products/artificial-intelligence/joule-studio-agent-builder.html)
  - [Build AI Agents on SAP BTP (arquitetura)](https://architecture.learning.sap.com/docs/golden-path/ai-golden-path/build-and-deliver/build-ai-agents)
  - [Novidades de agentes no BTP (SAP News, 11/2025)](https://news.sap.com/2025/11/new-agentic-capabilities-sap-btp-supercharge-developers/)
