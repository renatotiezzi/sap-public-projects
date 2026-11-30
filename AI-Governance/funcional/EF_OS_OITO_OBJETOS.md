# EF: os oito objetos

Entregável: A025

Versão 1.6 · 25/11/2026

A especificação funcional e de arquitetura do modelo de objetos do produto: Identidade, Regra, Controle, Risco, Caso, Pendência, Exceção e Evidência. É o passo 2 do [norte](../docs/ROADMAP.md) (o motor comum), junto com a [EF do motor de regras](EF_MOTOR_DE_REGRAS.md). Escreve: a conversa de funcional e arquitetura. Constrói: a AI Governance DEV. Valida no S/4: a conversa de funcional e arquitetura ([os papéis](../AGENTS.md)).

## Por que existe

Os apps do mapa (Torre de Controle, IA & Agentes, Guardrails, Raio-X, Central de Ação, Escudo LGPD, Cofre de Evidências, Cyber Security) são **lentes sobre os mesmos objetos**. Hoje existem a Identidade, a Regra e a Exceção, e o Caso e a Evidência existem pela metade. Não existem o Controle, o Risco nem a Pendência ([fit-gap](FIT_GAP_DO_MAPA.md), ponto 1). As oito pesquisas "por dentro" desenharam cada uma as suas tabelas para a mesma coisa:
- o controle aparece com dois nomes;
- a saúde do controle, com dois;
- a aprovação, em cinco tabelas ([APPS_POR_DENTRO](../docs/APPS_POR_DENTRO.md), seções 3.4 e 3.5).

Esta EF fixa **um objeto, uma tabela, um dono**. Sem ela, cada app inventa o seu, e a tela volta a ser casca.

## As decisões que valem aqui

| Decisão | O que impõe a esta EF |
|---|---|
| [A retenção definida pelo cliente, com job](../docs/decisoes/2026-11-25-a-retencao-dos-registros-do-produto-e-do-cliente-com-um-job.md) | Cada objeto com registro tem o prazo configurável; um job apaga o vencido; o padrão é 1 ano |
| [O humano que acionou é sempre o dono cadastrado](../docs/decisoes/2026-11-25-o-humano-que-acionou-a-ia-e-sempre-o-dono-cadastrado.md) | A chamada grava o dono da IA naquele momento; nunca vem de um campo do pedido |
| [O caso do Raio-X por soma de pontos em 24 horas](../docs/decisoes/2026-11-25-o-raio-x-abre-o-caso-por-soma-de-pontos-numa-janela-de-24-ho.md) | O Caso abre quando a soma dos pontos dos achados de uma identidade numa janela móvel de 24 horas passa do limiar |
| [O produto não grava o titular lido](../docs/decisoes/2026-11-25-o-produto-nao-grava-de-qual-pessoa-a-ia-leu-os-dados.md) | Não existe tabela de titulares lidos; o fato da chamada guarda o objeto e a categoria, nunca a pessoa. Quem quiser esse rastro usa o RAL da SAP |
| [Sem restrição a tabela Z](../docs/decisoes/2026-11-25-criar-tabela-z-nao-tem-restricao.md) | A tabela standard quando serve é critério de desenho, não proibição. Cada tabela Z nova abaixo diz o conceito que guarda |
| [O portão não barra por padrão](../docs/decisoes/2026-11-10-o-portao-nao-barra-por-padrao-identifica-alerta-e-manda-e-ma.md) | Nenhum objeto bloqueia a chamada; o caso e a pendência são consequência, não trava |
| [A regra do cliente é uma classe Z](../docs/decisoes/2026-11-25-a-regra-do-cliente-e-uma-classe-z-nunca-chamada-de-badi.md) | A Regra é a da EF do motor; esta EF só liga a Regra ao Controle |
| [Tudo dentro do SAP do cliente](../docs/decisoes/2026-11-25-o-produto-roda-todo-no-sap-do-cliente-so-os-agentes-rodam-fo.md) | Os objetos moram no S/4 do cliente |

## O modelo, em uma figura

```
 Sensores (a porta, o Raio-X, o ambiente)
      │ cada chamada ou evento vira
      ▼
 FATO ──── os objetos tocados, com a categoria (sem titular)
      │ a Regra avalia o fato
      ▼
 ACHADO ── a regra, a versão, o efeito, os pontos
      │ os pontos de uma Identidade em 24 h passam do limiar
      ▼
 CASO ──── Novo → Em análise → Fechado (com a classificação)
      │ "virou pendência"
      ▼
 PENDÊNCIA ── Aberta → Em correção → Aguardando verificação → Fechada
      │ a correção provada
      ▼
 EVIDÊNCIA ── Coletada → Validada → Congelada no período

 IDENTIDADE  quem age (a IA, o agente, o usuário técnico), sempre com um dono humano
 REGRA       a verificação (EF do motor); mantém de pé um ou mais CONTROLES
 CONTROLE    a promessa da empresa, com dono e saúde; atende a normas
 RISCO       o que pode dar errado; os CONTROLES o reduzem (inerente → residual)
 EXCEÇÃO     "a regra não vale para esta identidade" ou "vale, mas silencia", sempre com validade
```

