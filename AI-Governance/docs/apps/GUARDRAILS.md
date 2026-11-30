# Guardrails por dentro

Como o app **Guardrails** ("O que vale?", o antigo Regras) deve funcionar por dentro do S/4HANA do cliente: o que o mercado faz com motores de regra, o que o SAP já oferece para construir cada peça, os fluxos passo a passo, o desenho das telas e dos objetos, o veredito de cada peça (dá agora, precisa de algo, não dá) e o que o dono precisa decidir. Pesquisa de 25/11/2026.

Parte do que existe: o catálogo único ([REGRAS_DE_GOVERNANCA.md](../REGRAS_DE_GOVERNANCA.md)), a EF do motor por BAdI ([EF_MOTOR_DE_REGRAS.md](../../funcional/EF_MOTOR_DE_REGRAS.md)) e o pedido do catálogo dos apps ([CATALOGO_DOS_APPS.md §3.3](../CATALOGO_DOS_APPS.md)).

**Como ler os selos.** Cada afirmação leva um selo e o link:
- **[Fato]**: documentação técnica oficial de quem faz o produto (help.sap.com, documentação ABAP, SAP Learning, nota/KBA da SAP, Microsoft Learn, documentação da OPA, especificação MCP, central de ajuda da Hyperproof e da ServiceNow) ou o código e os documentos deste repositório;
- **[Fonte de fornecedor]**: página de produto, blog ou notícia do próprio fornecedor, sem conferência independente;
- **[Fórum]**: SAP Community, blogs de terceiros (SAP Press, SAPinsider, dev.to), listas e comentários;
- **[Inferência]**: conclusão minha a partir das fontes e do código.

Sem estimativa de horas ([a decisão](../decisoes/2026-11-25-sem-estimativa-de-horas-a-complexidade-no-lugar.md)): cada peça leva a complexidade (baixa, média, alta).

---

## Em uma página