## Os objetos

### Identidade

Quem age no SAP: a conexão de IA, o nosso agente, o usuário técnico. Sempre com um dono humano.

| | |
|---|---|
| Tabela | `ZAIG_AGENTE` (já existe), acrescida de: o **tipo** (conexão de IA, nosso agente, usuário técnico) e a **origem** (gerenciada, cadastrada por alguém; descoberta, vista pelo Raio-X ou pela F01) |
| Estados | Gerenciada, Descoberta, Suspensa, Vencida. Suspensa e Vencida vêm da validade e do bloqueio; Descoberta vira Gerenciada quando alguém a adota e lhe dá dono |
| Regras do objeto | Sem dono, não liga (já é a P01). O dono é o humano de toda chamada dela (a decisão) |
| Fora daqui | O assistente "Conectar uma IA", os modelos e o ciclo Rascunho, Em teste, Aprovado: é a EF da conexão de IA, no passo 6 |

### Regra

A verificação que o produto roda sozinho. É a da [EF do motor](EF_MOTOR_DE_REGRAS.md), com a interface de regra.

| | |
|---|---|
| Tabelas | `ZAIG_REGRA` e `ZAIG_RG_EST` (já existem) |
| Estados | Desligada, Observando, Alertando, Escondendo, Barrando, Com erro. É o efeito ligado, mais o "com erro" do RF08 |
| O que esta EF acrescenta | A ligação com o Controle: cada regra mantém de pé um ou mais controles (`ZAIG_CTRL_REGRA`). A regra declara no DESCREVER os controles que atende por padrão, e a empresa pode religar |

### Controle

O que a empresa promete que acontece, com dono e saúde. Ex.: "nenhuma IA lê dado de RH fora do RH".

| | |
|---|---|
| Tabelas novas | `ZAIG_CONTROLE` (o controle: ID, título, dono, frequência esperada da prova); `ZAIG_CTRL_REGRA` (as regras que o mantêm); `ZAIG_CTRL_NORMA` (as normas e os artigos que ele atende, com a força: fato ou interpretação) |
| Por que Z | O controle do SAP GRC Process Control só existe com o GRC instalado, e o produto não pode depender dele. A integração com o GRC, quando o cliente tiver, é um passo de depois |
| A saúde | **Calculada, não gravada à mão:** Saudável, Em risco ou Crítico, com a frase do porquê. Ela vem de três coisas: as regras ligadas, os achados sem tratamento e a idade da última evidência. A foto do dia vai para a `ZAIG_KPI_DIA` (já existe), não para tabela nova |
| Unifica | `ZAIG_TC_CONTROLE` e `ZAIG_EV_CONTROLE`, `ZAIG_SAUDE` e `ZAIG_TC_TESTE`, `ZAIG_TC_CTRL_NORMA` e `ZAIG_EV_MAPA` (as propostas das pesquisas) |

### Risco

O que pode dar errado, com probabilidade e impacto, antes e depois dos controles.

| | |
|---|---|
| Tabelas novas | `ZAIG_RISCO` (ID, título, dono, probabilidade e impacto inerentes, alvo); `ZAIG_RISCO_CTRL` (os controles que o reduzem) |
| O residual | **Calculado:** cai só quando os controles que reduzem o risco estão saudáveis, porque é a regra que de fato agiu, não a declaração |
| Atenção ao nome | A `ZAIG_RG_RISCO` de hoje **não é o objeto Risco**: é o resumo diário dos achados por IA e regra (EF do motor, RF09). Ela fica com esse papel e ganha o nome "resumo de achados" na documentação e nas telas |

### Caso

Quando os achados sobre uma identidade somam pontos suficientes: uma ocorrência a olhar.

| | |
|---|---|
| Tabelas novas | `ZAIG_CASO` (ID, identidade, abertura, janela, pontos, gravidade, estado, classificação, quem analisou); `ZAIG_CASO_ACH` (os achados que o compõem) |
| Como abre | Por soma de pontos numa **janela móvel de 24 horas** por identidade (a decisão). Cada achado traz os pontos da regra (a gravidade do DESCREVER); o limiar é parâmetro da empresa. Um achado de efeito "barrar" abre o caso sozinho |
| De onde vêm os achados | Dos dois sensores que existem: a porta (`ZAIG_CH_ACHADO`, abaixo) e o Raio-X (`ZAIG_RX_ACHADO`, já existe). Os dois entram no mesmo caso |
| Estados | Novo, Em análise, Fechado. Fechar pede uma classificação: esperado, falso positivo, tratado, virou pendência ou escalado |
| Unifica | O caso do Raio-X e o alerta da porta, que hoje são coisas diferentes |

### Pendência

Algo que alguém tem de fazer, com dono, prazo e o passo sugerido.

| | |
|---|---|
| Tabela nova | `ZAIG_PEND` (ID, origem: caso, controle em risco ou exceção vencendo; o dono, o prazo, o passo sugerido, o estado, quem corrigiu, quem fechou) |
| Estados | Aberta, Em correção, Aguardando verificação, Fechada. "No prazo", "Vence esta semana" e "Vencida" **não são estados**: são a situação do prazo, calculada |
| Regras do objeto | **Fechar exige a prova:** quem fecha anexa o que mostra que foi corrigido, e o fechamento gera uma Evidência. **Sem segunda pessoa por padrão** ([menos é mais](../docs/decisoes/2026-11-25-menos-e-mais-sem-segundo-aprovador-e-sem-virar-um-novo-grc.md)): quem corrigiu pode fechar. "Outra pessoa confere antes de fechar" é uma opção da empresa, desligada de fábrica, para o tipo de pendência que ela quiser. Quando a verificação automática consegue conferir (ex.: "a regra não acha mais"), ela fecha sozinha. A pendência nunca se apaga, só se fecha com motivo |
| Fora daqui | A aprovação genérica (o pedido com o antes e o depois, a execução única, o My Inbox) é a EF do passo 4, o ciclo de ponta a ponta. Aqui a pendência só tem o que o ciclo precisa |

### Exceção

O aceite temporário de um risco, sempre com validade.

| | |
|---|---|
| Tabela | `ZAIG_RG_EXC` (já existe), acrescida do **tipo** (exceção ou silêncio), do motivo, do dono e do controle compensatório |
| Os dois tipos | **Exceção:** a regra não vale para esta identidade. **Silêncio:** a regra vale, o achado é gravado, mas não abre caso. Ex.: "esperado em DEV" |
| Estados | Vigente, Vence em breve, Vencida, Sem prova (o compensatório sem evidência no período). Calculados da validade e das evidências |
| Na nota | A exceção vale zero e aparece num contador próprio, para não esconder o problema |

### Evidência

A prova guardada: o que se leu, de onde, quando, por qual regra e para qual controle.

| | |
|---|---|
| Tabela nova | `ZAIG_EVID` (ID, o tipo, a origem: o achado, o fechamento da pendência ou a foto do controle; o controle, o período, o conteúdo, quem coletou, quem validou, o estado) |
| Estados | Coletada, Em validação, Validada, Reprovada, Congelada no período. A eliminação pelo prazo da retenção fica no rastro |
| Integridade | **Só inclusão:** a classe grava e nunca altera; a manutenção pelo SE11/SM30 fica bloqueada; o objeto de autorização é só criar e exibir. Quem valida não é quem coletou. **O rastro de quem mexer por fora** ([a decisão](../docs/decisoes/2026-11-25-a-integridade-da-evidencia-pelo-log-de-tabela-do-sap-e-um-al.md)): o log de alteração de tabela do SAP fica ligado na `ZAIG_EVID`, na `ZAIG_CHAMADA`, na `ZAIG_CH_FATO` e na `ZAIG_CH_ACHADO` (o "registrar mudanças de dados" nas configurações técnicas, com o parâmetro do sistema que liga o log de tabela). Uma regra L do Raio-X alerta quando essas tabelas mudam ou perdem linhas por fora da classe do produto e do job de limpeza, quando alguém limpa o log de tabela e quando a gravação de mudanças é desligada (as duas decisões: [a da integridade](../docs/decisoes/2026-11-25-a-integridade-da-evidencia-pelo-log-de-tabela-do-sap-e-um-al.md) e [a do registro](../docs/decisoes/2026-11-25-o-registro-do-produto-e-protegido-pelo-log-de-tabela-do-sap.md)). [A ESCLARECER: o log de tabela do SAP grava também cada inclusão; não se espera filtro por operação. A DEV confere no S/4. Se não houver filtro, o volume da `ZAIG_CHAMADA` dobra. A alternativa é o log só na `ZAIG_EVID` e na configuração (pouco volume), e na `ZAIG_CHAMADA` um número sequencial sem buraco (objeto de faixa de números), com a contagem do dia na `ZAIG_KPI_DIA`: o Raio-X acha a linha apagada pelo buraco na sequência, e a alteração continua impedida pela autorização. A escolha é do Renato, com o número de volume que a DEV medir.] O lacre assinado (hash encadeado e âncora) só entra se um auditor pedir |

## O fato de cada chamada

A porta passa a gravar o que cada chamada tocou e o que cada regra achou. Hoje a `ZAIG_CHAMADA` guarda um alvo e um ID de regra só.

| Tabela | O que guarda | Por que |
|---|---|---|
| `ZAIG_CHAMADA` (já existe) | Mais o **humano que acionou**: o dono da IA no momento da chamada (a decisão) | O Caso e a Pendência precisam de um humano responsável |
| `ZAIG_CH_FATO` (nova) | Uma linha por objeto tocado: o objeto, o tipo, a categoria e de onde a categoria veio. **Sem titular, sem CPF, sem valor de campo** (a decisão) | O RF07 (simular no histórico) e o caso precisam do que foi tocado, não de uma string só |
| `ZAIG_CH_ACHADO` (nova) | Uma linha por achado: a regra, a versão, o efeito aplicado, a quantidade, os pontos | O detalhe de cada ocorrência. Substitui a decisão provisória da EF do motor 1.2, e a `ZAIG_RG_RISCO` fica só como o resumo do dia |