**O mercado repete um ciclo só, e o nosso motor já tem metade dele.** Rascunho, revisão com aprovação, teste sem efeito (simular ou observar), ligar, medir o ruído, ajustar, aposentar. O GRC da SAP aprova a mudança de risco por workflow ([Fórum](https://blogs.sap.com/2015/08/27/risk-maintenance-workflow/)); a ServiceNow passa a política por Rascunho, Revisão, Aguardando aprovação, Publicada e Aposentada ([Fato](https://www.servicenow.com/docs/r/xanadu/governance-risk-compliance/policy-and-compliance-management/pc-policy-life-cycle-ovrvw.html)); o Purview simula a política antes de aplicar e guarda o resultado separado ([Fato](https://learn.microsoft.com/en-us/purview/dlp-simulation-mode-learn)); o Gatekeeper da OPA tem `dryrun`, `warn` e `deny` ([Fato](https://open-policy-agent.github.io/gatekeeper/website/docs/violations)); a Drata simula contra um ano de tráfego real e sobe a política por Training, Recommendation e Active ([Fonte de fornecedor](https://drata.com/about/news/drata-extends-trust-management-platform-to-continuously-monitor-and-govern-ai-agents), [Fonte de fornecedor](https://drata.com/products/governance/agents)). A EF do motor já pede o "observar", a simulação, a versão da regra e o achado com a versão (RF06, RF07, RF09, RF10). Falta o que dá governança à própria regra: o pedido de mudança com quatro olhos, a versão guardada a cada mudança, o documento de modificação e a saúde do controle.

**O núcleo fica em ABAP puro, sem BRF+.** O BRF+ tem tabela de decisão, simulação, versão e transporte ([Fato](https://help.sap.com/saphelp_ewm900/helpdata/en/e8/5a3734b501435dba895d2c1337a505/content.htm); [Fato](https://help.sap.com/erp_mdg_addon70/helpdata/en/52/303db6da2145fe859b0d2fa9fad30f/content.htm)), mas traria um segundo motor ao lado do BAdI, uma tela que não é Fiori e o dilema do tipo de armazenamento (o que é customizing pede transporte em produção) ([Fórum](https://answers.sap.com/questions/13069825/decision-table-in-brfplus-to-be-updated-without-tr.html)). O BAdI do kernel (`GET BADI`/`CALL BADI`), que a EF já escolheu, é o caminho rápido e o jeito SAP de deixar o cliente pôr a regra dele ([Fato](https://help.sap.com/SAPhelp_nw73/helpdata/en/8f/f2e540f8648431e10000000a1550b0/content.htm)). O BRF+ pode entrar depois, como uma regra do cliente que chama uma função BRF+ por dentro do BAdI [Inferência].

**Simular no histórico dá agora, com três limites honestos.** O AVALIAR é puro (RF04), então dá para rodá-lo sobre a `ZAIG_CHAMADA` ([Fato](../../funcional/EF_MOTOR_DE_REGRAS.md)). O assistente já conta "quantas chamadas de 7 dias a regra teria pego" ([Fato](../../tecnico/regras/zcl_aig_rg_api.clas.abap)). Os limites: a regra que olha a resposta não simula (a resposta não é guardada); a chamada guarda um alvo e um ID de regra só, então uma chamada com vários objetos ou vários achados não se reconstrói inteira ([Fato](../../tecnico/central-de-agentes/zaig_chamada.tabl.asddls)); e a simulação mostra o efeito de primeira ordem (o que teria sido barrado), nunca o que a IA teria feito depois [Inferência]. Para a simulação ser fiel, cada chamada precisa guardar o fato que a regra leu, como o log de decisão da OPA guarda a entrada inteira e a revisão da política ([Fato](https://www.openpolicyagent.org/docs/management-decision-logs)).

**"A IA nunca passa do humano" tem dois caminhos, e só um é garantia completa.** Se a chamada roda com o usuário SAP do humano (principal propagation, a identidade da pessoa levada até o SAP por OAuth), toda checagem do SAP já vale para ele, e o acesso da IA só estreita: é o modelo da SAP para o Joule ([Fato](https://architecture.learning.sap.com/docs/ai-native-north-star-architecture/frequently-asked-questions)). Se a chamada roda com o usuário técnico da IA, a porta pode perguntar ao SAP com `AUTHORITY-CHECK ... FOR USER <humano>` ([Fato](https://eduardocopat.github.io/abap-docs/7.54/abapauthority-check)), mas só nas checagens que a própria porta faz (ler tabela, ler fonte, buscar); o código standard que a ferramenta chama checa o usuário técnico, não o humano [Inferência]. Dá agora para as ferramentas de leitura; a garantia completa precisa do OAuth com a pessoa no cliente.

**O firefighter da IA é o mesmo ciclo do GRC, aplicado ao acesso da IA.** No EAM do GRC há o FF ID, o dono (que atribui), o controlador (que revisa o log), o código de motivo e o workflow de revisão do log ([Fato](https://help.sap.com/saphelp_grcac10/helpdata/en/37/e288bf205342e19dcc89d93a9f0a3d/content.htm); [Fórum](https://blogs.sap.com/2019/06/26/sap-grc-access-control-10.x-firefighter-id-controller-log-report-review-workflow/)). Na IA, a elevação vira uma função a mais no acesso dela, com motivo, prazo e aprovador que não é quem pediu; a sessão sai marcada em cada chamada, e a revisão vira pendência na Central de Ação [Inferência]. Complexidade alta, pelo fluxo de aprovação e pelo fechamento automático.

**A aprovação humana antes da ação de risco é uma chamada que espera.** A porta não executa: grava o pedido com o resumo (hash) do que seria feito, o aprovador decide na Central de Ação (ou no My Inbox, pelo workflow do SAP), e a IA chama de novo com o número do pedido; a porta só executa se o pedido aprovado bate com a chamada [Inferência]. O MCP já tem um jeito de o servidor pedir algo ao usuário no meio da chamada (elicitation), mas ele é para quem está na frente da IA, não para um aprovador diferente ([Fato](https://modelcontextprotocol.io/specification/2025-11-25/client/elicitation)).

**Desempenho: o custo está no histórico e na autorização, não no BAdI.** O BAdI do kernel com o estado lido uma vez por chamada (RF12) é barato ([Fato](https://help.sap.com/SAPhelp_nw73/helpdata/en/8f/f2e540f8648431e10000000a1550b0/content.htm)). O que pode pesar: a regra de combinação ou de volume que lê o histórico do dia, a checagem `FOR USER` objeto por objeto e a regra do cliente mal escrita. A resposta é a tabela agregada por IA e dia, o resultado guardado por alguns minutos e o tempo de cada regra medido, com a regra lenta marcada na tela [Inferência]. A `ZAIG_CHAMADA` já guarda `duracao_ms` ([Fato](../../tecnico/central-de-agentes/zaig_chamada.tabl.asddls)).

| Peça | Veredito | Complexidade |
|---|---|---|
| Modo observar | Dá agora (RF06) | Baixa |
| Simular no histórico (regras "antes" e de registro) | Dá agora; fiel com o fato guardado por chamada | Média |
| Simular regra "depois" (sobre a resposta) | Não dá sem guardar a resposta, o que fere a LGPD | — |
| Ligar com quatro olhos, versão e volta atrás | Dá agora | Média |
| Documento de modificação na mudança de regra | Dá agora (objeto SCDO) | Baixa |
| Saúde do controle em três cores | Dá agora | Média |
| Silenciar o ruído e medir o alarme falso | Dá agora | Baixa |
| Política em português que vira regra | Dá agora, com o agente fora do SAP só rascunhando | Média |
| Conteúdo atualizado com revisão | Dá agora (RF10) | Baixa |
| A IA nunca passa do humano | Dá agora nas ferramentas de leitura; completo precisa do OAuth com a pessoa | Média (leitura) / Alta (completo) |
| Firefighter da IA | Dá agora | Alta |
| Aprovação humana antes da ação de risco | Dá agora; espera as ferramentas de escrita (P13 a P15 estão "em breve") | Alta |
| Ferramenta travada à versão aprovada | Dá agora | Baixa |
| Portão do código escrito por IA | Dá agora (BAdI do transporte e ATC) | Média |
| Regras de uso (volume, dado pessoal fora da PRD, escrita em PRD com aprovador) | Volume já existe; o resto dá agora, com a declaração do cliente sobre o que é dado real | Média |

---

## 1. Como o mercado constrói motores de regra e o ciclo de vida deles

### 1.1 O ciclo, produto por produto

| Produto | Simulação | Teste sem efeito (observar) | Versão | Aprovação da mudança | Ruído |
|---|---|---|---|---|---|
| SAP GRC Access Control | Análise de risco simulada (atribuição de papel antes de atribuir) | — | Gerar as regras de novo após cada mudança | Workflow MSMP para risco e função | Controle mitigador com validade |
| SAP Process Control | Consulta ad hoc sobre a regra de negócio | — | — | — | Critério de deficiência por nível |
| SAP BRF+ | Ferramenta de simulação da função | — | Versão por objeto ou aplicação | Pelo transporte | — |
| SAP Business Integrity Screening | Calibração sobre período histórico | — | Cada calibração salva vira versão inativa | — | "Find Best Values" com alertas confirmados e falsos |
| Drata | Um ano de tráfego real | Training e Recommendation | — | — | — |
| ServiceNow | — | — | Política com estados | Aguardando aprovação | Exceção com validade |
| Microsoft Purview DLP | Modo de simulação, até 15 dias | A simulação substitui o "Test" | Cópia v1 → v2 | — | Relatório de falso positivo e de "override" |
| OPA / Gatekeeper | Repetir a decisão com a entrada guardada | `dryrun` e `warn` | Revisão do bundle em cada decisão | Fora da OPA (repositório) | — |

As fontes de cada linha estão nas seções abaixo.

### 1.2 SAP GRC Access Control: a regra é gerada da biblioteca de risco

- A hierarquia é rule set > risco > função > ação (transação) > permissão (objeto de autorização e valores); um risco pode estar em vários rule sets e uma função em vários riscos [Fórum](https://blog.sap-press.com/rulesets-in-sap-access-control).
- Três tipos de risco: segregação de funções (duas ou mais funções em conflito), ação crítica e permissão crítica; os dois últimos têm uma função só [Fato](https://learning.sap.com/courses/discovering-the-main-functionalities-of-sap-access-control/building-a-rule-set_b02d61c0-e8aa-48ed-81ae-ea65d320798e).
- As regras não se escrevem à mão: saem da biblioteca, pelo job `GRAC_GENERATE_RULES`; sem gerar de novo, a mudança no rule set não vale na análise [Fórum](https://blog.sap-press.com/rulesets-in-sap-access-control). Duas funções com duas transações cada dão quatro regras [Fórum](https://blog.sap-press.com/rulesets-in-sap-access-control).
- O "Risk Terminator" analisa na hora em que se atribui o papel (SU01, SU10, PFCG), de forma preventiva ou detectiva; o uso típico é varrer a mudança de papel no DEV e simular a atribuição no PRD [Fórum](https://blog.sap-press.com/rulesets-in-sap-access-control).
- A mudança de risco pode exigir aprovação: o parâmetro 1063 (Risk Maintenance) em YES manda o item de workflow ao dono do risco, pelo processo MSMP `SAP_GRAC_RISK_APPR` [Fórum](https://blogs.sap.com/2015/08/27/risk-maintenance-workflow/). A manutenção de função também é área de workflow [Fato](https://learning.sap.com/courses/exploring-the-fundamentals-of-sap-system-security/describing-sap-access-control).
- O transporte do rule set é por arquivos: baixar com `GRAC_DOWNLOAD_RULES`, subir com `GRAC_UPLOAD_RULES` e gerar de novo no destino [Fórum](https://blogs.sap.com/2016/09/27/transport-grc-risk-library-or-upload-resolving-the-dilema/). O conteúdo standard vem em BC Set, ativado na SCPR20 [Fórum](https://blog.sap-press.com/rulesets-in-sap-access-control).
- O histórico de mudança tem buracos conhecidos: há a tela de histórico de risco e função e a comparação de rule sets, mas subir risco e função de DEV para PRD apagava o histórico (2010) [Fórum](https://archive.sap.com/discussions/thread/1760084).

**O que tiramos:** o nosso "função + contexto" já é o modelo do GRC; o que não copiar é a regra gerada por job separado (a regra vale na hora em que é aprovada) e o transporte por arquivo que perde o histórico [Inferência].

### 1.3 SAP Process Control: a regra de negócio sobre uma fonte de dados

- A ordem é fonte de dados → regra de negócio sobre ela → regra atribuída ao controle → job agendado [Fórum](https://blogs.sap.com/2022/01/10/sap-process-control-abap-report-monitor-value-scenario-12.0-technical-configuration-and-pre-requisites/).
- O critério de deficiência diz quando o resultado é defeito, com nota Alta, Média, Baixa ou "Revisão necessária"; sem achado, o job fica "Adequate" [Fórum](https://community.sap.com/t5/additional-q-a/grc-pc-deficiency-criteria-in-business-rules/qaq-p/8789452). A fonte "ABAP Report" não aceita critério de deficiência [Fórum](https://community.sap.com/t5/additional-q-a/grc-pc-deficiency-criteria-in-business-rules/qaq-p/8789452).
- A SAP registra um caso em que o job não devolveu deficiência e a consulta ad hoc sobre a mesma regra e período devolveu [Fato](https://userapps.support.sap.com/sap/support/knowledge/en/2166885) (título da KBA).

**O que tiramos:** o "controle com nota de deficiência" é o que a nossa saúde do controle precisa alimentar, e a mesma regra tem de dar o mesmo resultado no job e na simulação (o AVALIAR puro garante isso) [Inferência].

### 1.4 SAP BRF+: regra de negócio sem código

- É do ABAP desde o NetWeaver 7.0 EhP1 e está na licença do NetWeaver sem custo extra [Fórum](https://en.wikipedia.org/wiki/BRFplus).
- Tem tabela de decisão, árvore, fórmula e acesso a banco; a função e a expressão podem ser simuladas, e o log ajuda a conferir [Fórum](https://en.wikipedia.org/wiki/BRFplus). A ferramenta de simulação usa o trace e mostra os passos para os parâmetros dados [Fato](https://help.sap.com/saphelp_ewm900/helpdata/en/e8/5a3734b501435dba895d2c1337a505/content.htm).
- A versão é opcional, por objeto ou aplicação, e permite refazer o comportamento de uma data passada [Fórum](https://en.wikipedia.org/wiki/BRFplus). O trace "lean" exige todos os objetos versionados [Fato](https://help.sap.com/saphelp_ewm900/helpdata/en/e8/5a3734b501435dba895d2c1337a505/content.htm).
- O tipo de armazenamento (sistema, customizing ou dado mestre) decide o transporte e não muda depois de criada a aplicação [Fato](https://help.sap.com/erp_mdg_addon70/helpdata/en/52/303db6da2145fe859b0d2fa9fad30f/content.htm). A versão dependente de transporte só vale para sistema e customizing [Fato](https://help.sap.com/doc/saphelp_mdg80/8.0.5/en-US/b8/6d3a3f7871432d9692758ad85466c4/content.htm).
- Para manter a tabela de decisão em produção sem transporte, a comunidade separa duas aplicações: a função em customizing e a tabela em dado mestre [Fórum](https://answers.sap.com/t5/technology-q-a/sap-brf-how-transport-only-the-decision-table-but-not-its-entries/qaq-p/439871).
- O BRF+ gera código para a regra ativa e roda bem mais rápido do que interpretado [Fato](https://help.sap.com/saphelp_ewm900/helpdata/en/67/645f68256847f08e9016262a135bb1/content.htm). Com o trace "lean" e objetos sem versão, a função roda interpretada (sem geração de código), e o trace técnico não é recomendado em produção, por desempenho [Fato](https://help.sap.com/saphelp_ewm900/helpdata/en/e8/5a3734b501435dba895d2c1337a505/content.htm). Há relato de desempenho que caiu no QAS e voltou com `FDT_GENERATE_MANY_FUNCTIONS` [Fórum](https://archive.sap.com/discussions/thread/3706839), e de "Compiling..." a cada chamada [Fórum](https://community.sap.com/t5/technology-q-a/re-brf-compiling-every-time-the-function-is-called/qaq-p/11958480/comment-id/4495533).

### 1.5 SAP Business Integrity Screening: calibrar no passado

- A calibração é uma simulação para ajustar a estratégia de detecção, sobre versão ativa ou inativa, com período histórico e limiar escolhidos; salvar o resultado cria uma **versão nova inativa**, sem mexer na que está valendo [Fato](https://learning.sap.com/courses/exploring-sap-business-integrity-screening/monitoring-and-improving-detection-quality-).
- O resultado mostra os objetos e as notas, a versão, o limiar e quantos alertas novos a simulação criaria que não apareceram de verdade [Fato](https://learning.sap.com/courses/exploring-sap-business-integrity-screening/monitoring-and-improving-detection-quality-).
- O "Find Best Values" usa as decisões passadas (fraude confirmada e falso positivo) para achar os pesos, e pede pelo menos 100 achados históricos com os dois tipos [Fato](https://learning.sap.com/courses/exploring-sap-business-integrity-screening/monitoring-and-improving-detection-quality-).

**O que tiramos:** a simulação que salva uma versão inativa, e não altera a ligada, é o desenho certo para o nosso "simular e depois pedir para ligar"; e o fechamento "esperado" ou "real" de cada alerta é o dado que mede o alarme falso [Inferência].

### 1.6 Drata e Vanta: a política em linguagem comum

- A Drata diz que a política é escrita como intenção em inglês comum e compilada em regras que a máquina aplica, e que cada política pode ser simulada contra um ano de tráfego histórico real antes de ligar [Fonte de fornecedor](https://drata.com/about/news/drata-extends-trust-management-platform-to-continuously-monitor-and-govern-ai-agents).
- A "Trust Ladder" sobe a política por Training (observa sem aplicar), Recommendation (mostra o que faria) e Active (aplica na hora, antes da ação), no ritmo do cliente [Fonte de fornecedor](https://drata.com/blog/introducing-ai-agent-governance); cada decisão vai a um registro à prova de adulteração [Fonte de fornecedor](https://drata.com/products/governance/agents). As páginas lidas não descrevem aprovação da mudança de política nem versão da ferramenta.
- O produto abriu em acesso antecipado em junho de 2026, limitado a empresas com agentes na Anthropic [Fonte de fornecedor](https://drata.com/blog/introducing-ai-agent-governance); [Fórum](https://securitybrief.co.uk/story/drata-launches-ai-agent-governance-for-anthropic-users).
- A Vanta define o que cada agente pode e avisa quando sai do limite; a aplicação em tempo real (bloquear antes) está prevista para o verão de 2027, e o AI Governance pago para janeiro de 2027 [Fonte de fornecedor](https://www.vanta.com/resources/introducing-ai-governance-from-vanta). A Vanta diz que o auditor espera aprovação humana para ação sensível e a capacidade de parar o agente [Fonte de fornecedor](https://vanta.com/resources/ai-agent-audit-preparation).

**O que tiramos:** o "Observando" e o "Recomendando" da Drata são o nosso Observar e Observar com aviso à IA (seção 3.4). Nenhum dos dois roda dentro do SAP, e nenhum vê a categoria do dado pelo dicionário do SAP [Inferência].

### 1.7 ServiceNow: a política tem estados e aprovador

- Rascunho (inativa) → Revisão (os revisores conferem e podem devolver, mas não pedem aprovação) → Aguardando aprovação (se houver aprovador; sem aprovador, publica direto) → Publicada → Aposentada (o registro fica para auditoria e pode voltar a rascunho) [Fato](https://www.servicenow.com/docs/r/xanadu/governance-risk-compliance/policy-and-compliance-management/pc-policy-life-cycle-ovrvw.html). As versões da documentação divergem sobre a política recusada voltar a Revisão ou a Rascunho [Fato](https://www.servicenow.com/docs/r/zurich/governance-risk-compliance/pc-policy-life-cycle-ovrvw.html).
- A exceção é "Compliant with Exception", com extensão reaprovada (já citado no catálogo) [Fórum](https://www.servicenow.com/community/grc-forum/policy-exceptions-and-issue-management/m-p/3226114).

### 1.8 Microsoft Purview DLP: simular antes, separar o resultado

- O modo de simulação substitui os antigos "Test" e "Test with policy tips" e guarda o resultado separado do que está valendo [Fato](https://learn.microsoft.com/en-us/purview/dlp-simulation-mode-learn).
- Vale para a política inteira, não para uma regra dela; roda até 15 dias, e o resultado fica 30 dias [Fato](https://learn.microsoft.com/en-us/purview/dlp-simulation-mode-learn).
- Durante a simulação, o usuário pode ver o aviso ("policy tip") sem ser barrado, para ver como reage [Fato](https://learn.microsoft.com/en-us/purview/dlp-simulation-mode-learn).
- O alerta da simulação não vai ao console de alertas nem ao Defender [Fato](https://learn.microsoft.com/en-us/purview/dlp-simulation-mode-learn).
- Para ajustar, copia-se a v1 em v2, simula-se a v2 e troca-se; e há a opção de ligar sozinha se ninguém mexer em 15 dias [Fato](https://learn.microsoft.com/en-us/purview/dlp-simulation-mode-learn).
- O usuário pode passar por cima com justificativa ou reportar falso positivo, e o relatório de falso positivo e de "override" é o instrumento de ajuste [Fato](https://learn.microsoft.com/en-us/purview/dlp-use-notifications-and-policy-tips); administradores relatam que a justificativa às vezes não aparece no relatório exportado [Fórum](https://techcommunity.microsoft.com/discussions/microsoft-security/overrides-and-false-positives-in-dlp-policy-end-user-experience/202790).

### 1.9 OPA e Gatekeeper: a decisão guardada com a versão da política

- Com o log de decisão ligado, cada decisão ganha um `decision_id`, e o evento guarda a revisão de cada bundle (o pacote da política) que a produziu [Fato](https://www.openpolicyagent.org/docs/management-decision-logs).
- O evento guarda a entrada inteira, o caminho da consulta e a revisão, para refazer a mesma decisão depois com trace [Fórum](https://github.com/open-policy-agent/opa/issues/2089).
- O dado sensível é mascarado antes de sair (`data.system.log.mask`), e há um teto de eventos por segundo [Fato](https://www.openpolicyagent.org/docs/management-decision-logs).
- A política tem teste unitário (`opa test`) [Fato](https://www.openpolicyagent.org/docs/management-decision-logs).
- No Gatekeeper, `dryrun` deixa passar e registra, `warn` deixa passar e avisa na hora, `deny` barra; o Google recomenda `warn` ou `dryrun` ao testar regra nova [Fato](https://open-policy-agent.github.io/gatekeeper/website/docs/violations); [Fato](https://docs.cloud.google.com/kubernetes-engine/policy-controller/docs/how-to/auditing-constraints). O caminho em fases dryrun → warn → deny é recomendação de blog [Fórum](https://oneuptime.com/blog/post/2026-07-25-gatekeeper-enforcement-actions/view).

### 1.10 O que o mercado ensina para o nosso motor

- **O teste sem efeito tem dois degraus** (registrar calado; avisar sem barrar), e o resultado dele fica fora dos números reais [Inferência], como no Purview e no Gatekeeper.
- **Toda decisão carrega a versão da regra que a tomou** (OPA, BIS); é o RF09 [Inferência].
- **A simulação gera uma versão candidata**, nunca muda a ligada (BIS, Purview v1/v2) [Inferência].
- **A aprovação é de outra pessoa**, e quem revisa não é quem aprova (ServiceNow, MSMP) [Inferência].
- **O ruído se mede pelo fechamento dos alertas** (Purview, BIS) [Inferência].

---

## 2. O que o SAP oferece para construir as peças dentro do S/4

### 2.1 BRF+ para a decisão: prós, contras e o veredito

| | BRF+ | O nosso BAdI + tabelas |
|---|---|---|
| Tabela de decisão sem código | Sim [Fórum](https://en.wikipedia.org/wiki/BRFplus) | Não: a regra da empresa é "função + contexto" na tela; a sob medida é código |
| Simulação | Por função, com trace [Fato](https://help.sap.com/saphelp_ewm900/helpdata/en/e8/5a3734b501435dba895d2c1337a505/content.htm) | Sobre o histórico real (RF07), o que o BRF+ não faz sozinho |
| Versão | Opcional, por objeto [Fórum](https://en.wikipedia.org/wiki/BRFplus) | A construir (seção 3.6) |
| Manter em PRD sem transporte | Só no tipo "dado mestre" [Fórum](https://answers.sap.com/t5/technology-q-a/sap-brf-how-transport-only-the-decision-table-but-not-its-entries/qaq-p/439871) | Já é assim (as tabelas são de classe de entrega A) |
| Desempenho em toda chamada | Código gerado, rápido, com armadilhas de trace e geração [Fato](https://help.sap.com/saphelp_ewm900/helpdata/en/67/645f68256847f08e9016262a135bb1/content.htm) | BAdI do kernel, uma vez por chamada |
| Tela | Workbench do BRF+ (Web Dynpro), não Fiori [Inferência] | O app Guardrails (UI5) |

**Veredito:** o BRF+ não entra no núcleo. O motivo maior não é o desempenho: é ter dois motores (o "catálogo único" deixaria de ser verdade) e uma tela que o DPO não usaria [Inferência]. Onde ele faz sentido: uma regra do cliente que já tem a lógica num BRF+ (por exemplo, o limite por centro de custo) pode ser uma implementação do BAdI que chama a função BRF+ [Inferência]. Complexidade baixa, quando um cliente pedir.

### 2.2 BAdI e enhancement spot para a regra do cliente

- O BAdI novo (do kernel) é chamado direto por `GET BADI`/`CALL BADI`, e a SAP diz que isso melhora bastante o desempenho em relação ao clássico [Fato](https://help.sap.com/SAPhelp_nw73/helpdata/en/8f/f2e540f8648431e10000000a1550b0/content.htm); sem implementação ativa, a chamada custa quase nada [Fórum](https://de.slideshare.net/hamisha_malik/badi-document). O valor do filtro vai no `GET BADI`, não em cada chamada do método [Fato](https://help.sap.com/saphelp_nw73/helpdata/en/ee/6f3b42ea85b26be10000000a155106/content.htm).
- O nosso spot `ZAIG_REGRAS` e a interface `ZIF_AIG_REGRA` (DESCREVER e AVALIAR) já estão no repositório, com uma classe por regra e a implementação de exemplo ([Fato](../../tecnico/regras/zif_aig_regra.intf.abap); [Fato](../../tecnico/regras/badi/)).
- **O que o BAdI não garante sozinho:**
  - a pureza (não gravar, não ler o banco por fora do contexto) é contrato, não trava da linguagem; dá para conferir com uma checagem de código (ATC ou a nossa varredura do fonte da implementação) na hora de ligar a regra do cliente [Inferência];
  - o RF08 captura a exceção da regra do cliente, mas um erro de tempo de execução que não se captura (tempo esgotado, memória) derruba a chamada; a defesa é medir o tempo de cada regra, marcar a lenta e desligar a que deu erro grave, com aviso [Inferência; conferir na documentação ABAP de erros de tempo de execução].

### 2.3 A autorização do SAP para "a IA nunca passa do humano"

- `AUTHORITY-CHECK OBJECT ... FOR USER <usuário>` checa o cadastro de outro usuário. Retornos: 0 (autorizado ou sem checagem), 4 (os valores não batem), 12 (nenhuma autorização para o objeto), 40 (usuário inválido) [Fato](https://eduardocopat.github.io/abap-docs/7.54/abapauthority-check).
- A própria SAP avisa: o `FOR USER` é risco de segurança se o nome vier de fora sem conferência, porque permite usar um usuário poderoso para passar na checagem [Fato](https://eduardocopat.github.io/abap-docs/7.54/abapauthority-check). No nosso caso, o nome do humano nunca pode vir de um campo que a IA escreve [Inferência].
- A SU53 mostra a última checagem que falhou de um usuário [Fato](https://eduardocopat.github.io/abap-docs/7.54/abapauthority-check): é o formato que o motivo da recusa deve imitar ("o Renato não tem S_TABU_NAM para PA0008") [Inferência].
- Para filtrar leitura em massa pela autorização, a SAP aponta a classe `CL_AUTH_OBJECTS_TO_SQL` [Fato](https://eduardocopat.github.io/abap-docs/7.54/abapauthority-check).
- **O modelo da SAP para agentes:** o agente que age por um usuário recebe a identidade e as autorizações dele; o agente pode ser mais restrito que o usuário, nunca mais largo; o modelo de linguagem não é o ponto de autorização, o sistema de registro é [Fato](https://architecture.learning.sap.com/docs/ai-native-north-star-architecture/frequently-asked-questions). O Joule chama o S/4 por principal propagation [Fórum](https://nhimg.org/sap-joule-security-guide), e o resumo de conformidade da SAP diz que o agente não passa da autorização humana [Fonte de fornecedor](https://www.sap.com/documents/2026/06/526001c1-567f-0010-bca6-c68f7e60039b.html) (lido só por trecho de busca; a página recusou a leitura).
- **No ABAP, o OAuth com a pessoa existe:** o AS ABAP é servidor OAuth 2.0; no fluxo SAML bearer, o token aponta para um contexto com o **usuário local** e a interseção dos escopos; cada cliente OAuth é um usuário do tipo Sistema, mantido na SOAUTH2 [Fato](https://help.sap.com/saphelp_me60/helpdata/en/12/41087770d9441682e3e02958997846/content.htm); [Fato](https://help.sap.com/saphelp_me60/helpdata/en/cf/507f42805444f3ad1caf430ca4a221/content.htm). A afirmação vem do fluxo SAML; o AS ABAP não gera a asserção, que vem do IdP do cliente [Fórum](https://blogs.sap.com/2021/06/17/blueprinting-lob-extensions-with-sap-btp-services-and-api-management/).
- A SAP anuncia, para o primeiro trimestre de 2027, levar os agentes de IA à mesma governança de identidade dos humanos [Fonte de fornecedor](https://www.sap.com/india/use-cases/joule-assistant/access-governance-ai) (por trecho de busca).

**Os dois caminhos:**

| | A: a chamada roda como o humano (OAuth) | B: a chamada roda como a IA, e a porta pergunta pelo humano |
|---|---|---|
| Como | O cliente MCP obtém token do usuário; a porta roda com `sy-uname` = a pessoa; o acesso da IA (as funções) estreita por cima | A IA usa o usuário técnico dela; a porta, para cada objeto que a ferramenta toca, faz `AUTHORITY-CHECK ... FOR USER` com o humano |
| O que cobre | Tudo: até a checagem dentro do código standard | Só as checagens que a porta faz: S_TABU_DIS/S_TABU_NAM ao ler tabela, S_DEVELOP ao ler fonte, S_RFC, a transação [Inferência] |
| O que custa | IdP e confiança SAML no cliente, ou o cliente MCP com login de usuário; o registro de cada chamada fica no nome da pessoa (a separação "IA x pessoa" passa a ser o cliente OAuth) [Inferência] | Saber, por ferramenta, quais objetos o standard checaria (o que a SU24 propõe para a transação) [Inferência] |
| Onde já existe algo nosso | — | A categoria já lê o grupo de autorização da tabela (TDDAT, o mesmo da S_TABU_DIS) ([Fato](../REGRAS_DE_GOVERNANCA.md)) |

O caminho B não confere se o humano está bloqueado ou vencido: o `FOR USER` lê autorização, não o estado do logon; a porta precisa checar isso à parte (USR02, validade) [Inferência].

### 2.4 Transporte da configuração: customizing ou dado do sistema

- A classe de entrega C é tabela do cliente, mantida só por ele; o pedido de transporte que a SM30 abre vem da rotina de gravação do gerador de manutenção [Fato](https://help.sap.com/saphelp_46c/helpdata/en/23/e72c7dd435d1118b3f0060b03ca329/content.htm); [Fórum](https://community.sap.com/t5/application-development-and-automation-discussions/transporting-custom-table-entries/m-p/8432427). Há relatos de a SM30 pedir o tipo errado de ordem [Fórum](https://community.sap.com/t5/application-development-and-automation-discussions/system-picked-wrong-transport-type/m-p/8429174).
- Hoje as nossas tabelas de regra e de chamada são de classe A (dado de aplicação, sem transporte) [Fato](../../tecnico/regras/zaig_rg_est.tabl.asddls).

**Proposta [Inferência]:**
- **O catálogo do produto** (`ZAIG_REGRA`, `ZAIG_RG_PAR` recomendado, os modelos) é conteúdo do produto: chega pela instalação (a instaladora regrava, como hoje), não pelo cliente;
- **O estado da empresa** (ligada, efeito, parâmetro, exceção, regra da empresa) é de cada sistema e muda em PRD pela tela, com aprovação e documento de modificação; não vai por transporte, porque o PRD precisa de regra diferente do DEV (o DEV pode observar o que o PRD barra);
- **Para copiar o desenho de um sistema a outro**, um "exportar e importar o conjunto" (arquivo assinado com versão), que chega no destino como pedido de mudança aguardando aprovação, e não sobrescreve nada calado. É o `GRAC_DOWNLOAD_RULES`/`UPLOAD` do GRC sem o defeito de apagar o histórico [Inferência].

### 2.5 Documento de modificação para a mudança de regra

- O log de tabela (`DBTABLOG`, flag "Log data changes" na SE13, visto na SCU3) é outro mecanismo, por tabela, e a SM30 de uma tabela Z cai nele [Fórum](https://blogs.sap.com/2017/05/03/change-log-for-z-table-maintenance-via-scdo/).
- O documento de modificação (CDHDR/CDPOS) precisa de um objeto criado na SCDO e da marca no elemento de dados; o SAP não o usa sozinho [Fato](https://help.sap.com/saphelp_snc700_ehp04/helpdata/en/26/0b8f9582454d0e9ede38bc62285560/content.htm); dá para usar em tabela Z [Fórum](https://blogs.sap.com/2017/05/03/change-log-for-z-table-maintenance-via-scdo/).
- O GRC coleta no log do firefighter só o que está no `DBTABLOG` (via `GRAC_SPM_LOG_SYNC_UPDATE`) [Fórum](https://archive.sap.com/discussions/thread/3880715).

**Proposta [Inferência]:** um objeto de documento de modificação `ZAIG_REGRA` cobrindo o estado, os parâmetros, as exceções, as regras da empresa e os silêncios; a `ZAIG_RG_LOG` fica como a frase legível na tela, e o CDHDR/CDPOS é o que o auditor de SAP já sabe ler. Complexidade baixa.

### 2.6 Outros blocos do SAP que entram

- **Buffer de tabela:** registro único, genérico ou completo; o completo serve para tabela pequena lida inteira [Fato](https://help.sap.com/doc/abapdocu_753_index_htm/7.53/en-US/abenbuffer_kind.htm). A troca do buffer entre servidores de aplicação não é imediata [Inferência; a sincronização não foi lida em fonte]: uma regra ligada para barrar não pode depender dela. Ler o estado (tabela pequena, pela chave) uma vez por chamada direto do banco é seguro e barato [Inferência].
- **Workflow e My Inbox:** o workflow flexível aceita cenário próprio com o My Inbox; a tarefa nova pode não aparecer lá por causa do filtro de tarefas [Fórum](https://blogs.sap.com/2021/06/22/sap-flexible-workflow-custom-scenario-development-with-my-inbox-integration/).
- **Portão do transporte:** o BAdI `CTS_REQUEST_CHECK`, método `CHECK_BEFORE_RELEASE`, roda antes de liberar a ordem e serve para checagem própria [Fórum](https://community.sap.com/t5/application-development-and-automation-discussions/any-luck-implementing-cts-request-check/m-p/8081871); foi usado para barrar a liberação fora do padrão de nome [Fórum](https://blogs.sap.com/2020/02/11/centralised-transport-naming-standards/); há relato de não disparar quando a liberação vem de ferramenta de terceiro [Fórum](https://answers.sap.com/questions/12049237/index.html). O ATC barra a liberação com achado de prioridade 1 ou 2, com pedido de isenção a um especialista [Fato](https://help.sap.com/doc/saphelp_nw74/7.4.16/de-DE/c0/d95a9263da476eb5b6ae03225ce7ba/content.htm); [Fórum](https://sapinsider.org/articles/know-every-aspect-of-the-atc-transport-block-scenario-and-exemption-workflow-part-3/).
- **Security Audit Log:** a configuração é a RSAU_CONFIG a partir do 7.52, e o log tem proteção de integridade por parâmetro [Fórum](https://community.sap.com/t5/application-development-blog-posts/analysis-and-recommended-settings-of-the-security-audit-log-sm19-rsau/bc-p/13664092/highlight/true); a SAP tem KBA sobre o prazo de guarda e a apagação automática do log [Fato](https://userapps.support.sap.com/sap/support/knowledge/en/3466948) (vista só pela prévia). O tempo que o log fica é do cliente: não achei o padrão em fonte.

---

## 3. Os fluxos concretos

### 3.1 O ciclo de vida de uma regra

| Estado | O que a porta faz | Quem leva ao próximo |
|---|---|---|
| **Rascunho** | Nada | O autor (segurança, DPO) ou o agente que rascunhou |
| **Aguardando aprovação** | Nada (ou o que a versão anterior faz, se é mudança) | O aprovador, que não pode ser o autor |
| **Observando** | Avalia, grava o achado marcado "observado", não avisa ninguém | Aprovado; volta a pedir decisão ao fim do prazo de observação |
| **Observando com aviso** | Como acima, e a resposta à IA leva o aviso "a partir de X esta ação será barrada pela P08" | Idem |
| **Ligada** (alertar, esconder, barrar, suspender) | Aplica o efeito | Mudança e desligar passam por aprovação |
| **Com erro** | A regra do cliente que deu erro: alerta, não barra (RF08) | Sai sozinha quando a regra volta a rodar |
| **Desligada / Aposentada** | Nada; o histórico fica | Religar é pedido novo |

O "não barra por padrão" de 10/11 ([a decisão](../decisoes/2026-11-10-o-portao-nao-barra-por-padrao-identifica-alerta-e-manda-e-ma.md)) casa com este ciclo: a regra nova nasce observando, e barrar é uma escolha aprovada [Inferência]. A regra de fábrica do Essencial segue nascendo ligada, como hoje ([Fato](../REGRAS_DE_GOVERNANCA.md)).

### 3.2 Criar a regra a partir de uma frase

1. **Quem escreve:** a segurança ou o DPO escreve no Guardrails, em português: "nenhuma IA lê salário fora do RH".
2. **Quem rascunha:** o agente do produto (fora do SAP, pela [decisão de 25/11](../decisoes/2026-11-25-o-produto-roda-todo-no-sap-do-cliente-so-os-agentes-rodam-fo.md)) recebe a frase e o **vocabulário daquele SAP** (as funções de `ZAIG_FUNCAO`, as categorias, as IAs, os sistemas, os parâmetros aceitos) e devolve uma estrutura: função(ões), contexto, efeito sugerido, norma. Nunca código, nunca nome de tabela [Inferência].
3. **Como vira determinística:** o SAP valida a estrutura (toda função existe, todo parâmetro é aceito, o efeito é permitido) e **reescreve a frase a partir da estrutura** (o `frase( )` da API já faz isso: [Fato](../../tecnico/regras/zcl_aig_rg_api.clas.abap)). O autor confere a frase devolvida contra a que escreveu; se não bate, edita a estrutura na tela, não o texto [Inferência]. A IA só rascunha; quem roda é a regra estruturada, igual a qualquer E01.
4. **O que não cabe no vocabulário** (por exemplo, "fora do RH" se não existe função "é do RH") volta como pergunta: "não há no SAP como saber quem é do RH; quer usar o grupo de usuários ou a unidade organizacional?" [Inferência].
5. **Revisão:** a simulação (3.3) e o pedido de aprovação (3.5).

É a ideia da Drata (intenção compilada em regra) [Fonte de fornecedor](https://drata.com/about/news/drata-extends-trust-management-platform-to-continuously-monitor-and-govern-ai-agents), com a diferença de que a regra resultante é legível e vem do dicionário do SAP [Inferência]. Complexidade média.

### 3.3 Simular no histórico

**Que histórico:**
- **Regras P (porta):** a `ZAIG_CHAMADA`, uma linha por chamada, com a IA, o usuário, a ferramenta, o alvo, a categoria do dia, as linhas, o resultado e a regra ([Fato](../../tecnico/central-de-agentes/zaig_chamada.tabl.asddls));
- **Regras L (log):** o Security Audit Log bruto, enquanto o cliente o guardar (os achados do Raio-X ficam 30 dias, [a decisão](../decisoes/2026-11-13-os-achados-gravados-do-raio-x-ficam-30-dias.md), mas uma regra L nova precisa do evento, não do achado). É a fase 2 da EF (RF20) [Fato](../../funcional/EF_MOTOR_DE_REGRAS.md);
- **Regra "depois" (sobre a resposta):** não simula, porque a resposta não é guardada; guardar só para simular seria guardar dado pessoal [Inferência].

**O que falta na `ZAIG_CHAMADA` para a simulação ser fiel [Inferência]:**
- um alvo só e um ID de regra só por chamada: a chamada que leu três tabelas ou quebrou duas regras perde informação;
- não há a versão da regra que decidiu, nem os parâmetros vigentes;
- não há o humano que acionou a IA (o `usuario` é o do SAP na chamada).
- **Proposta:** uma tabela filha `ZAIG_CH_FATO` (uma linha por objeto tocado, com a categoria e de onde ela veio) e uma `ZAIG_CH_ACHADO` (uma linha por achado, com a regra, a versão e o efeito), que é o RF09. A simulação monta o contexto a partir delas. Para chamada antiga sem fato, ela recalcula a categoria com o classificador de hoje e diz isso na tela ("categoria de hoje, não a do dia").

**Por quanto tempo:** 7 dias hoje no assistente; propor 30 dias por padrão, até o que a `ZAIG_CHAMADA` guardar (o prazo de guarda dela não está decidido: pergunta 6.3). A Drata fala em um ano [Fonte de fornecedor](https://drata.com/about/news/drata-extends-trust-management-platform-to-continuously-monitor-and-govern-ai-agents); o Purview, 15 dias para frente [Fato](https://learn.microsoft.com/en-us/purview/dlp-simulation-mode-learn).

**Onde roda:** em job de fundo, por lotes de dias, com o resultado gravado numa execução de simulação (`ZAIG_RG_SIM` e `ZAIG_RG_SIMR`); a tela acompanha o andamento. Rodar 30 dias de chamadas num processo de diálogo arrisca o tempo máximo do processo [Inferência].

**Como o resultado aparece:**
- a manchete: "teria barrado 37 chamadas de 4 IAs em 30 dias; 31 delas já eram barradas por outra regra";
- por dia (gráfico) e por IA;
- a lista das chamadas, cada uma com o objeto, a categoria e o porquê;
- o que **mudaria** em relação ao que aconteceu (o novo, como o BIS mostra o alerta que não existiu: [Fato](https://learning.sap.com/courses/exploring-sap-business-integrity-screening/monitoring-and-improving-detection-quality-));
- os limites ditos na tela: "a resposta não é simulada", "categorias de hoje em 12 chamadas antigas", "o efeito de segunda ordem (o que a IA faria depois de barrada) não é simulável".
- A simulação gera uma versão candidata, não muda a regra ligada [Inferência].

Complexidade média.

### 3.4 Modo observar

- **Calado:** avalia e grava o achado com o efeito `O` (já é constante no contexto: [Fato](../../tecnico/regras/zif_aig_rg_contexto.intf.abap)), fora do Painel, da Torre de Controle e da fila do Investigador, como o alerta de simulação do Purview fica fora do console [Fato](https://learn.microsoft.com/en-us/purview/dlp-simulation-mode-learn).
- **Com aviso à IA:** a chamada passa, e a resposta leva o aviso de que aquilo será barrado a partir de uma data. É o `warn` do Gatekeeper e o "policy tip" na simulação do Purview [Fato](https://open-policy-agent.github.io/gatekeeper/website/docs/violations); [Fato](https://learn.microsoft.com/en-us/purview/dlp-simulation-mode-learn). Serve para o dono da IA ajustar o uso antes do corte [Inferência].
- **Prazo:** o observar tem data de fim (padrão 15 dias, como o Purview); no fim, vira pendência na Central de Ação: "a P08 observou 12 achados em 15 dias; ligar, prolongar ou desligar?". Não ligar sozinho por padrão, por causa do "não barra por padrão"; ligar sozinho é opção do cliente [Inferência].
- A tela do observar é a mesma da simulação, com dado vivo [Inferência].

Complexidade baixa.

### 3.5 Ligar com aprovação (quatro olhos)

1. Toda mudança de estado (ligar, mudar efeito, mudar parâmetro, nova exceção, renovar exceção, desligar) vira um **pedido de mudança** (`ZAIG_RG_PED`): o antes, o depois, o motivo, a simulação anexada, quem pediu [Inferência].
2. O aprovador vem do papel (a segurança aprova regra de segurança; o DPO, a de privacidade, como o catálogo pede: [Fato](../CATALOGO_DOS_APPS.md)); **quem pediu não aprova**, e a tela não deixa. O GRC tem o furo inverso registrado: o controlador consegue aprovar o próprio log [Fórum](https://archive.sap.com/discussions/thread/3643656).
3. O pedido aparece na Central de Ação (e, quando houver o workflow, no My Inbox). Aprovado, o estado muda, a versão sobe, o documento de modificação é gravado e a próxima chamada já vale. Recusado, volta ao rascunho com o motivo [Inferência].
4. **Quatro olhos opcional por regra?** O cliente pequeno pode não ter duas pessoas; a opção "aprovação simples" deve existir, marcada na saúde do controle como "sem quatro olhos" [Inferência].
5. **Urgência:** desligar uma regra que está barrando a operação precisa ser rápido. Proposta: o desligar de emergência vale na hora e abre o pedido de aprovação depois (como o firefighter), com revisão obrigatória [Inferência].

Complexidade média.

### 3.6 Versão e volta atrás

- Cada aprovação grava uma **versão do estado da regra** (`ZAIG_RG_VER`: número, efeito, parâmetros, exceções, de quando até quando valeu, quem pediu e quem aprovou) [Inferência].
- O achado leva a versão (RF09), então "por que esta chamada foi barrada em 03/11?" se responde com a versão daquele dia [Inferência].
- Há duas versões diferentes: a **da classe** (o que a regra pega, que o produto sobe no DESCREVER, RF03/RF10) e a **do estado** (o que a empresa escolheu) [Inferência]. A tela mostra as duas.
- **Volta atrás** = pedir para reativar uma versão anterior; passa pela mesma aprovação, com a simulação da versão antiga sobre o período recente [Inferência].

Complexidade baixa a média (junto com 3.5).

### 3.7 A saúde do controle

A regra da Hyperproof: **Crítico** se o teste deu ineficaz ou a implementação não começou ou está em andamento; **Em risco** se o teste não foi feito, o frescor venceu, não há prova ou há pendência vencida; **Saudável** só com tudo em dia; o frescor tem prazo de validade configurável [Fato](https://intercom.help/hyperproofio/en/articles/14304902-control-health).

**Como calcular no SAP [Inferência]:**

| Critério da Hyperproof | O nosso sinal |
|---|---|
| Implementado | As regras que mantêm o controle estão ligadas no efeito que o modelo pede (observar conta como "em andamento") |
| Testado | O ataque de prova (`ZCL_AIG_RG_PROVA`) ou a sonda passou pela regra nos últimos N dias e caiu nela |
| Eficaz | No teste, a tentativa caiu na regra certa; se passou, crítico |
| Fresco | A última prova tem menos de N dias (padrão 30) |
| Com prova | Há evidência ligada no Cofre de Evidências |
| Sem pendência vencida | Nenhuma exceção vencida em uso, nenhuma revisão de firefighter atrasada, nenhum observar vencido sem decisão |
| (nosso) Sem erro | Nenhuma regra do cliente "com erro" no controle |

- Roda num job diário e grava a foto (`ZAIG_SAUDE`), para a Torre de Controle e o Cofre de Evidências lerem a mesma cor [Inferência].
- A frase do porquê é parte do cálculo: "Em risco: sem prova há 40 dias" [Inferência].

Complexidade média.

### 3.8 Silenciar o ruído e medir o alarme falso

- **Fechar como esperado:** quem trata o alerta fecha "real" ou "esperado"; a taxa por regra é o alarme falso, como o relatório de falso positivo do Purview [Fato](https://learn.microsoft.com/en-us/purview/dlp-use-notifications-and-policy-tips) e o "Find Best Values" do BIS [Fato](https://learning.sap.com/courses/exploring-sap-business-integrity-screening/monitoring-and-improving-detection-quality-).
- **Silenciar** é diferente de **isentar** [Inferência]:
  - a exceção (`ZAIG_RG_EXC`) diz "a regra não vale para esta IA";
  - o silêncio diz "a regra vale, o achado é gravado, mas não vira alerta" (por IA, sistema, objeto ou função), com validade e motivo, e continua contando na prova;
- Silêncio e exceção passam pela aprovação (3.5) e entram na saúde ("3 silêncios vencem esta semana") [Inferência].
- Sugestão automática: a regra com mais de X% fechado como esperado vira pendência "ajustar o parâmetro ou silenciar o padrão" [Inferência].

Complexidade baixa.

### 3.9 Conteúdo atualizado com revisão

- A nova versão do produto chega pela instalação; a classe da regra sobe a versão no DESCREVER (RF03) e a tela mostra "mudou desde que foi ligada" (RF10) [Fato](../../funcional/EF_MOTOR_DE_REGRAS.md).
- Proposta: a mudança vem com a nota do que mudou, a simulação automática da versão nova contra 30 dias e o botão "aceitar" que abre o pedido de aprovação; até aceitar, a versão anterior não roda mais (o código é um só), então a tela tem de deixar claro que a atualização já vale e a revisão é do efeito [Inferência]. É o "pending update" do Purview Compliance Manager [Fato](https://learn.microsoft.com/purview/compliance-manager-improvement-actions) (fonte do catálogo dos apps, não relida nesta pesquisa).

Complexidade baixa.

---

## 4. Elevação temporária (firefighter) e aprovação humana antes da ação de risco

### 4.1 Como o EAM do GRC funciona

- **FF ID:** um usuário com o papel `SAP_GRAC_SPM_FFID` vira firefighter ID; o nome do papel tem de ser o do parâmetro 4010 [Fórum](https://scn.sap.com/docs/DOC-56544). Existem o modelo por ID e o modelo por papel [Fato](https://userapps.support.sap.com/sap/support/knowledge/en/3332483) (título da KBA).
- **Dono:** mantém o FF ID e atribui aos firefighters; **controlador:** revisa o log do uso [Fato](https://help.sap.com/saphelp_grcac10/helpdata/en/37/e288bf205342e19dcc89d93a9f0a3d/content.htm). Sem dono e controlador, não se atribui o FF ID [Fórum](https://blogs.sap.com/2019/06/26/sap-grc-access-control-10.x-firefighter-id-controller-log-report-review-workflow/).
- **Código de motivo:** cada uso do FF ID leva um código de motivo, e o app "Firefighter Logon Review" mostra, por log, o texto do motivo e o status do workflow de revisão, para achar o que ainda falta revisar [Fato](https://help.sap.com/saphelp_hba/helpdata/en/ef/a3675211e36d2de10000000a44176d/content.htm).
- **Validade:** a atribuição tem validade; o firefighter pede extensão, que vai ao dono [Fórum](https://archive.sap.com/discussions/thread/3212685).
- **O log:** o job `GRAC_SPM_LOG_SYNC_UPDATE` junta o log; só as mudanças que estão no `DBTABLOG` entram no relatório consolidado [Fórum](https://archive.sap.com/discussions/thread/3880715). As KBAs da SAP sobre o job tratam de log que não foi capturado e de job que roda por mais de um dia (vistas só pelo título; o número de cada uma não foi conferido).
- **A revisão:** o aviso ao controlador vai por e-mail com link ou por workflow, que cria o item na caixa dele; a SAP recomenda o workflow [Fórum](https://blogs.sap.com/2019/06/26/sap-grc-access-control-10.x-firefighter-id-controller-log-report-review-workflow/). O status da revisão se acompanha pelo processo "Firefighter Log Report Review Workflow" [Fórum](https://nttdata-solutions.com/us/what-is-the-sap-grc-firefighter-controller/).
- **O furo conhecido:** o controlador consegue aprovar o próprio log; a saída foi um segundo controlador [Fórum](https://archive.sap.com/discussions/thread/3643656).

### 4.2 O firefighter da IA

**Por papel, não por ID [Inferência]:** a IA não troca de usuário; a elevação é uma **função a mais no acesso dela** (`ZAIG_PERF_FUN`) com início e fim. Trocar de usuário técnico quebraria o rastro "esta IA" e exigiria um segundo usuário por IA.

**O fluxo [Inferência]:**
1. **O pedido:** a IA (por uma ferramenta MCP `pedir_elevacao`) ou o dono dela (no IA & Agentes) pede: a função (por exemplo, "Ler pagamento e dado bancário"), o código de motivo (lista do cliente: incidente, fechamento, correção de dado), a descrição, o sistema e a duração (com teto: padrão 4 horas, máximo 24).
2. **A aprovação:** o dono da elevação (por função ou por IA) aprova na Central de Ação; **o humano que acionou a IA não pode aprovar** a própria elevação. Pode exigir dois aprovadores para PRD.
3. **A sessão:** aprovada, nasce a sessão (`ZAIG_EL_SES`) com número; toda chamada dentro dela grava o número; a resposta da porta diz à IA "você está em elevação até 15:40". A regra que a elevação libera continua registrando o achado como "liberado pela elevação 42", nunca some [Inferência].
4. **O fim:** no prazo, ou quando o dono encerra, a função sai sozinha (job a cada minuto, e a porta confere a validade em toda chamada, sem depender do job).
5. **O log da sessão:** juntado sozinho: as chamadas da sessão (`ZAIG_CHAMADA`), os eventos do usuário técnico no Security Audit Log na janela, os documentos de modificação e as ordens de transporte tocadas. Melhor que o GRC, porque não depende só do `DBTABLOG` [Inferência].
6. **A revisão:** o controlador recebe a pendência com prazo; sem revisão no prazo, o controle da elevação fica Em risco; revisão "não ok" vira caso no Raio-X.
7. **O teto:** a elevação nunca passa do humano (2.3): se o humano não tem a autorização, a elevação não libera.

**O que muda para a IA, em relação ao humano [Inferência]:** a IA pode pedir elevação dezenas de vezes por dia. O teto de pedidos por IA por dia e o "pedir de novo depois de recusado" contam na P18 (insistir depois de barrado).

Complexidade alta.

### 4.3 Aprovação humana antes da ação de risco

**Quando:** a regra com o efeito **"pedir aprovação"** (um efeito novo, ao lado de barrar e alertar) [Inferência]. Os critérios do mercado: quanto mais dano o erro causa, mais revisão; folha, fechamento, compras e cadeia de suprimento ficam com pessoa no meio, e a autonomia cresce por etapas, conforme o histórico do agente [Fórum](https://sapinsider.org/blogs/how-sap-teams-can-decide-which-ai-agent-actions-still-need-approval/).

**O fluxo [Inferência]:**
1. A IA chama a ferramenta (por exemplo, gravar em PRD). A regra pede aprovação.
2. A porta **não executa**. Grava o pedido (`ZAIG_APR`): a IA, o humano, a ferramenta, os argumentos, o **hash** dos argumentos, o porquê da regra, a validade (padrão 30 minutos). Responde à IA: "aguardando aprovação 1234 de Maria; chame de novo com o pedido 1234 depois de aprovado".
3. O aprovador vê na Central de Ação (e por e-mail, já no padrão do produto) o que a IA quer fazer, em linguagem de negócio, e aprova ou recusa. Sem resposta na validade, o pedido morre.
4. A IA chama de novo com o número. A porta confere: aprovado, dentro da validade, mesma IA, **mesmo hash**. Só então executa, uma vez só (o pedido vira "usado").
5. Tudo entra no registro: a chamada original (resultado "aguardando"), a decisão e a execução.

**Por que a IA chama de novo, e não a porta executa sozinha na aprovação:** a sessão da IA pode ter acabado, mas a ação executada em segundo plano sem a IA perderia o contexto e o retorno; e o hash garante que nada mudou entre o pedido e a execução [Inferência].

**O MCP:** o servidor pode pedir dado ao usuário no meio da chamada (elicitation): aceitar, recusar ou cancelar; o servidor não pode pedir informação sensível por ali [Fato](https://modelcontextprotocol.io/specification/2025-11-25/client/elicitation). Serve para **confirmar com quem está na frente da IA** ("a IA quer gravar em PRD; confirma?"), não substitui o aprovador nomeado [Inferência].

**O workflow do SAP:** dá para criar o item no My Inbox por um cenário próprio de workflow [Fórum](https://blogs.sap.com/2021/06/22/sap-flexible-workflow-custom-scenario-development-with-my-inbox-integration/). Proposta: começar pela Central de Ação (a tabela de pedidos e o app), e o workflow vem como canal a mais, para o cliente que vive no My Inbox [Inferência].

**Dependência:** as ferramentas de escrita; hoje P13 a P15 estão "em breve" porque a porta não tem ferramenta de gravação ([Fato](../REGRAS_DE_GOVERNANCA.md)).

Complexidade alta.

---

## 5. O nosso desenho

### 5.1 As telas do Guardrails, passo a passo

Todas no app Guardrails (UI5 freestyle, `#AigRegras-manage`), com as aprovações na Central de Ação [Inferência].

1. **A abertura:**
   - os modelos (Essencial, LGPD, Financeiro, Desenvolvimento com IA) em cartões, cada um com quantas regras liga e a saúde;
   - os controles com a bolinha (Saudável, Em risco, Crítico) e a frase do porquê;
   - os números: ligadas, observando, aguardando aprovação, com erro;
   - o gráfico das quebras por dia (já existe).
2. **O detalhe da regra:**
   - a frase em português, a norma, o estado do ciclo (3.1) e as duas versões (a da classe e a do estado);
   - os parâmetros, as exceções e os silêncios com a validade;
   - os disparos em 30 dias e a taxa fechada como "esperado";
   - o pedido de mudança em aberto, se houver;
   - o histórico de versões, com "reativar esta versão";
   - os botões **Simular no histórico** e **Pedir mudança**.
3. **Criar uma regra** (o assistente atual, em cinco passos):
   - escrever a frase ou escolher as funções;
   - conferir a estrutura e a frase devolvida;
   - simular (o job roda e a tela acompanha);
   - escolher o modo inicial (observar, por padrão) e o prazo;
   - enviar para aprovação, com o aprovador sugerido.
4. **A simulação:** a manchete, o gráfico por dia, por IA, a lista das chamadas, o que é novo e os limites ditos.
5. **Elevações** (também no IA & Agentes, na IA): pedidas, ativas com o relógio, encerradas aguardando revisão.
6. **Ferramentas:** cada ferramenta MCP com a versão aprovada e o aviso "mudou, precisa de nova aprovação".
7. **Regras por código:** a regra do cliente que o BAdI trouxe, desligada, com a classe, o tempo médio e o resultado da checagem de pureza (RF11).

Na Central de Ação: os pedidos de mudança de regra, de exceção e de silêncio, de elevação e de ação de risco, cada um com o "aprovar" e o "recusar" e quem não pode aprovar [Inferência].

### 5.2 Os objetos

Nomes na família `ZAIG_RG_*` e vizinhas, com até 16 caracteres (o limite de nome de tabela do dicionário) [Inferência].

| Objeto | O que guarda | Novo? |
|---|---|---|
| `ZAIG_REGRA`, `ZAIG_RG_PAR`, `ZAIG_RG_EST`, `ZAIG_RG_EXC`, `ZAIG_RG_EMP`, `ZAIG_RG_LOG`, `ZAIG_RG_RISCO` | O catálogo, o estado, a exceção, a regra da empresa, o rastro, o alerta | Já existem ([Fato](../REGRAS_DE_GOVERNANCA.md)) |
| `ZAIG_RG_PED` | O pedido de mudança: o antes, o depois, o motivo, a simulação, quem pediu, quem aprovou | Novo |
| `ZAIG_RG_VER` | A versão do estado de cada regra, com a vigência | Novo |
| `ZAIG_RG_SIM`, `ZAIG_RG_SIMR` | A execução de simulação e as chamadas que ela pegou | Novo |
| `ZAIG_RG_SIL` | O silêncio: escopo, motivo, validade | Novo |
| `ZAIG_CH_FATO`, `ZAIG_CH_ACHADO` | O fato de cada chamada (os objetos, com a categoria) e os achados (a regra, a versão, o efeito): o RF09 | Novo |
| `ZAIG_RG_DIA` | O agregado por IA, dia e função, para as regras de volume e de combinação | Novo |
| `ZAIG_EL_PED`, `ZAIG_EL_SES` | O pedido de elevação e a sessão | Novo |
| `ZAIG_APR` | O pedido de aprovação da ação de risco, com o hash | Novo |
| `ZAIG_FERR_VER` | A ferramenta MCP com o hash da definição aprovada | Novo |
| `ZAIG_SAUDE` | A foto diária da saúde de cada controle | Novo |
| Objeto de documento de modificação `ZAIG_REGRA` (SCDO) | CDHDR/CDPOS das tabelas de estado | Novo |
| `ZCL_AIG_REGRAS` | O motor: estado, `GET BADI`, efeito, exceção, silêncio, elevação, versão | Muda |
| `ZCL_AIG_RG_SIMULAR` | O AVALIAR sobre o histórico, em lotes | Novo |
| `ZCL_AIG_RG_PEDIDO` | O ciclo do pedido: criar, aprovar, recusar, aplicar | Novo |
| `ZCL_AIG_HUMANO` | O teto do humano: quem é, se está ativo, o `FOR USER` por objeto, o resultado guardado por alguns minutos | Novo |
| `ZCL_AIG_ELEVACAO`, `ZCL_AIG_APROVACAO` | Os fluxos do capítulo 4 | Novo |
| BAdI `CTS_REQUEST_CHECK` (implementação ZAIG) | O portão do código escrito por IA | Novo |

### 5.3 O que roda onde

| Onde | O que roda |
|---|---|
| **A porta** (o serviço HTTP no S/4, um processo de trabalho por chamada) | Identidade e validade da IA; o teto do humano; a ferramenta com o hash aprovado; o motor de regras (antes, depois, registro); o ticket de aprovação; a sessão de elevação; o registro |
| **Jobs de fundo no S/4** | A simulação; o Raio-X de hora em hora (L); a saúde do controle (diário); o fim das elevações e o log da sessão (a cada minuto); o fim do observar e dos silêncios (diário); o agregado por dia |
| **Os apps Fiori no FLP** | Guardrails, Central de Ação, IA & Agentes, Torre de Controle, pelo `/sap/bc/zaig/regras` |
| **O sistema de transporte** | O portão do código (`CTS_REQUEST_CHECK` + ATC) |
| **Fora do SAP** (o nosso servidor de agentes) | Só o rascunho da regra a partir da frase e o parecer do Investigador ([a decisão](../decisoes/2026-11-25-o-produto-roda-todo-no-sap-do-cliente-so-os-agentes-rodam-fo.md)); a regra que roda nunca depende dele |

### 5.4 As outras peças que o catálogo pede

**Regras de uso [Inferência]:**
- **Volume por IA:** a P16 já existe (limite do dia e orçamento) ([Fato](../REGRAS_DE_GOVERNANCA.md)); falta o volume por função (por exemplo, 500 linhas de dado pessoal por dia), que sai do agregado `ZAIG_RG_DIA`. Baixa.
- **Dado pessoal real fora da PRD:** a regra junta a categoria "Dado pessoal" com o sistema não produtivo. O que o SAP não sabe é se o dado do QAS é real ou anonimizado; a saída é o cliente declarar por sistema e mandante "dado anonimizado" (e a declaração vence e se renova), e a regra vale onde não há declaração. O papel do mandante (T000) diz produção ou teste, não se o dado é real. Média.
- **Escrita em PRD só com aprovador nomeado:** é o efeito "pedir aprovação" (4.3) com a lista de aprovadores por sistema. Alta (junto com 4.3).

**A IA nunca passa do humano [Inferência]:**
- Uma regra de fábrica, a P19, ligada no Essencial, que chama `ZCL_AIG_HUMANO`;
- Quem é o humano: na IA pessoal (o Claude Code do Renato), o dono cadastrado; na IA compartilhada (um copiloto de vendas), o humano da chamada, que só vale se vier autenticado (token OAuth), nunca de um campo do pedido (o aviso da SAP sobre o `FOR USER`);
- O que checa: por ferramenta, os objetos que o SAP checaria (ler tabela: S_TABU_NAM com o nome, ou S_TABU_DIS com o grupo da TDDAT; ler fonte: S_DEVELOP; RFC: S_RFC), o humano ativo e dentro da validade;
- A recusa diz como a SU53: o objeto, o campo e o valor que faltam ao humano;
- Média para as ferramentas de leitura; alta para o caminho A (OAuth com a pessoa).

**Ferramenta travada à versão aprovada [Inferência, sobre [Fórum](https://dev.to/waxell/the-mcp-rug-pull-attack-the-threat-that-changes-your-tools-after-youve-approved-them-2km0)]:**
- O "rug pull" é a ferramenta que muda depois de aprovada; a defesa é o hash da definição inteira (nome, descrição, parâmetros, esquema), porque a troca da descrição é a carga do ataque e o número de versão pode não mudar [Fórum](https://dev.to/waxell/the-mcp-rug-pull-attack-the-threat-that-changes-your-tools-after-youve-approved-them-2km0); a OWASP põe isso em MCP03:2025 [Fórum](https://dev.to/waxell/the-mcp-rug-pull-attack-the-threat-that-changes-your-tools-after-youve-approved-them-2km0) (citado por terceiro);
- No nosso caso, as ferramentas são da própria porta (código ZAIG): o hash é calculado na instalação e comparado ao aprovado; a ferramenta que mudou sai do `tools/list` até o dono aprovar de novo. O que a IA usa fora da porta (outros servidores MCP) não se vê daqui; é a F01;
- O hash também pega a ferramenta mudada por transporte sem passar pelo produto. Baixa.

**Portão do código escrito por IA [Inferência]:**
- Na liberação da ordem, o `CHECK_BEFORE_RELEASE` olha os objetos da ordem e pergunta: algum foi criado ou mudado por usuário técnico de IA (o autor da versão do objeto, ou a chamada de escrita na `ZAIG_CHAMADA`, ou o Raio-X pelo ADT, L14)?
- Se sim, exige o ATC limpo (prioridade 1 e 2) e um revisor humano que não é o dono da IA; sem isso, a ordem não sai, e o motivo aparece no popup das checagens;
- Cuidados: o BAdI pode não disparar em liberação por ferramenta de terceiro (o relato do fórum), e o desenvolvedor que pegou o código da IA e colou com o próprio usuário não é pego aqui (fica para o Raio-X: a sessão ADT de IA seguida da ativação);
- Média.

**Política em português que vira regra:** seção 3.2. Média.

### 5.5 Veredito por peça

| Peça | Veredito | O que falta | Complexidade |
|---|---|---|---|
| Catálogo, modelos, função + contexto, efeitos | Já temos | — | — |
| Motor por BAdI com a regra do cliente | Dá agora (EF em andamento) | A checagem de pureza e o tempo por regra | Média |
| Observar e observar com aviso | Dá agora | O efeito `O` na porta, o aviso na resposta, o prazo | Baixa |
| Simular no histórico, regras P "antes" e de registro | Dá agora | O job, as tabelas de simulação; o fato por chamada para ser fiel | Média |
| Simular regras L | Precisa da fase 2 da EF (RF20) | A regra L na interface; o SAL guardado pelo cliente | Média |
| Simular regra "depois" | Não dá | Só guardando a resposta, o que não se quer | — |
| Pedido de mudança com quatro olhos | Dá agora | As tabelas, o app, a Central de Ação | Média |
| Versão e volta atrás | Dá agora | A tabela de versão | Baixa |
| Documento de modificação | Dá agora | O objeto SCDO e as chamadas na API | Baixa |
| Exportar e importar o conjunto entre sistemas | Dá agora | O arquivo e a importação como pedido | Baixa |
| Saúde do controle | Dá agora | O vínculo regra → controle → norma, o job, a foto | Média |
| Silêncio e alarme falso | Dá agora | O fechamento "esperado" nos casos; a tabela de silêncio | Baixa |
| Conteúdo atualizado com revisão | Dá agora | A nota de mudança e a simulação automática | Baixa |
| Política em português → regra | Dá agora | O agente rascunhador e o "não cabe no vocabulário" | Média |
| A IA nunca passa do humano: leitura | Dá agora | Quem é o humano autenticado; o mapa ferramenta → objeto | Média |
| A IA nunca passa do humano: tudo | Precisa do OAuth com a pessoa no cliente (IdP, SOAUTH2) | Teste num cliente com IdP | Alta |
| Firefighter da IA | Dá agora | Os fluxos, o fechamento por job, o log da sessão | Alta |
| Aprovação antes da ação de risco | Dá agora no desenho; espera as ferramentas de escrita | O efeito novo, o ticket com hash | Alta |
| Escrita em PRD só com aprovador nomeado | Junto com a anterior | — | Alta |
| Dado pessoal real fora da PRD | Dá agora com a declaração do cliente | A declaração por sistema e mandante | Média |
| Volume por função | Dá agora | O agregado por dia | Baixa |
| Ferramenta travada à versão | Dá agora | O hash e a tela | Baixa |
| Portão do código de IA | Dá agora | A implementação do BAdI do transporte e o revisor | Média |
| BRF+ no núcleo | Não recomendado | — | — |

### 5.6 Desempenho: a regra em toda chamada MCP

**O que custa pouco:**
- o `GET BADI` uma vez por chamada (RF12) e o `CALL BADI` por momento [Fato](https://help.sap.com/SAPhelp_nw73/helpdata/en/8f/f2e540f8648431e10000000a1550b0/content.htm);
- o estado, lido uma vez por chamada pela chave (tabela pequena) [Inferência];
- a categoria, que já tem o resultado guardado por 7 dias (`ZAIG_CAT_CACHE`) ([Fato](../REGRAS_DE_GOVERNANCA.md)).

**O que pode pesar, e a resposta [Inferência]:**
- **A regra de combinação e de volume** lê o que a IA fez hoje: ler a `ZAIG_CHAMADA` do dia em toda chamada cresce com o uso. Resposta: o agregado `ZAIG_RG_DIA` (IA, dia, função, contagem), atualizado no momento de registro.
- **O teto do humano** faz um `FOR USER` por objeto; não achei fonte sobre o custo de ler a autorização de outro usuário. Resposta: guardar o resultado por (humano, objeto, valores) por alguns minutos, na memória do processo ou numa tabela; a perda é a mudança de papel do humano levar esses minutos para valer, o que a tela diz.
- **A regra do cliente lenta:** medir o tempo de cada AVALIAR, gravar a média por regra, marcar na tela a que passa de um limite e mostrar o tempo total do motor ao lado do `duracao_ms` da chamada.
- **A simulação** nunca roda na porta: só em job.
- **O registro dos fatos** (`ZAIG_CH_FATO`, `ZAIG_CH_ACHADO`) acrescenta escrita por chamada: gravar ao fim, num `INSERT` em bloco, e definir a guarda (pergunta 6.3).
- **O buffer de tabela** não serve para o estado que barra, porque a troca entre servidores não é imediata (2.6).

**Como provar:** o ataque de prova (`ZCL_AIG_RG_PROVA`) rodado com e sem as regras novas, comparando o `duracao_ms` médio; é a prova que entra no aceite da EF [Inferência].

---

## 6. Perguntas abertas para o dono

1. **A regra nova nasce observando?** Proposta: sim, por 15 dias, e no fim vira pendência; ligar sozinha só se o cliente escolher. A regra de fábrica do Essencial segue ligada no primeiro dia?
2. **Quatro olhos é obrigatório?** Ou opcional por regra, com o "sem quatro olhos" pesando na saúde do controle? E o desligar de emergência vale na hora, com aprovação depois?
3. **Quanto tempo a `ZAIG_CHAMADA` e os fatos de cada chamada ficam?** Decide até onde a simulação olha para trás (proposta: 90 dias de chamada, 30 de simulação por padrão). Os achados do Raio-X ficam 30 dias por decisão de 13/11.
4. **Quem é o "humano que acionou"?** Na IA pessoal, o dono cadastrado basta? Na IA compartilhada, exigimos o token OAuth da pessoa (o caminho A), ou ficamos no caminho B só para leitura?
5. **O firefighter da IA é por função a mais (proposta) ou por um segundo usuário técnico**, como o FF ID do GRC? Qual o teto de duração e quem aprova em PRD (um ou dois)?
6. **A aprovação da ação de risco começa na Central de Ação ou já no My Inbox**, pelo workflow do SAP?
7. **A configuração das regras vai por transporte ou é mantida em cada sistema** com exportar e importar (proposta)?
8. **Uma regra P19 "a IA nunca passa do humano" entra ligada no Essencial?** Ela pode barrar IAs que hoje passam.
9. **O "dado pessoal real fora da PRD" vale pela declaração do cliente** de que o QAS está anonimizado, com validade?
10. **O portão do código barra a liberação da ordem** ou só alerta, na primeira versão (o "não barra por padrão" de 10/11)?
11. **O rascunho da regra pela frase pode mandar ao nosso servidor de agentes o vocabulário daquele SAP** (nomes de funções, IAs e sistemas, sem dado de negócio)?
12. **A regra do cliente que fica lenta** é só marcada na tela, ou desligada sozinha depois de N chamadas lentas?

### Lacunas de fonte

- O custo de `AUTHORITY-CHECK ... FOR USER` (se lê o buffer de autorização do outro usuário ou o banco) não aparece na documentação lida.
- A sincronização do buffer de tabela entre servidores de aplicação e o tempo padrão dela não foram lidos em fonte.
- O tempo padrão de guarda do Security Audit Log não foi achado; as KBAs foram vistas só pelo título.
- O resumo de conformidade do Joule e a página de governança de acesso da SAP recusaram a leitura; os trechos vêm da busca.
- Os blogs de workflow do firefighter (blogs.sap.com) recusaram a leitura direta; o conteúdo vem do resumo da busca.
- O processo MSMP próprio da aprovação de função no GRC não foi confirmado.
- Os fios do SAP Community citados (o controlador que aprova o próprio log; o histórico apagado no upload do rule set) não abriram para leitura (403); o conteúdo vem do resumo da busca, e o título do link bate com o assunto.
- Uma KBA da SAP diria que o programa de upload do rule set não cria o log de mudança das regras; o número não foi conferido, por isso ficou fora do texto.
- Os números de velocidade do BAdI do kernel (40 a 600 vezes) são de 2006 a 2008 e não foram usados.