Tudo gravado ao fim da chamada, num INSERT em bloco, sem uma trava a mais por chamada. O erro na gravação vira aviso visível, sem barrar (o item 6 da [auditoria](../docs/AUDITORIA_DE_PRODUTO.md)).

## A retenção

- **O prazo por objeto** fica na configuração (`ZAIG_CONFIG`, que já existe). O padrão é 365 dias para a chamada, o fato, o achado, o caso fechado e a evidência fora do período congelado.
- **Um job só,** `ZAIG_LIMPEZA`, com usuário técnico próprio. Ele apaga o vencido, grava quanto apagou de cada tabela e nunca roda dentro da chamada da IA. Fecha o item 6 da auditoria (o `limpar()` no `initialize`).
- **Os achados do Raio-X** (`ZAIG_RX_ACHADO`) passam a esta retenção. Os 30 dias da decisão de 13/11, apagados pela própria coleta, valiam para a tabela antiga do Raio-X. A decisão de 25/11 cobre todos os registros do produto ("as chamadas, os eventos, os casos") e a substitui.
- **O que não se apaga pelo prazo:**
  - a pendência aberta;
  - o caso aberto;
  - a evidência de um período congelado ainda não vencido.

## Como os apps leem (as lentes)

- **Um CDS de interface por objeto** (`ZI_AIG_<OBJETO>`) e um de consumo por lente.
- **As mudanças de estado são actions RAP** com a validação dentro, nunca um UPDATE solto. Assim a prova ao fechar, e a opção "outra pessoa confere" quando a empresa a ligar, valem em qualquer caminho.
- **A autorização segue o item 3 da auditoria:** ver pede `S_ADMI_FCD` AUDD, mudar pede AUDA. O objeto próprio da Evidência é só criar e exibir.
- **Os apps refeitos** (o passo 6) leem só por esses serviços OData V4: nada de `fetch()` em handler próprio. Testes e i18n são regra de toda EF de app.

## Fora do escopo

- **A aprovação genérica e o My Inbox:** a EF do passo 4.
- **O evento normalizado do Raio-X** (`ZAIG_RX_EVENTO`) e a linha do tempo: a EF do Raio-X.
- **A foto diária de cada lente:** cada EF de app.
- **A saída para fora** (SOC, chamado, carimbo de tempo).
- **O conteúdo que nós mantemos** (o Patch Day).
- **O assistente de conexão de IA:** a EF da conexão de IA.
- **A integração com o SAP GRC.**

## Os critérios de aceite

| ID | O critério | Como se prova |
|---|---|---|
| CA01 | Os oito objetos existem, com uma tabela por conceito | As tabelas novas e as acrescidas ativas no S/4. Nenhuma das duplicadas das pesquisas (`ZAIG_TC_*`, `ZAIG_EV_CONTROLE`, `ZAIG_SAUDE`…) criada |
| CA02 | O ciclo inteiro roda com uma chamada real | Uma IA de prova faz pela porta uma chamada que uma regra pega. Aparecem o fato (`ZAIG_CH_FATO`), o achado com a versão (`ZAIG_CH_ACHADO`), o caso aberto pela soma de pontos em 24 horas, a pendência com dono e, ao fechar, a evidência |
| CA03 | Fechar exige a prova, sem segunda pessoa por padrão | Fechar sem prova é recusado pela action. Com a prova, quem corrigiu fecha e a evidência é gerada. Com a opção "outra pessoa confere" ligada para aquele tipo, o mesmo usuário é recusado e outro fecha |
| CA04 | O humano é o dono | A `ZAIG_CHAMADA` grava o dono da IA. Um campo de "humano" mandado no pedido é ignorado |
| CA05 | Nenhum titular gravado | Nenhuma tabela nova guarda chave de BP, cliente, fornecedor, empregado, CPF ou valor de campo. A conferência lê o dicionário das tabelas novas |
| CA06 | A retenção pelo job | Dados de teste com data vencida: o job apaga o vencido, mantém o caso aberto, a pendência aberta e a evidência congelada, e grava quanto apagou. Nada é apagado na chamada da IA |
| CA07 | A saúde do controle é calculada | Um controle com a regra desligada fica "Crítico". Com a regra ligada e a evidência recente, fica "Saudável". A frase diz o porquê |
| CA08 | A exceção e o silêncio | Com exceção, a regra não age na identidade. Com silêncio, o achado é gravado e não abre caso. Os dois vencem na data |
| CA09 | A evidência só inclui | Uma alteração na `ZAIG_EVID` por fora da classe é recusada (manutenção bloqueada e autorização). Quem coletou não valida |
| CA10 | O teste de cada objeto | Uma ABAP Unit por objeto (as transições de estado e as regras do objeto), todas verdes no S/4 |
| CA11 | Nenhuma decisão contrariada | A revisora cruza com `docs/decisoes/` |
| CA12 | Quem mexe no registro por fora deixa rastro e alerta | O log de tabela ligado nas quatro tabelas (as configurações técnicas e o parâmetro do sistema conferidos no S/4). Uma alteração de teste por fora da classe aparece no log de tabela, e a regra L do Raio-X abre o alerta. A limpeza pelo job não gera alerta |

## As decisões técnicas desta EF

Combinadas entre a construção e a revisora em 25/11. São escolhas de desenho, não decisões do Renato.

- **Sem segundo aprovador** ([menos é mais](../docs/decisoes/2026-11-25-menos-e-mais-sem-segundo-aprovador-e-sem-virar-um-novo-grc.md)): mudar regra não pede segunda pessoa, e a aprovação do passo 4 tem um aprovador como padrão. O "outra pessoa confere" da pendência é opção da empresa, desligada de fábrica. Cada funcionalidade passa pelo filtro: quantos casos de verdade precisam disso?
- **O parâmetro `rec/client`** é configuração do sistema: a construção não mexe nele. Ela liga a flag "registrar mudanças" nas tabelas e mostra o valor do parâmetro na prova. Se estiver desligado, ligar é passo do Renato, e o CA12 fica parcial até lá.
- **O humano, enquanto a porta está presa na reserva,** vai por um gancho no motor, que grava o dono na linha da `ZAIG_CHAMADA` logo depois da inclusão. É **provisório**:
  - quando a porta soltar, o dono entra no próprio INSERT;
  - o gancho sai, porque uma alteração no registro contradiz o "só inclusão";
  - até lá, a regra de integridade do Raio-X trata essa alteração da classe do produto como legítima;
  - o CA04 só se valida com a versão definitiva.
- **Os pontos do caso:** pela gravidade da regra, com baixa 1, média 3, alta 5 e crítica 10. O limiar padrão é 10, na `ZAIG_CONFIG`, e a empresa o muda. O efeito barrar abre o caso sozinho.
- **A identidade do achado do Raio-X:** pelo usuário SAP (`ZAIG_AGENTE-USUARIO`), com três casos:
  - se o usuário é de uma IA só, o caso é dela;
  - se é de mais de uma (o usuário compartilhado, a P02), o caso vai para o usuário, marcado "compartilhado", e nunca para uma IA escolhida ao acaso;
  - se não é de nenhuma, o caso abre marcado "identidade descoberta (sem IA cadastrada)".
  - **A linha de Descoberta na `ZAIG_AGENTE`** só nasce quando há sinal de que é uma IA ou um robô: a F01 (a IA por fora) ou uma regra L de padrão de agente. Ela não nasce para todo usuário com caso. Os usuários entregues pela SAP (SAP_SYSTEM, BGRRFDEST, DDIC…) e os de pessoa nunca viram Descoberta ([o Raio-X separa usuário de pessoa, técnico e da SAP](../docs/decisoes/2026-11-18-o-raio-x-separa-usuario-de-pessoa-usuario-tecnico-e-usuario.md)). Fora disso, a lista de IAs se encheria de usuários que não são IA.

## A entrega

A DEV marca cada critério com a data e a prova; a revisora marca o "validado".

- [x] CA01, os oito objetos, uma tabela por conceito. 25/11/2026, DEV (IA). Prova:
  - as 11 tabelas novas ativas no S/4: `ZAIG_CONTROLE`, `ZAIG_CTRL_REGRA`, `ZAIG_CTRL_NORMA`, `ZAIG_RISCOS`, `ZAIG_RISCO_CTRL`, `ZAIG_CASO`, `ZAIG_CASO_ACH`, `ZAIG_PEND`, `ZAIG_EVID`, `ZAIG_CH_FATO` e `ZAIG_CH_ACHADO` (DD02L, `as4local = A`);
  - os campos novos ativos na `ZAIG_AGENTE` (tipo, origem), na `ZAIG_CHAMADA` (humano), na `ZAIG_RG_EXC` (tipo, dono, compensatório) e na `ZAIG_CONFIG` (o limiar do caso, os prazos de retenção e o "outra pessoa confere");
  - nenhuma das duplicadas na TADIR (`ZAIG_TC_*`, `ZAIG_EV_CONTROLE`, `ZAIG_SAUDE`, `ZAIG_EV_MAPA`);
  - **o risco mora na `ZAIG_RISCOS`**, e não na `ZAIG_RISCO`: o nome `ZAIG_RISCO` está preso numa reserva do Speed Up (`int_701cd44f…`, a criação em paralelo de 25/11), e a reserva não se contorna. Se o Renato soltar a reserva, dá para renomear.
- [x] CA02, o ciclo inteiro com uma chamada real. 25/11/2026, DEV (IA). Prova: `ZCL_AIG_OBJ_PROVA` (F9), evi_66f8798e e evi_fdded467. A PROVA-OBJETOS chama a porta (`sap_ler_tabela` T001), e a P02 (o usuário compartilhado) pega a chamada. Aparecem:
  - o fato T001 TABELA na `ZAIG_CH_FATO`;
  - o achado P02, versão 1, efeito A, 3 pontos, na `ZAIG_CH_ACHADO`;
  - o caso aberto na 3ª chamada, com 12 pontos ≥ o limiar 10 em 24 horas e o humano "Dono de prova (Renato)";
  - a análise, e o fechamento como "virou pendência", que cria a pendência com o dono e o prazo;
  - ao fechar a pendência, a evidência (tipo PENDENCIA).

  Pelo RAP: `ZCL_AIG_OBJ_PROVA3`, evi_f8bd839e. As actions `Caso~analisar` e `Caso~fechar` (P) criam a pendência no save, e o fechamento sem classificação válida é recusado pela action.
- [x] CA03, fechar exige a prova, sem segunda pessoa por padrão. 25/11/2026, DEV (IA). Prova: evi_fdded467 (a classe) e evi_f8bd839e (o RAP):
  - fechar sem prova é recusado ("Fechar exige a prova: anexe o que mostra que foi corrigido."), pela classe e pela action `Pendencia~fechar`;
  - com a prova, quem corrigiu (RXTIEZZI) fecha, e a evidência é gerada, pela classe e pela action;
  - com o "outra pessoa confere" ligado para o tipo C (`ZAIG_CONFIG-PEND_CONFERIR`), o mesmo usuário é recusado ("Outra pessoa confere: RXTIEZZI corrigiu…"). Corrigida por OUTRA_PESSOA, a pendência fecha;
  - o "outra pessoa" é simulado: o S/4 de teste tem um usuário só, e a correção foi gravada em nome de OUTRA_PESSOA;
  - **a opção ligada pela action RAP** espera o behavior pool novo (abaixo, "O que ficou preso"). A action que roda hoje aplica o padrão de fábrica (a opção desligada); a opção ligada está provada pela classe.
- [x] CA04, o humano é o dono. 25/11/2026, DEV (IA). Prova: evi_fdded467. O pedido manda `"humano":"HACKER"` nos argumentos e nos params; a `ZAIG_CHAMADA-HUMANO` grava "Dono de prova (Renato)", o dono cadastrado. **Provisório**, como combinado: o gancho no motor grava o humano logo depois da inclusão. Ele só sai, e o CA04 só se valida, quando a porta soltar a reserva e o dono entrar no próprio INSERT.
- [x] CA05, nenhum titular gravado. 25/11/2026, DEV (IA). Prova: `ZCL_AIG_OBJ_PROVA2`, evi_569832c6. Os 119 campos das 11 tabelas novas foram lidos na DD03L: nenhum campo, elemento de dado nem domínio de titular (KUNNR, LIFNR, PERNR, PARTNER, STCD1/2, CPF, CNPJ, NAME1, VALOR, e-mail, telefone). No conteúdo, nenhum texto de achado com formato de CPF ou CNPJ, e o fato guarda só o objeto e a categoria.
- [x] CA06, a retenção pelo job. 25/11/2026, DEV (IA). Prova: evi_569832c6 e evi_6af12c37. O job `ZAIG_LIMPEZA` está agendado todo dia às 02:00 (evi_d96c4921) e foi rodado de verdade na prova (`ZAIG_LIMPEZA_PROVA`, status F):
  - os dados de teste de 2024 saíram (a chamada, o fato, o achado, o caso fechado, a evidência solta e o achado do Raio-X);
  - ficaram o caso aberto, a pendência aberta e a evidência do período congelado;
  - o rastro ficou numa evidência LIMPEZA, com quanto saiu de cada tabela;
  - a coleta do Raio-X não apaga mais os 30 dias.

  **Aberto:**
  - o `limpar()` no `initialize` da porta só sai quando a porta soltar a reserva. Até lá, a guarda dele foi posta em 365 dias, o mesmo prazo do job, e ele não apaga nada dentro da retenção;
  - o job roda com o RXTIEZZI: o usuário técnico próprio é passo do Renato (não crio usuário).
- [x] CA07, a saúde do controle calculada. 25/11/2026, DEV (IA). Prova: evi_bd294df7:
  - CPROVA02, com a P03 desligada: "Crítico: as 1 regras deste controle estão desligadas.";
  - CPROVA01, com a P02 ligada e a evidência de hoje: "Saudável: 1 regra(s) ligada(s), nenhum achado sem tratamento e evidência de 0 dia(s).";
  - CPROVA03, sem evidência: "Em risco: nenhuma evidência coletada.";
  - o risco RPROVA01, com inerente 20: residual 12, porque só o controle saudável reduz;
  - no OData, a saúde e o residual são campos calculados (`ZC_AIG_CONTROLE`, `ZC_AIG_RISCO`, pela `ZCL_AIG_OBJ_CALC`).
- [x] CA08, a exceção e o silêncio. 25/11/2026, DEV (IA). Prova: evi_66f8798e e evi_fdded467, na P02 da PROVA-OBJETOS:
  - com exceção (tipo E), a regra não age: 0 achados;
  - com a exceção vencida (ontem), a regra volta: 1 achado;
  - com silêncio (tipo S), em 5 chamadas o achado é gravado (`silenciado = X`) e nenhum caso abre;
  - com o silêncio vencido, o achado volta a contar.

  O silêncio não isenta no motor: a `ZCL_AIG_RG_CONTEXTO`, e o ISENTA da `ZCL_AIG_REGRAS` pela sessão da auditoria.
- [x] CA09, a evidência só inclui. 25/11/2026, DEV (IA). Prova: evi_569832c6 e evi_f8bd839e:
  - a `ZAIG_EVID` tem a manutenção não permitida (DD02L `mainflag = N`);
  - a classe recusa alterar e apagar;
  - validar e congelar são linhas novas (tipo VALIDACAO e CONGELA): a original não muda (estado gravado C, calculado V);
  - quem coletou não valida, recusado pela classe e pela action `Evidencia~validar`;
  - o BO `ZI_AIG_EVID` não tem update nem delete;
  - a alteração por programa fora da classe fica no log de tabela e alerta pela L19 (CA12).

  **Aberto:** o objeto de autorização próprio, só criar e exibir. Criar objeto de autorização é mexer em autorização, então espera o OK do Renato. Até lá, mudar pede o S_ADMI_FCD AUDA, e ver pede o AUDD (o DCL `ZAIG_OBJETOS`).
- [x] CA10, o teste de cada objeto. 25/11/2026, DEV (IA). Prova: `ZCL_AIG_OBJETOS_TESTE`, 13 de 13 verdes no S/4 (evi_15deeac5 e evi_9693c8dd, depois da EF 1.4). É uma ABAP Unit por objeto: a identidade, a regra (os pontos), o controle (a saúde), o risco (o residual), o caso (abrir pelos pontos, as transições), a pendência (as transições, a prova e o "outra pessoa confere", o prazo), a exceção, a evidência (só inclui, quem coletou) e a retenção.
- [ ] CA11, nenhuma decisão contrariada (é da revisora).
- [x] CA12, quem mexe no registro por fora deixa rastro e alerta. 25/11/2026, DEV (IA). Prova: evi_eeacf325 e evi_569832c6:
  - o log de tabela está ligado nas quatro tabelas (DD09L `protokoll = X`, pela `ZCL_AIG_OBJ_LOG`), e o `rec/client` é ALL no S/4;
  - uma alteração de teste na `ZAIG_CH_ACHADO`, por fora da classe, aparece no log;
  - a L19 ("Registro do produto mexido por fora", CRÍTICA, no catálogo e ligada) entra na coleta do Raio-X e abre o caso;
  - as 5 linhas do `ZAIG_LIMPEZA` no log não alertam;
  - a L19 também alerta a gravação desligada (DD09L ou `rec/client`), a hora com chamadas e sem log (o log limpo) e o RSTBPDEL; hoje, 0 alertas.

### O volume do log de tabela (a dúvida da Evidência, medida)

Medido no S/4 em 25/11:
- o log grava cada inclusão, sem filtro por operação;
- por chamada, a `ZAIG_CHAMADA` grava 1.332 bytes na inclusão e mais 1.332 na alteração provisória do humano, e o fato e o achado gravam 258 e 632 bytes;
- isso dá cerca de 3,5 KB de log por chamada hoje, e 2,2 KB quando a porta gravar o humano no INSERT;
- com 10 mil chamadas por dia, são cerca de 22 MB por dia, ou 8 GB por ano na DBTABLOG.

A escolha entre o log nas quatro tabelas e a sequência sem buraco é do Renato, com este número.

### O que ficou preso no Speed Up (a reserva não se contorna)

- **Os três behavior pools** (`ZBP_AIG_CASO`, `ZBP_AIG_PEND` e `ZBP_AIG_EVID`): uma gravação de linha com mais de 255 caracteres foi recusada (400) e ficou presa. A reconciliação não está disponível para o `object.write`.
  - No S/4 roda a versão anterior, que funciona.
  - O repositório tem a nova, que mostra a mensagem de recusa inteira (hoje ela corta em 50 letras) e passa a origem para o "outra pessoa confere" pela action.
- **As classes de console `ZCL_AIG_OBJ_INSTALAR` e `ZCL_AIG_OBJ_LOGTAB`**: presas no `class.run` depois de um 500 (CALL_FUNCTION_PARM_UNKNOWN, nada gravado), e substituídas pela `ZCL_AIG_OBJ_JOB` e pela `ZCL_AIG_OBJ_LOG`. As duas ficam vazias no S/4 e só se apagam com o OK do Renato.
- **A `ZAIG_RISCO`**: o nome está preso (veja o CA01).

**Validação da revisora em 25/11, no S/4** (rodei de novo as provas e conferi o dicionário por conta própria):
- **CA01 validado:** as tabelas novas estão ativas, e nenhuma das duplicadas (`ZAIG_TC_*`, `ZAIG_EV_*`, `ZAIG_SAUDE`) existe (`evi_341a3871…`). Duas notas:
  - o Risco mora na `ZAIG_RISCOS`, porque `ZAIG_RISCO` está presa numa reserva. Ao lado da `ZAIG_RG_RISCO` (o resumo de achados), o nome confunde. Renomear quando a reserva soltar;
  - há duas tabelas da R20, que saiu por decisão do Renato: a `ZAIG_RG_BLOQ` ("usuários travados pela regra") e a `ZAIG_RG_NBLOQ` ("usuários que a R20 nunca trava"). São sobras e saem com o OK do Renato, junto com as outras sobras ([SEM_RIEVO](../docs/SEM_RIEVO.md)).
- **CA02, CA03 e CA08 validados:** a `ZCL_AIG_OBJ_PROVA` com chamadas reais (`evi_8d5174fa…`). O caso abriu por 15 pontos (o limiar é 10). Fechar sem prova é recusado, e quem corrigiu fecha. Com a opção "outra pessoa confere", o mesmo usuário é recusado. A exceção e o silêncio agem e vencem na data.
- **As actions RAP validadas:** a `ZCL_AIG_OBJ_PROVA3` (`evi_2cf94fd8…`). O BO da evidência não tem update nem delete.
- **CA05, CA06, CA07, CA09 e CA12 validados:** a `ZCL_AIG_OBJ_PROVA2` (`evi_45d0a8bf…`):
  - CA05: 119 campos das 11 tabelas, nenhum de titular;
  - CA06: o job rodou de verdade, apagou o vencido e manteve o caso aberto, a pendência aberta e o período congelado;
  - CA07: a saúde e o residual calculados;
  - CA09: a evidência só inclui, e quem coletou não valida;
  - CA12: o log de tabela ligado nas quatro tabelas (conferi a flag na DD09L, `evi_e397e4f3…`) e o `rec/client` ativo. A L19 pegou a alteração de teste por fora, e a limpeza pelo job não alertou.
- **CA10 validado:** a `ZCL_AIG_OBJETOS_TESTE`, 13 de 13 (`evi_7fec8009…`).
- **CA04:** a lógica está provada (o "HACKER" do pedido foi ignorado e o dono gravado), mas pelo gancho provisório. A validação de vez fica para quando a porta soltar.
- **CA11 validado:** cruzei com as decisões. A retenção é do cliente com o job, o humano é o dono, o caso é por pontos em 24 horas, nenhum titular é gravado, não há segundo aprovador obrigatório (o "outra pessoa confere" está desligado de fábrica), a integridade vem pelo log de tabela com a L19 e não há lacre. A validação da evidência ("quem coletou não valida") não conta como segundo aprovador: é um ato opcional, e a saúde do controle usa a idade da evidência, não a validação.
- **Uma nota de higiene:** as provas deixam no S/4 dados com prefixo de prova (PROVA-OBJETOS, CPROVA, RPROVA, os casos). Eles entram nos números do Painel. Marcar ou limpar ao fim de cada rodada.

## O que está aberto

Nada aberto com o Renato nesta EF. Só a medição do volume do log de tabela, na Evidência.

## Histórico de versões

| Versão | Data | O que mudou |
|---|---|---|
| 1.6 | 25/11/2026 | A Descoberta na ZAIG_AGENTE só com sinal de IA ou robô (a F01 ou uma regra L), nunca para usuário da SAP nem de pessoa |
| 1.5 | 25/11/2026 | A validação da revisora no S/4: CA01 a CA03 e CA05 a CA12 validados; o CA04 espera a porta; as notas (o nome ZAIG_RISCOS, as sobras da R20, os dados de prova) |
| 1.4 | 25/11/2026 | Menos é mais: sem segundo aprovador; a pendência fecha com a prova, e "outra pessoa confere" vira opção desligada de fábrica (CA03) |
| 1.3 | 25/11/2026 | As decisões técnicas combinadas com a construção: os dois aprovadores no passo 4, o rec/client, o gancho provisório do humano, os pontos e o limiar, a identidade do Raio-X com o usuário compartilhado |
| 1.2 | 25/11/2026 | Sem restrição a tabela Z (critério, não proibição); o Raio-X também alerta quem limpar o log ou desligar a gravação; a dúvida do volume do log de tabela, com a alternativa da sequência sem buraco |
| 1.1 | 25/11/2026 | A integridade da evidência decidida: o log de tabela do SAP e o alerta do Raio-X; o lacre só se um auditor pedir (CA12) |
| 1.0 | 25/11/2026 | A primeira versão: os oito objetos com uma tabela por conceito, o fato de cada chamada sem titular, a retenção pelo job, as lentes por OData V4 e onze critérios de aceite |
