# Central de Ação por dentro

Como o app "Central de Ação" (o antigo "Pendências", com a pergunta "O que falta fazer?") deve funcionar dentro do S/4HANA do cliente. A pesquisa cobre o que a SAP já tem para tarefa e aprovação, como as ferramentas de GRC fazem a remediação, como executar a correção com segurança, a ligação com o ITSM (a ferramenta de chamados da TI), o desenho dos avisos, as telas e os objetos, e o veredito de cada peça. Pesquisa de 25/11/2026, para o S/4HANA 2023 do ambiente de teste e para o S/4 do cliente, no pacote ZAIG.

**Como ler as marcas.** [Fato]: documentação oficial (SAP Help, SAP Learning, nota ou KBA da SAP, referência de API da ServiceNow ou da Atlassian). [Fonte de fornecedor]: o que o fornecedor diz do próprio produto (central de ajuda, página de produto, comunicado). [Fórum]: SAP Community, blogs, listas de discussão, consultorias. [Inferência]: nossa conclusão a partir das fontes. Quando só o título ou o resumo de uma KBA estava acessível, o texto diz "pelo título". Complexidade: baixa, média ou alta, sem estimativa de horas.

---

## Em uma página

**A pendência é um objeto nosso, e a caixa de entrada da SAP é uma das portas.** O dono da verdade é uma tabela ZAIG com um RAP BO (o objeto de negócio do modelo de programação RAP, que dá as ações, as validações e o serviço OData do app). O workflow da SAP entra só onde ele ganha alcance: a aprovação. A SAP não tem um objeto "pendência de compliance" pronto no S/4. Ela tem o motor de workflow, que serve a qualquer objeto ([Fato](https://pages.community.sap.com/topics/task-center/faq)). Copiar o Process Control inteiro para dentro do S/4 seria repetir a queixa da complexidade do GRC.

**O que reaproveitar do standard, em ordem de valor:**

1. **O SAP Fiori My Inbox (app F0862)** para as aprovações. Um modelo de workflow genérico, "Aprovar uma ação do AI Governance", com uma decisão Aprovar/Rejeitar, põe o item na caixa que o aprovador já usa. De graça, o mesmo item chega ao SAP Task Center e ao SAP Mobile Start quando o cliente tem BTP. O Task Center aceita as aprovações sob medida do S/4 on-premise, "genericamente", pelo motor de workflow ([Fato](https://pages.community.sap.com/topics/task-center/faq)). Complexidade média.
2. **As notificações do Fiori (o sino do launchpad)** por um provedor de notificação próprio (a classe que implementa `/IWNGW/IF_NOTIF_PROVIDER`) ([Fato](https://help.sap.com/doc/saphelp_nw75/7.5.5/en-US/80/331a1a19464223897f9bd60584461f/content.htm)). Complexidade baixa a média.
3. **O e-mail pelo SAPconnect**, num resumo diário montado por um job nosso. É o que evita o "um e-mail por item", a queixa documentada contra o Process Control ([Fórum](https://www.compact.nl/articles/a-practical-view-on-sap-process-control/)). Complexidade baixa.
4. **As BAPIs de usuário** para executar a correção depois da aprovação: ler (`BAPI_USER_GET_DETAIL`), trocar os papéis (`BAPI_USER_ACTGROUPS_ASSIGN`), bloquear (`BAPI_USER_LOCK`). Elas deixam o documento de modificação da própria SAP. Uma armadilha conhecida: a `ASSIGN` **substitui** todos os papéis do usuário, não acrescenta ([Fórum](https://answers.sap.com/questions/2094913/bapiuseractgroupsassign-does-not-work-as-advertise.html); [KBA 3335558, pelo título](https://userapps.support.sap.com/sap/support/knowledge/en/3335558)). Complexidade média.

**O que não usar agora:** o Situation Handling (alto custo de modelagem, e a própria SAP desaconselha usá-lo para aviso simples, [Fórum](https://www.sap.com/design-system/fiori-design-web/v1-139/discover/sap-products/sap-s4hana-only/situation-handling/situation-handling), por trecho de busca) e o SAP Build Process Automation (exige BTP e tira o processo de dentro do S/4, que é o nosso diferencial). O Flexible Workflow com cenário próprio é possível, mas vale como segunda versão do item 1, não como ponto de partida.

**Do GRC, copiar o ciclo, não o peso:**
- o dono do problema fecha, e quem corrige só entrega ([Fato](https://learning.sap.com/courses/discovering-the-key-functionalities-of-sap-process-control/exploring-the-concept-of-issue-and-remediation));
- na campanha de revisão, a remoção só roda depois que o revisor envia, e o "não é meu" volta ao coordenador ([Fato](https://learning.sap.com/courses/discovering-the-main-functionalities-of-sap-access-control/performing-user-access-review_f0a1d920-abe1-4637-9a1f-5dc9b84b37ad));
- a pendência vencida derruba a saúde do controle, como na Hyperproof ([Fonte de fornecedor](https://intercom.help/hyperproofio/en/articles/14303633-control-maintenance-past-due-issues)).

O Access Control não avisa sozinho o dono de um controle mitigador que vai vencer ([Fórum](https://community.sap.com/t5/financial-management-q-a/email-to-mitigation-owner-regarding-expiring-mitigation-controls-assigned/qaq-p/12021138)). Renovar a exceção com a prova de que o compensatório rodou é uma lacuna real do GRC, e nós a preenchemos.

**O veredito:** tudo o que o catálogo pede é possível dentro do S/4 2023, sem BTP. Duas peças pedem cuidado especial:
- a **execução da correção**, porque mexe no cadastro de usuário do cliente. Ela pede um usuário técnico executor com autorização estreita, a foto do antes para desfazer e a pergunta se o cliente provisiona por um IdM ou pelo GRC, que desfaria a nossa mudança;
- a **desativação de serviço ICF**, para a qual não achamos uma API liberada. No piloto, ela fica como "recomenda e guia", sem executar.

---

## 1. Como o SAP standard faz tarefa e aprovação, e o que reaproveitar

### 1.1 As peças da SAP, uma a uma

| Peça | O que é, numa frase | Onde roda | Serve para nós? |
|---|---|---|---|
| **SAP Business Workflow (clássico)** | O motor de workflow do ABAP: modelo (WS), tarefa (TS), determinação de agente, prazos, substituição; desenhado na SWDD | No S/4, todas as edições on-premise e private | Sim, é a base de tudo o que aparece no My Inbox |
| **Flexible Workflow** | Uma camada sobre o mesmo motor, em que o especialista do negócio monta os passos e as condições num app Fiori ("Manage Workflows") em vez do Workflow Builder | No S/4 on-premise, private e public | Sim, numa segunda versão, com um cenário próprio |
| **SAP Fiori My Inbox (F0862)** | O app Fiori que lista e decide os itens de trabalho (work items) do workflow | No launchpad do S/4 | Sim: é onde o aprovador já trabalha |
| **SAP Task Center** | A caixa única, na BTP, que junta tarefas de S/4, SuccessFactors, Ariba e outros | Na BTP (Cloud Foundry), com o IAS e o Work Zone | Vem de graça se o item estiver no My Inbox e o cliente tiver BTP |
| **SAP Mobile Start** | O app nativo de celular da SAP, com push e uma caixa de tarefas consolidada | No celular, pela BTP | Igual ao Task Center: vem de graça |
| **Situation Handling** | O S/4 detecta uma "situação" (um problema de negócio) e avisa os responsáveis, com o contexto e as ações sugeridas | No S/4, com modelagem de objeto e de cenário | Não agora |
| **SAP Build Process Automation** | O workflow e a automação low-code na BTP, sucessor do SAP Workflow Management | Na BTP | Não: tira o processo do S/4 |
| **Eventos de negócio (RAP business events)** | Um evento declarado no RAP BO ("pendência criada") que outros sistemas assinam, pelo Event Mesh | No S/4, publicado para fora pela BTP | Só para integração futura |
| **Notificações do Fiori** | O aviso no sino do launchpad, com ações rápidas, por um provedor de notificação | No S/4 (Gateway) | Sim |
| **Extended Notifications (SWN_SELSEN)** | O job clássico que junta os itens de trabalho e manda um e-mail por pessoa, com horário próprio | No S/4 | Talvez, só para os itens do My Inbox |

### 1.2 O que cada uma faz, com as fontes

**O Business Workflow clássico e o Flexible Workflow.**
- O Flexible Workflow é uma extensão do Business Workflow feita para o S/4, e os dois rodam sobre o mesmo motor ([Fonte de fornecedor](https://blog.sap-press.com/flexible-workflow-scenarios-in-sap-s4hana); [Fórum](https://blogs.sap.com/2019/08/15/workflow-in-s4hana-public-cloud-and-on-premise/)).
- O workflow clássico continua no on-premise e no private, mas não no public ([Fórum](https://blogs.sap.com/2019/08/15/workflow-in-s4hana-public-cloud-and-on-premise/)).
- Para o cliente novo de S/4, a SAP recomenda começar pelo flexível ([Fórum](https://blogs.sap.com/2019/08/15/workflow-in-s4hana-public-cloud-and-on-premise/)).
- O SAP Workflow Management foi substituído pelo SAP Build Process Automation. O modelo antigo não migra sozinho para o novo ([Fonte de fornecedor](https://blog.sap-press.com/the-future-of-sap-workflow-management)).

**Como se cria um cenário flexível próprio.** É o que precisaríamos para "aprovar uma ação ZAIG" no Manage Workflows.
- O caminho pedido é: o cenário (na transação SWDD_SCENARIO), uma regra de responsabilidade para achar o aprovador, uma classe de workflow, a configuração da tarefa no My Inbox, a ativação do cenário e os modelos de e-mail ([Fórum](https://blogs.sap.com/2021/06/22/sap-flexible-workflow-custom-scenario-development-with-my-inbox-integration/), por trecho de busca).
- A classe de execução herda de `CL_SWF_FLEX_IFS_RUN_APPL_BASE` ([Fórum](https://community.sap.com/t5/technology-blog-posts-by-sap/s-4hana-flexible-workflows-workflow-scenario-development-and-configuration/ba-p/13413093), por trecho de busca).
- As condições de início sob medida entram pelos BAdIs `SWF_WORKFLOW_CONDITION_DEF` e `SWF_WORKFLOW_CONDITION_EVAL` ([Fórum](https://blogs.sap.com/t5/enterprise-resource-planning-blogs-by-sap/purchase-order-flexible-workflow-add-customizing-workflow-start-condition/ba-p/13432696), por trecho de busca).
- O editor Manage Workflows lê e grava pelo serviço OData `SWF_FLEX_DEF_SRV`, com o objeto de autorização `S_WFFLXDEF` ([Fórum](https://community.sap.com/t5/technology-blog-posts-by-sap/s-4hana-flexible-workflows-workflow-scenario-development-and-configuration/ba-p/13413093), por trecho de busca).
- O agente sob medida vem do BAdI estático da gestão de responsabilidades (o RSM), ligado a uma regra criada no app "Manage Responsibility Rules". O ID da regra tem de ser igual ao valor do filtro do BAdI ([Fórum](https://groups.community.sap.com:443/t5/technology-blogs-by-members/determining-sap-flexible-workflow-agents-with-custom-responsibility-rules/bc-p/13558460); [Fórum](https://blogs.sap.com/2023/04/23/approval-workflow-for-service-quotation/)).
- Em 2025, um usuário ainda perguntava como usar o "Manage Teams and Responsibilities" num cenário próprio com classe como objeto líder, sem resposta confirmada ([Fórum](https://community.sap.com/t5/technology-q-a/custom-flexible-workflow-agent-determination-via-quot-manage-teams-and/qaq-p/14069727)).
- Um relato de fórum diz que a chave "Activated Unified Responsibility Management" no SWDD_SCENARIO não se desfaz ([Fórum](https://community.sap.com/t5/technology-q-a/flexible-workflow-agent-determination-rule-failed/m-p/14029066), relato de um usuário, a confirmar).

**Os prazos e o escalonamento no Flexible Workflow são frágeis, release a release.**
- Faltava o aviso de prazo da requisição de compra no Manage Workflows do S/4 2020 ([KBA 3294186, pelo título](https://userapps.support.sap.com/sap/support/knowledge/en/3294186)).
- A aba "Deadline Actions" não aparecia no SWDD_SCENARIO do 2021 ([KBA 3535607, pelo título](https://userapps.support.sap.com/sap/support/knowledge/en/3535607)).
- O lembrete dispara uma vez em vez de repetir ([KBA 3740454, pelo título](https://userapps.support.sap.com/sap/support/knowledge/en/3740454)).
- Quem quer escalonar ao gestor do aprovador pergunta no fórum como fazer ([Fórum](https://answers.sap.com/t5/enterprise-resource-planning-q-a/flexible-wf-deadline-notification-email-to-manager-s-of-approval-step/qaq-p/12755658)).

[Inferência] O prazo, o lembrete e o escalonamento devem morar na nossa pendência, num job nosso, e não no prazo do workflow. Assim valem igual no My Inbox, no nosso app e no ITSM.

**O My Inbox (F0862).**
- É o app de decisão do workflow, sucessor do "Approve Requests" e do Unified Inbox. Ele é habilitado copiando os tiles do catálogo técnico `SAP_BASIS_TCR_T` ([Fato](https://help.sap.com/fiori_bs2013/helpdata/en/41/fd595461fce630e10000000a44538d/content.htm); [KBA, pelo trecho](https://userapps.support.sap.com/sap/support/knowledge/en/2945458); [Fórum](https://blogs.sap.com/2017/02/08/leading-s4hana-ux-fiori-my-inbox-part-1-activation)).
- Os botões de decisão saem da tarefa: chave de decisão 0001 para aprovar e 0002 para rejeitar, natureza POSITIVE ou NEGATIVE, e o comentário pode ser obrigatório ([Fato](https://help.sap.com/saphelp_gateway20sp12/helpdata/en/45/ee25bc41b44154bbe3aa590c55248f/content.htm)).
- O serviço de workflow do Gateway só recebe a tarefa registrada nas atividades "Maintain Task Names and Decision Options" (`/IWWRK/WF_STEP`) ou "Workflow Pattern Customization" ([Fato](https://help.sap.com/saphelp_gateway20sp12/helpdata/en/45/ee25bc41b44154bbe3aa590c55248f/content.htm); [espelho da documentação da IMG](https://www.sapdatasheet.org/abap/cus0//iwwrk/wf_step.html)). Se os botões não aparecem, a causa costuma ser esta.
- A página de detalhe pode ser uma tela nossa (o app da pendência), aberta pelo My Inbox ([Fórum](https://blogs.sap.com/2020/07/31/fiori-my-inbox-integration-of-custom-detail-page/)). É por aí que o aprovador vê o risco antes de decidir.
- Problemas conhecidos: o tile mostra itens e o app abre vazio ([KBA 2403063, pelo título](https://userapps.support.sap.com/sap/support/knowledge/en/2403063)); "No items are currently available" ([KBA 2581933, pelo título](https://userapps.support.sap.com/sap/support/knowledge/en/2581933)); o item chega com mais de meia hora de atraso ([Fórum](https://userapps.support.sap.com/sap/support/knowledge/en/3171099), pelo trecho).

**O que um objeto Z precisa para pôr um item de aprovação no My Inbox** [Inferência, montada das fontes acima e do motor clássico]:

1. **O tipo de objeto.** Uma classe ABAP que implementa `IF_WORKFLOW` (a interface que deixa uma classe ser objeto de workflow), com a chave da ação ZAIG. Ela pode ter os eventos "aprovação pedida", "aprovada" e "rejeitada".
2. **A tarefa (TS)** com uma decisão do usuário (Aprovar/Rejeitar), o texto do item ("Aprovar: tirar 14 funções da IA X") e o objeto ZAIG no container.
3. **O modelo (WS)** com um passo de decisão. Depois da decisão, um passo em segundo plano chama a nossa classe, que grava a decisão na pendência. O workflow não executa a correção: quem executa é o nosso executor (seção 3).
4. **A determinação de agente.** Uma regra (tipo de regra "função" ou "classe") que lê o aprovador da nossa tabela. O dono da IA, o substituto e o gestor ficam conosco, não na organização de RH.
5. **O início.** A nossa classe dispara o evento pela `CL_SWF_EVT_EVENT=>RAISE`. Um `RAISE EVENT` do ABAP comum não chega ao gerenciador de eventos ([Fato](https://help.sap.com/saphelp_crm60/helpdata/en/58/d7df3dffadd95ee10000000a114084/content.htm)). A ligação do evento ao modelo fica na SWE2.
6. **O registro no My Inbox.** Pela `/IWWRK/WF_STEP`, com a tarefa, as decisões e a navegação para a nossa tela de detalhe.
7. **A volta.** Se alguém aprova no nosso app, a nossa classe conclui o item de trabalho pelas WAPIs do workflow, para não sobrar item órfão no My Inbox. [Inferência]

Os erros de agente são o tormento clássico do workflow sob medida: "nenhum agente encontrado", a regra que devolve um agente que não é agente possível da tarefa, o WF-BATCH como agente ([KBA 2682456, pelo título](https://userapps.support.sap.com/sap/support/knowledge/en/2682456); [Fórum](https://blogs.sap.com/2014/09/05/expected-causes-and-solutions-when-workflow-goes-to-a-wrong-agentnot-find-any-agent/)). [Inferência] A regra deve ler a nossa tabela e devolver sempre alguém, o substituto ou o administrador do produto, com um aviso, nunca uma lista vazia. A tarefa deve ser "tarefa geral", para não depender da organização.

**O SAP Task Center e o Mobile Start.**
- O Task Center aceita tarefas do S/4 a partir do 1809, inclusive as aprovações sob medida. Ele é um serviço da BTP Cloud Foundry, exige o IAS, um ID global de usuário, o Work Zone e uma conta por consumo (CPEA ou Pay-As-You-Go). As tarefas do S/4 on-premise são cobradas, e o cliente pode limitar os tipos de tarefa enviados. Provedor de terceiros ainda não é aceito ([Fato](https://pages.community.sap.com/topics/task-center/faq)).
- Com o S/4 on-premise, o acesso passa pelo Cloud Connector com propagação do usuário ([Fórum](https://blogs.sap.com/2022/12/01/sap-task-center-setup-for-s-4hana-on-premise)).
- O Mobile Start dá o push nativo e a caixa consolidada ([Fonte de fornecedor](https://www.sap.com/products/mobile/mobile-start.html)). A falha típica do push é o identificador do usuário diferente entre o S/4, o Work Zone e o Mobile Services ([Fórum](https://community.sap.com/t5/technology-q-a/mobile-start-push-notification/qaq-p/14005213)).

[Inferência] Para nós, o Task Center e o Mobile Start não pedem nenhum código a mais: bastam o item estar no My Inbox e o cliente já ter a BTP. Não devemos depender deles.

**O Situation Handling.**
- O framework estendido permite casos próprios, com objeto de situação, cenário e tipo de situação, nos apps "Manage Situation Objects", "Manage Situation Scenarios", "Manage Situation Types – Extended" e "My Situations – Extended". A série da SAP é do S/4 Cloud 2202 em diante ([Fórum](https://blogs.sap.com/2022/02/15/s-4hana-cloud-2202-brings-extended-situation-handling-framework/); [Fórum](https://community.sap.com/t5/enterprise-resource-planning-blog-posts-by-sap/custom-situation-cases-configure-your-own-use-cases-1-6/ba-p/13526769)).
- A orientação de design da SAP avisa que não é para aviso simples e pede limitar o número de situações por usuário ([Fórum](https://www.sap.com/design-system/fiori-design-web/v1-139/discover/sap-products/sap-s4hana-only/situation-handling/situation-handling), por trecho; a página não abriu).
- Há KBAs de tipo standard que não aparece e de botão de cópia desligado no cliente produtivo ([KBA 3772224](https://userapps.support.sap.com/sap/support/knowledge/en/3772224); [KBA 3769852](https://userapps.support.sap.com/sap/support/knowledge/en/3769852), pelo título).

[Inferência] O Situation Handling resolve um problema que já resolvemos (detectar e avisar) e acrescenta configuração ao cliente. Fica fora.

**Os eventos de negócio do RAP e o SAP Build Process Automation.**
- O evento é declarado na behavior definition e pode ser disparado até de código antigo ([Fórum](https://community.sap.com/t5/technology-blog-posts-by-sap/raise-rap-events-in-non-rap-applications/ba-p/13548973)). No on-premise, existe desde o 2022 ([Fórum](https://blogs.sap.com/2023/01/25/how-to-create-rap-business-events-in-s-4hana-on-premise-2022/)).
- Para sair do S/4, o evento precisa do Event Mesh e de uma ligação de saída ([Fato](https://developers.sap.com/tutorials/abap-environment-event-processing-s4h-onpremise)).
- O Build Process Automation começa um processo a partir de um evento do S/4 ([Fórum](https://community.sap.com/t5/technology-blog-posts-by-sap/business-events-with-sap-build-process-automation/ba-p/13581392)).

[Inferência] Declarar o evento "pendência criada/fechada" no nosso RAP BO custa pouco e deixa a porta aberta para o cliente que quiser ligar a pendência a outro sistema. Não é peça do piloto.

**As notificações do Fiori.**
- Todo provedor implementa `/IWNGW/IF_NOTIF_PROVIDER` ([Fato](https://help.sap.com/doc/saphelp_nw75/7.5.5/en-US/80/331a1a19464223897f9bd60584461f/content.htm)).
- O provedor é registrado na `/IWNGW/BEP_NPREG` e ativado na SPRO ("Notification Channel Provider Enablement"). A notificação é criada por `/IWNGW/CL_NOTIFICATION_API=>CREATE_NOTIFICATIONS`, chamável de qualquer ponto do código ([Fórum](https://blogs.sap.com/2017/09/18/triggering-notification-to-sap-fiori); [Fórum](https://blogs.sap.com/2017/02/14/leading-s4hana-ux-notification-center-part-2-providing-notifications/)).
- A ação rápida no próprio aviso (por exemplo "Abrir") sai do `handle_action` ([Fórum](https://tech-blog.exxcellent.de/posts/2021-01-25-sapfiori_notifications1/SAP-Fiori-Notifications-Part-1)).
- A interface não é permitida no ABAP Cloud ([KBA 3741597, pelo título](https://userapps.support.sap.com/sap/support/knowledge/en/3741597)).

[Inferência] No ABAP clássico do pacote ZAIG, ela é a escolha certa. Se o produto um dia for ABAP Cloud puro, esta é uma das peças a trocar.

**As Extended Notifications (SWN_SELSEN).**
- A seleção cria os avisos dos itens de trabalho (tabela `SWN_NOTIF`) e a entrega manda o e-mail. O horário e os destinatários ficam na SWNCONFIG. O relatório roda uma instância por vez ([Fato](https://help.sap.com/saphelp_tm81/helpdata/en/27/9a793426cea749b18fa409565c3dee/content.htm)).
- Dá para mandar vários itens num e-mail ([Fórum](https://community.sap.com/t5/technology-blog-posts-by-members/multiple-notifications-in-one-mail-using-extending-notification/ba-p/13284480)).
- Problemas conhecidos: o reenvio de itens antigos em produção e o aviso que não chega à SOST ([Fórum](https://answers.sap.com/questions/7956827/swnselsen-in-production-sending-all-old-notificati.html)).

[Inferência] O SWN_SELSEN só enxerga itens de trabalho. A nossa pendência de "corrigir" não é item de trabalho. Por isso, o resumo diário deve ser nosso (seção 5).

### 1.3 O que reaproveitar, em resumo

| Peça da SAP | Usar? | Para quê | Complexidade |
|---|---|---|---|
| RAP (BO, ações, validações, OData V4) | Sim, é o núcleo | A pendência, a ação, a campanha, com as regras de segregação nas validações | Média |
| Business Workflow clássico, um modelo genérico | Sim, na 1ª onda depois do mínimo | Pôr a aprovação no My Inbox, no Task Center e no Mobile Start | Média |
| Flexible Workflow com cenário ZAIG | Depois | Deixar o cliente montar níveis e condições no Manage Workflows | Alta |
| My Inbox (F0862) | Sim | A porta da aprovação | Baixa, depois do workflow |
| Notificações do Fiori | Sim | O aviso no sino, só para o crítico e para o "é a sua vez" | Baixa a média |
| E-mail pelo SAPconnect (CL_BCS) | Sim | O resumo diário e o crítico na hora | Baixa |
| SWN_SELSEN | Opcional | Se o cliente já usa, para os itens do My Inbox | Baixa |
| Situation Handling | Não | — | Alta |
| SAP Build Process Automation | Não | — | Alta, e exige BTP |
| Evento RAP | Mais tarde | Integração com outros sistemas | Baixa |

---

## 2. Como as ferramentas de GRC fazem a remediação

### 2.1 SAP Process Control: o achado, o plano e quem fecha

- O achado (issue) nasce de um teste manual que falhou, de uma avaliação abaixo de "adequada" ou avulso ("ad hoc"). Ele tem nome, descrição, prioridade obrigatória (baixa, média, alta), tipo de objeto e dono. O prazo do achado é opcional. Ele pode ser rascunho ou anulado ([Fato](https://learning.sap.com/courses/discovering-the-key-functionalities-of-sap-process-control/exploring-the-concept-of-issue-and-remediation)).
- O dono do achado recebe a tarefa e escolhe uma de três: criar o plano de remediação, fechar sem plano ou repassar a outra pessoa. O plano exige nome, início, prazo, dono e descrição ([Fato](https://learning.sap.com/courses/discovering-the-key-functionalities-of-sap-process-control/exploring-the-concept-of-issue-and-remediation)).
- O último executor conclui o plano e o devolve ao dono do achado, que fecha ou reabre ([Fórum](https://sapinsider.org/?p=14681)). Na referência da SAP, o dono do achado revisa a remediação e fecha ([Fato](https://help.sap.com/saphelp_grcrm101/helpdata/en/6b/b79cfcf52f44ad9c91ce03d383bd5d/content.htm), pelo trecho).
- A trilha guarda as mudanças de campo ao gravar, enviar, anular e repassar, com data e hora ([Fato](https://learning.sap.com/courses/discovering-the-key-functionalities-of-sap-process-control/exploring-the-concept-of-issue-and-remediation)).
- As armadilhas conhecidas: o achado ad hoc manda o item do plano ao dono errado, e só a SWIA conserta ([KBA 3789818, pelo título](https://userapps.support.sap.com/sap/support/knowledge/en/3789818)); o achado do monitoramento contínuo chega sem dono e trava o plano ([KBA 3087343, pelo título](https://userapps.support.sap.com/sap/support/knowledge/en/3087343)).

[Inferência] As duas armadilhas mostram o que nunca deixar acontecer: uma pendência sem dono e um item de workflow como única cópia do estado. A nossa pendência nasce sempre com dono (o dono da IA, ou o administrador do produto, com aviso) e o estado mora na tabela.

### 2.2 SAP Access Control: a campanha de revisão de acesso (UAR)

- **Os papéis.** O administrador agenda a geração e cuida das rejeições. O revisor é o gestor (vê por usuário) ou o dono do papel (vê por papel). O coordenador confere que todos revisaram e mantém o prazo ([Fato](https://learning.sap.com/courses/discovering-the-main-functionalities-of-sap-access-control/performing-user-access-review_f0a1d920-abe1-4637-9a1f-5dc9b84b37ad)).
- **Os passos.** Gerar os dados (job), revisar os pedidos (opcional), mandar às caixas dos revisores (job "Update Workflow for UAR request"), revisar (aprovar, remover ou repassar cada atribuição), rejeitar o usuário de quem não é mais responsável, tratar as rejeições (job que gera novos pedidos) e o relatório de histórico ([Fato](https://learning.sap.com/courses/discovering-the-main-functionalities-of-sap-access-control/performing-user-access-review_f0a1d920-abe1-4637-9a1f-5dc9b84b37ad)).
- **A remoção.** Só vale depois que o revisor envia. Os papéis marcados para remoção são tirados do usuário no sistema de destino, e uma regra pode mandar as remoções a um estágio a mais, como a segurança da TI ([Fato](https://learning.sap.com/courses/discovering-the-main-functionalities-of-sap-access-control/performing-user-access-review_f0a1d920-abe1-4637-9a1f-5dc9b84b37ad); [Fato](https://help.sap.com/saphelp_grcac53/helpdata/en/29/733fbed65e437e8d1e51407e3923bb/content.htm)).
- **O uso.** O uso do papel (a última execução e a contagem, na `GRACROLEUSAGE`) é só informação extra ao revisor. Ele depende de jobs de sincronização, que falham em alguns conectores ([Fórum](https://archive.sap.com/discussions/thread/3405870); [KBA 2810491, pelo título](https://userapps.support.sap.com/sap/support/knowledge/en/2810491)). Não dá para limitar a janela de uso aos últimos 12 meses ([Fórum](https://archive.sap.com/discussions/thread/3776637)). A SailPoint permite escolher a janela de uso da revisão ([Fonte de fornecedor](https://documentation.sailpoint.com/access-risk-mgmt/help/reviews/choose_user_to_role_settings.html)).
- **As queixas.** O papel que não sai do sistema de destino ([KBA 3652071, pelo título](https://userapps.support.sap.com/sap/support/knowledge/en/3652071)); nenhum aviso quando o papel é removido ([KBA 3370018, pelo título](https://userapps.support.sap.com/sap/support/knowledge/en/3370018)); o revisor que rejeitou o usuário quando queria remover o papel ([Fórum](https://blogs.sap.com/2014/11/20/user-access-review-issues-and-fixes-sp13/)).

[Inferência] Três lições para nós.
1. **O uso real é o centro da tela, não a nota de rodapé.** "Pode contra fez" ao lado de cada acesso, com a janela escolhida (90 dias, por padrão).
2. **"Não é meu" é uma decisão de primeira classe**, que volta ao coordenador, e não um "rejeitar" confundível com "remover".
3. **A remoção sai em lote depois do envio, como correção pronta**, com a prova de que saiu e o aviso a quem perdeu o acesso.

### 2.3 O MSMP: o motor de workflow do GRC

O MSMP (o workflow de vários estágios e caminhos do GRC) é poderoso e é parte da fama de difícil. As queixas de fórum e de KBA são concretas:
- o pedido posto em espera e liberado não escalona mais ([KBA 2908656, pelo trecho](https://userapps.support.sap.com/sap/support/knowledge/en/2908656));
- o escalonamento e o aviso são configurados à parte, e o escalonamento dispara sem e-mail ([Fórum](https://archive.sap.com/discussions/thread/3646274));
- as configurações de aviso ficam em branco depois de um transporte ou de um upgrade ([KBA 2205660, pelo trecho](https://userapps.support.sap.com/sap/support/knowledge/en/2205660));
- o escalonamento que continua depois de desligado ([Fórum](https://archive.sap.com/discussions/thread/3599833)).

[Inferência] O desenho da seção 6 copia o necessário: um aprovador e um substituto por tipo de ação, com um segundo nível só para a ação de risco alto. O escalonamento é uma mudança de estado da pendência, gravada na trilha, e não um evento de workflow.

### 2.4 Fora da SAP: ServiceNow, Optro (o antigo AuditBoard), Hyperproof, Vanta e Drata

- **ServiceNow (Policy and Compliance).** Depois de triado e investigado, o achado é **remediado** (a intenção de corrigir a causa) ou **aceito** (a intenção de criar uma exceção). O controle aceito continua "não conforme" até a nova avaliação. As tarefas de remediação têm responsável, prioridade, datas planejadas e reais ([Fato](https://www.servicenow.com/docs/r/aUYojakX2btrvRdtS_~doA/ClOyZUjaZkzAtcmha_rMpA)). Na resposta a vulnerabilidades, a tarefa passa por "Under Investigation", "Awaiting Implementation", "In Review", "Resolved", "Deferred" e "Closed" ([Fato](https://www.servicenow.com/docs/r/xanadu/security-management/vulnerability-response/vr-rt-vi-states.html)).
- **Optro.** É o novo nome do AuditBoard desde 09/03/2026 ([Fonte de fornecedor](https://optro.ai/blog/meet-optro-auditboard-unveils-new-identity-as-ai-transforms-grc); [Fórum](https://www.accountingtoday.com/news/auditboard-now-styles-itself-optro)). A plataforma junta os achados com dono, prazo, nota de risco e passos de remediação ligados à auditoria e ao controle de origem ([Fonte de fornecedor](https://optro.ai/resources/on-demand-webinar/data-driven-governance-automating-end-to-end-issue-management-for-executive-oversight), por trecho). Consultorias defendem que quem valida (a segunda linha ou a auditoria) não seja quem corrigiu, contra a autoatestação ([Fórum](https://www.smartsuite.com/grc-foundation/issue-remediation-and-validation-how-to-prove-the-fix-worked)). Não achamos a documentação da Optro sobre a validação, só material de marketing e de terceiros.
- **Hyperproof.** A remediação é feita por tarefas no achado, com dono individual ou de grupo. O achado tem um dono de negócio e o prazo da remediação. Um único achado vencido põe o controle "em risco" ([Fonte de fornecedor](https://intercom.help/hyperproofio/en/articles/14304994-remediating-issues-with-tasks); [Fonte de fornecedor](https://intercom.help/hyperproofio/en/articles/14303633-control-maintenance-past-due-issues)). A tarefa pode ser repetida com aprovação e virar tarefa na ServiceNow ([Fonte de fornecedor](https://intercom.help/hyperproofio/en/articles/14305075-creating-a-repeating-task-with-an-approval); [Fonte de fornecedor](https://intercom.help/hyperproofio/en/articles/14304347-creating-a-servicenow-task-from-hyperproof)).
- **Vanta.** A remediação tem SLA por categoria, contado do instante da detecção, em horas, dias ou dias úteis. Mudar o SLA vale só para os itens novos ([Fonte de fornecedor](https://help.vanta.com/en/articles/11346006-managing-slas); [Fonte de fornecedor](https://help.vanta.com/en/articles/11951321-how-vanta-calculates-vulnerability-slas)).
- **Drata.** O resumo semanal de segunda-feira traz as tarefas dos próximos sete dias, e o aviso de vencidas sai duas vezes por semana. O escalonamento ao gestor é montado em workflows ([Fonte de fornecedor](https://drata.com/updates/get-notified-when-tasks-are-overdue); [Fonte de fornecedor](https://help.drata.com/en/articles/5452988-my-settings-notifications); [Fonte de fornecedor](https://drata.com/blog/introducing-custom-workflow-automation)).

### 2.5 O que fica para nós

| Ideia | De onde | Como entra |
|---|---|---|
| O dono do problema fecha; quem corrige só entrega | Process Control | O estado "aguardando verificação"; o botão fechar não aparece para quem corrigiu |
| Remediar ou aceitar | ServiceNow | Dois caminhos para fechar: corrigida, ou aceita como exceção (vira uma exceção com dono, validade e compensatório) |
| SLA contado da detecção, por categoria | Vanta | O prazo nasce da gravidade da regra; mudar o SLA não mexe nas pendências abertas |
| A vencida derruba o controle | Hyperproof | A Torre de Controle desconta pontos pela pendência vencida |
| Remoção só depois do envio; "não é meu" | Access Control | A campanha |
| Validação por outra pessoa, contra a autoatestação | Consultorias de auditoria | O verificador; e, onde dá, **o próprio produto refaz a checagem** (seção 6) |

---

## 3. Executar a correção com segurança dentro do SAP

### 3.1 As ações e as APIs

| Ação | Como se faz no SAP | Armadilha | Desfazer | Complexidade |
|---|---|---|---|---|
| **Tirar da IA as ferramentas que ela nunca usou** (a permissão na porta do produto) | Mudar a nossa tabela de permissões (`ZAIG_PERMIS`) | Nenhuma de SAP: é dado nosso | Gravar a linha de antes e restaurar | Baixa |
| **Tirar papéis do usuário SAP da IA ou da pessoa** | Ler com `BAPI_USER_GET_DETAIL`, montar a lista **completa** sem os papéis a tirar, gravar com `BAPI_USER_ACTGROUPS_ASSIGN` e `BAPI_TRANSACTION_COMMIT` ([Fórum](https://community.sap.com/t5/technology-q-a/abap-add-remove-a-user-role/qaq-p/12246232)) | A `ASSIGN` substitui todas as atribuições ([Fórum](https://answers.sap.com/questions/2094913/bapiuseractgroupsassign-does-not-work-as-advertise.html); [KBA 3335558, pelo título](https://userapps.support.sap.com/sap/support/knowledge/en/3335558)). Os fóruns divergem se a `BAPI_USER_ACTGROUPS_DELETE` tira um papel ou todos ([Fórum](https://archive.sap.com/discussions/thread/3359262)): não usar. Com a CUA (administração central de usuários), a família é outra, `BAPI_USER_LOCACTGROUPS_*`, no sistema central ([Fórum](https://answers.sap.com/questions/9160198/assigning-roles-in-cua.html)) | Regravar a lista da foto de antes, com as validades originais | Média |
| **Encurtar a validade de um papel** (em vez de tirar) | A mesma `ASSIGN`, com a data de fim de hoje | Nos documentos de modificação, a mudança de validade aparece como remoção mais inclusão ([KBA 3167484, pelo título](https://userapps.support.sap.com/sap/support/knowledge/en/3167484)) | Regravar a validade antiga | Média |
| **Bloquear um usuário** | `BAPI_USER_LOCK`; conferir com `BAPI_USER_GET_DETAIL` (ISLOCKED) ([Fórum](https://archive.sap.com/discussions/thread/1025184)) | O bloqueio de administrador é o UFLAG 64; com a CUA, a BAPI age de forma global ([Fórum](https://community.sap.com/t5/application-development-and-automation-blog-posts/uflag-values-1-65-97/ba-p/12985519); [Fórum](https://community.sap.com/t5/application-development-and-automation-discussions/user-lock/m-p/4337488)); há relato de relatório que mostra desbloqueado o que está com UFLAG 64 ([KBA 3426958, pelo título](https://userapps.support.sap.com/sap/support/knowledge/en/3426958)) | `BAPI_USER_UNLOCK` | Baixa |
| **Expirar uma exceção** | Mudar a validade na nossa `ZAIG_RG_EXC` para hoje | Nenhuma de SAP | Restaurar a validade | Baixa |
| **Desativar um serviço ICF** | Não achamos um método liberado. A SAP oferece o relatório `RS_ICF_SERV_MASS_PROCESSING`, que ativa e desativa serviços de um arquivo CSV ([KBA 2989913, pelo trecho](https://userapps.support.sap.com/sap/support/knowledge/en/2989913)). Desativar guarda o serviço sem apagar ([Fato](https://help.sap.com/doc/saphelp_nw74/7.4.16/en-us/46/d28dfa34bb12bee10000000a1553f7/content.htm), pelo trecho) | O rastro da mudança no ICF é assunto de KBA própria, com "sem histórico de mudança" entre as palavras-chave ([KBA 3787645](https://userapps.support.sap.com/sap/support/knowledge/en/3787645); [KBA 3303799](https://userapps.support.sap.com/sap/support/knowledge/en/3303799), pelo título) | Reativar, mas quebrar um serviço em uso derruba uma integração | Alta: no piloto, recomenda e guia |

### 3.2 A trilha: o que o SAP grava e o que gravamos nós

- **O que o SAP grava.** As mudanças de atribuição de papel ficam nos documentos de modificação standard, e a atribuição atual na `AGR_USERS`. A `USH04` guarda o histórico de perfis, não de papéis ([Fórum](https://archive.sap.com/discussions/thread/257229)). Os relatórios ficam na SUIM: `RSUSR100N` para usuários e `RSSCD100_PFCG` para atribuições de papel ([Fato](https://help.sap.com/saphelp_nwce10/helpdata/en/90/c3e45b841f214ca32fcc17f7eb059e/content.htm)). Esses relatórios têm KBAs de resultado incompleto ou errado ([KBA 2725213](https://userapps.support.sap.com/sap/support/knowledge/en/2725213); [KBA 3303445](https://userapps.support.sap.com/sap/support/knowledge/en/3303445), pelo título). O bloqueio também gera documento de modificação ([KBA 3298804, pelo título](https://userapps.support.sap.com/sap/support/knowledge/en/3298804)).
- **O que gravamos nós.** O documento de modificação do SAP mostra quem mudou (o usuário técnico executor), mas não por quê nem quem aprovou. [Inferência] A nossa trilha (`ZAIG_ACAO_LOG`, só de inclusão, nunca apaga) guarda:
  - a pendência, a ação, os parâmetros e a foto do antes;
  - quem pediu, quem aprovou, quando e com qual comentário;
  - o retorno da BAPI e a foto do depois, lida de novo do SAP;
  - a chave do documento de modificação, para o auditor ir do nosso registro ao do SAP.

  O Cofre de Evidências usa este par como prova.

### 3.3 Quatro olhos e quem executa

[Inferência, desenho]
- **Três pessoas diferentes, verificadas no RAP BO e não só na tela:** quem pediu (ou o produto, quando a correção é gerada) não aprova; quem aprova não fecha; quem corrigiu não fecha.
- **A IA do produto nunca aprova.** Ela só propõe, coerente com o princípio do catálogo de que a IA do produto só recomenda.
- **Quem executa é um usuário técnico (`ZAIG_EXEC`, do tipo sistema)**, não o aprovador. O aprovador de negócio não tem nem deve ter as autorizações de administração de usuário (`S_USER_GRP`, `S_USER_AGR`). O `ZAIG_EXEC` as tem só para os grupos de usuário e os papéis que o cliente liberar. A execução roda num job ou numa tarefa em segundo plano, disparada pela aprovação.
- **Uma ação aprovada vale uma vez e só como foi aprovada:** o executor confere que os parâmetros não mudaram desde a aprovação (uma impressão digital dos parâmetros gravada na aprovação) e que o estado do SAP ainda é o da foto de antes. Se alguém mudou o usuário no meio, a ação para e volta como "mudou desde a aprovação". É a mesma ideia da aprovação vinculada ao digest do [parecer do MCP-SAFE](../PARECER_MCP_SAFE.md).
- **A ação de risco alto** (bloquear uma pessoa, tirar um papel de produção de uma pessoa) pede dois aprovadores. A de risco baixo (tirar de uma IA a ferramenta nunca usada, expirar uma exceção vencida) pede um.

### 3.4 Desfazer

[Inferência] Nenhuma BAPI desfaz sozinha. O desfazer é uma **ação nova**, gerada da foto de antes, que passa pela mesma aprovação simplificada (um aprovador), grava a própria trilha e deixa a pendência original reaberta. A janela do desfazer é configurável (30 dias, por exemplo). Depois dela, o desfazer vira um pedido de acesso comum.

**O risco de reversão por fora.** Se o cliente provisiona os acessos pelo GRC Access Control, pelo SAP Cloud Identity Access Governance ou por um IdM, a nossa remoção feita direto no S/4 pode ser desfeita na próxima sincronização, ou contrariar o processo de acesso dele. [Inferência] Nesse cliente, a correção pronta deve virar um pedido no sistema de acesso dele ou um chamado (seção 4), e não uma BAPI. É a primeira pergunta ao dono (seção 7).

---

## 4. A ligação com o ITSM (ServiceNow, Jira)

**Como criar o chamado a partir do SAP.**
- **ServiceNow.** `POST /api/now/v1/table/incident` (ou a tabela que o cliente usar, como `sc_task` ou `change_request`) pela Table API ([Fato](https://www.servicenow.com/docs/r/X_ZQ_RKgNslb5ePCBJd7Sw/MqojCUIEzok8HjfV6BmxjA)). A resposta traz o número e o `sys_id`.
- **Jira.** `POST /rest/api/3/issue`; a resposta traz o ID e a chave ([Fato](https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issues); [Fonte de fornecedor](https://www.atlassian.com/blog/development/creating-a-jira-cloud-issue-in-a-single-rest-call)).
- **No ABAP.** O `CL_HTTP_CLIENT=>CREATE_BY_DESTINATION`, com uma destinação HTTP (tipo G) na SM59, e o cliente OAuth 2.0 do ABAP para o token ([Fato](https://help.sap.com/saphelp_em92/helpdata/en/d7/b8d91ad2ef40e6aee5fb071bb75193/content.htm); [Fórum](https://blogs.sap.com/2019/07/24/call-sap-cloud-platform-workflow-from-abap-using-an-oauth-access-token/)). O segredo fica na destinação ou no cofre do SAP, nunca na nossa tabela.

**Como sincronizar o estado.** O webhook do Jira exige uma URL HTTPS pública com certificado confiável. O webhook registrado pela API expira em 30 dias. Depois de uma queda do destino, o Jira tenta de novo uma vez só ([Fórum](https://hookdeck.com/webhooks/jira); [Fato](https://developer.atlassian.com/cloud/jira/software/webhooks/)). [Inferência] Expor o S/4 à internet para receber webhook é inaceitável na maioria dos clientes. **O caminho é puxar:** um job nosso lê de tempos em tempos (de 15 em 15 minutos, por exemplo) o estado dos chamados abertos, pela Table API ou por uma consulta JQL, e grava na pendência. Quem tiver a Integration Hub da ServiceNow pode fazer o inverso, com a ServiceNow chamando o SAP por RFC. Os spokes de S/4 têm ações sobre BAPIs e um "Execute RFC" genérico ([Fato](https://www.servicenow.com/docs/r/PjeVwAzGnEEzroXtwXYanw/yilnwzP6zsk15CWvteJGcg)). Não há spoke pronto para a administração de usuários SAP ([Fórum](https://www.servicenow.com/community/virtual-agent-forum/sap-user-lock-unlock-virtual-agent-integration/m-p/3313809)).

**A integração entre o GRC e a ServiceNow também não é de prateleira.** A SAP tem uma KBA sobre ligar o Access Control 12.0 à ServiceNow ([KBA 3329052, pelo título](https://userapps.support.sap.com/sap/support/knowledge/en/3329052)). Nos fóruns, a resposta comum é desenvolvimento sob medida (serviços OData ou o web service de estado do pedido) ou um produto de terceiro ([Fórum](https://community.sap.com/t5/financial-management-q-a/service-now-integration-with-sap-grc/qaq-p/12639087); [Fórum](https://www.servicenow.com/community/itsm-forum/servicenow-integration-with-sap-grc-access-control/m-p/2445650)).

**Quando a caixa do SAP e quando o ITSM.** [Inferência, regra de desenho]

| Situação | Onde a pessoa trabalha | Por quê |
|---|---|---|
| Aprovação do dono de negócio (nova IA, exceção, correção pronta) | Central de Ação e My Inbox | O risco é mostrado com o dado do SAP; o aprovador de negócio não vive no ITSM |
| Campanha de revisão | Central de Ação | Precisa do "pode contra fez" lado a lado |
| Correção que a TI faz à mão (desativar ICF, mudar parâmetro, nota de segurança) | ITSM do cliente, com a pendência espelhada | A TI do cliente trabalha por chamado e por mudança com janela; o chamado vira a ordem de serviço |
| Correção que o produto executa | Central de Ação; o chamado é só aviso, se o cliente pedir | A execução e a prova estão no SAP |

**A pendência continua dona da verdade.** O chamado fechado põe a pendência em "aguardando verificação", nunca em "fechada". Quem fecha é o verificador, ou o produto, ao refazer a checagem. É o "quem corrige não fecha" aplicado ao ITSM.

---

## 5. O desenho dos avisos

**A queixa a evitar.**
- No Process Control, o excesso de e-mail faz o usuário criar regra para desviar ou apagar as mensagens. Apagar ou desviar a tarefa estraga a evidência de compliance ([Fórum](https://www.compact.nl/articles/a-practical-view-on-sap-process-control/)).
- No GRC, há KBAs de e-mail duplicado, de aviso que chega a quem não devia e de configuração para juntar os e-mails que ainda manda um por item ([KBA 2062652](https://userapps.support.sap.com/sap/support/knowledge/en/2062652); [KBA 1667282](https://userapps.support.sap.com/sap/support/knowledge/en/1667282), pelo trecho da busca).
- O GRC tem um BAdI só para suprimir avisos por tipo de pedido, `BADI_GRFN_MSMP_NOTIFICATION` ([KBA, pelo trecho](https://userapps.support.sap.com/sap/support/knowledge/en/2198784)).
- O mercado de compliance contínuo agrupa por padrão. A Vanta manda um e-mail às segundas com as tarefas abertas, com a opção de diário ou semanal, às 11h UTC, igual para todos ([Fonte de fornecedor](https://help.vanta.com/en/articles/11345593-personnel-reminders); [Fonte de fornecedor](https://help.vanta.com/en/articles/11345394-notifications-and-notification-settings)). A Drata manda o resumo semanal às segundas e as vencidas duas vezes por semana ([Fonte de fornecedor](https://drata.com/updates/get-notified-when-tasks-are-overdue)).

**As regras de aviso.** [Inferência, desenho]

| Evento | Canal | Quando |
|---|---|---|
| Pendência nova, normal | Nenhum na hora; entra no resumo | No resumo do dia seguinte |
| "É a sua vez" de aprovar | Sino do Fiori na hora; o item no My Inbox; no resumo | Na hora, sem e-mail avulso |
| Crítica (uma IA lendo CPF em massa, uma ação de risco alto esperando) | Sino e e-mail na hora | Na hora, no máximo um por pendência |
| Vence em 3 dias | No resumo, em destaque | Diário |
| Vencida | No resumo; ao gestor no escalonamento | Diário |
| Campanha aberta | Um e-mail na abertura e o progresso no resumo | Na abertura e diário |

**O resumo diário.** Um job nosso (`ZAIG_RESUMO`), às 7h no fuso do cliente, manda **um e-mail por pessoa e só se houver algo**. O e-mail traz:
- três números: minhas pendências, vencidas, e as que vencem esta semana;
- as cinco mais urgentes, cada uma com o link direto para a pendência no launchpad;
- uma linha para as aprovações esperando.

Ele sai pelo SAPconnect (`CL_BCS`, a interface de envio do SAP, e a SCOT configurada). O destinatário pode escolher semanal em vez de diário, menos para a crítica. A diretoria recebe só o resumo semanal da Torre de Controle.

**O escalonamento.** [Inferência, desenho] A pendência vencida sobe um nível por vez, em dias contados do prazo (configuráveis por gravidade):
- **nível 0, o responsável:** no prazo;
- **nível 1, o substituto e o dono:** a partir de 3 dias de atraso;
- **nível 2, o gestor do dono:** a partir de 7 dias;
- **nível 3, o comitê ou o administrador do produto:** a partir de 15 dias.

Cada subida é uma linha na trilha e aparece no resumo de quem recebeu. O escalonamento nunca muda o responsável sozinho: ele só acrescenta quem precisa saber. A pendência em espera (por exemplo, esperando um chamado) continua contando o prazo, contra o defeito do MSMP em que o pedido em espera deixa de escalonar.

**De onde vêm o substituto e o gestor.** Da nossa tabela de responsáveis (`ZAIG_DONO`): o dono, o substituto, o gestor e a ausência com início e fim. Se o cliente usa a substituição do workflow da SAP, o item do My Inbox já segue a substituição dele. [Inferência] Ler o gestor da estrutura de RH (as tabelas de organização do HCM) só se o cliente usar o HCM no mesmo S/4. Não é o caso comum no S/4 com SuccessFactors.

---

## 6. O nosso desenho

### 6.1 Os objetos e os estados

| Objeto | Tabela (proposta) | O que guarda | Estados |
|---|---|---|---|
| **Pendência** | `ZAIG_PEND` | O tipo (corrigir, aprovar, revisar, renovar), a origem (o achado, a regra, o caso, a campanha, a exceção), o objeto (a IA, o usuário SAP, o serviço), o dono, o responsável pela correção, o verificador, a gravidade, o prazo (do SLA da gravidade, contado da detecção), o passo sugerido em linguagem de negócio, a ação proposta, o chamado externo, o nível de escalonamento | Aberta → Em correção → Aguardando verificação → Fechada. Fechada sempre com motivo: corrigida, aceita como exceção, falso positivo, duplicada ou não se aplica. "Reaberta" volta a Aberta. **"No prazo", "Vence esta semana" e "Vencida" não são estados**: são a situação do prazo, calculada |
| **Ação (a correção pronta)** | `ZAIG_ACAO` | O tipo da ação (tirar ferramenta, tirar papel, encurtar validade, bloquear, expirar exceção), os parâmetros, a impressão digital deles, a foto de antes e a de depois, o nível de risco, os aprovadores exigidos | Proposta → Aguardando aprovação → Aprovada → Executando → Executada; ou Rejeitada, Falhou, Mudou desde a aprovação, Desfeita |
| **Decisão** | `ZAIG_DECISAO` | Quem decidiu, o quê, quando, o comentário (obrigatório na rejeição), o risco que a pessoa viu na hora | Gravada uma vez; nunca muda |
| **Campanha** | `ZAIG_CAMP`, `ZAIG_CAMP_ITEM` | O escopo (todas as IAs, os terceiros, um sistema), a janela de uso, o coordenador, o prazo; um item por acesso, com o revisor e a decisão (manter, remover, encurtar a validade, "não é meu") | Rascunho → Aberta → Em fechamento → Fechada |
| **Exceção** | `ZAIG_RG_EXC` (já existe) | O sujeito, a regra, o motivo, a validade, o dono, **o controle compensatório e a prova da última execução** | Valendo, Vence em breve, Sem prova, Vencida |
| **Responsáveis** | `ZAIG_DONO` | O dono, o substituto, o gestor, a ausência | — |
| **Trilha** | `ZAIG_PEND_LOG` | Toda mudança de estado, de responsável, de prazo e de nível, com quem, quando e de onde (o app, o My Inbox, o job, o ITSM) | Só inclusão |

A pendência nunca se apaga: ela só se fecha com motivo. A trilha é só de inclusão. Os dois são prova para o Cofre de Evidências.

### 6.2 O que roda onde

| Peça | Onde | Tecnologia |
|---|---|---|
| O app Central de Ação | Launchpad do S/4, no espaço do produto | UI5 freestyle (cartões e gráficos), sobre OData V4 do RAP BO `ZAIG_R_PEND` |
| As regras de segregação, os estados e as ações | S/4 | RAP: ações (`assumir`, `proporCorrecao`, `enviarParaAprovacao`, `aprovar`, `rejeitar`, `entregar`, `verificar`, `fechar`, `reabrir`), validações e autorizações por instância |
| A criação da pendência | S/4 | Chamada pelas classes que acham (o Raio-X, a porta, as regras, a campanha, o vencimento da exceção), numa API só, `ZCL_AIG_PEND_API=>CRIAR`, que não duplica (uma pendência aberta por regra e objeto) |
| A aprovação no My Inbox | S/4 | Um modelo de workflow genérico (WS) com uma tarefa de decisão; a classe `ZCL_AIG_WF_ACAO` (`IF_WORKFLOW`); a regra de agente que lê a `ZAIG_DONO` |
| A execução | S/4, em segundo plano, no usuário `ZAIG_EXEC` | `ZCL_AIG_EXECUTOR`, uma classe por tipo de ação, com conferir, executar, ler de novo e desfazer |
| A verificação automática | S/4 | O executor, ou o job da regra, refaz a checagem que gerou o achado e põe a pendência em "Aguardando verificação" com a prova; um verificador humano fecha, ou a regra fecha sozinha nos tipos que o cliente liberar |
| O resumo, o escalonamento e o vencimento | S/4, jobs diários | `ZAIG_RESUMO`, `ZAIG_ESCALONAR`, `ZAIG_VENCER_EXC` |
| O aviso no sino | S/4 (Gateway) | O provedor `ZCL_AIG_NOTIF_PROVIDER` |
| O ITSM | S/4 para fora | SM59 com OAuth; o job `ZAIG_ITSM_SYNC` puxa o estado |
| Task Center e Mobile Start | BTP do cliente, se existir | Nada nosso: vêm do My Inbox |

### 6.3 As telas e os fluxos, passo a passo

**Tela 1: a caixa ("Minhas pendências").**
1. O usuário abre o tile "Central de Ação" no launchpad. O tile mostra o número de vencidas.
2. No topo ficam três números clicáveis: minhas pendências, vencidas, e as que vencem esta semana.
3. Logo abaixo ficam quatro abas, cada uma com a contagem: **Corrigir**, **Aprovar**, **Revisar** e **Renovar**.
4. Cada item é um cartão com:
   - o quê ("A IA Atendimento-Bot tem 14 funções que não usou em 90 dias");
   - o porquê (a regra e a evidência numa linha);
   - o passo sugerido;
   - o prazo com a cor;
   - o botão principal. Quando a correção é uma ação no SAP, o botão já é a ação ("Pedir aprovação para tirar").
5. Um seletor troca para "Do meu time", que mostra o gestor por responsável e por idade, e para "Todas", que mostra ao administrador do produto todas as pendências.
6. O dono de negócio vê só as dele, em linguagem de negócio, sem o nome técnico do papel, que aparece só no detalhe.

**Tela 2: o detalhe da pendência.**
1. **O cabeçalho:** o título, o estado, o prazo, o dono, o responsável, o verificador e o nível de escalonamento.
2. **A seção "Por quê":** a regra, a evidência (o link para o caso na linha do tempo do Raio-X) e o risco.
3. **A seção "O que fazer":** o passo sugerido. Se houver correção pronta, mostra exatamente o que muda, no formato "antes → depois" (as 14 funções listadas, cada uma com o último uso: "nunca", "há 140 dias").
4. **A seção "Histórico":** a trilha.
5. **As ações, conforme o papel de quem vê:**
   - **Assumir:** o responsável começa a correção;
   - **Pedir aprovação:** só aparece quando há correção pronta;
   - **Abrir chamado:** só aparece quando o ITSM está ligado;
   - **Entregar com prova:** o responsável anexa a prova ou deixa o produto refazer a checagem;
   - **Aceitar como exceção:** vira o fluxo "Renovar" com motivo, validade e compensatório;
   - **Marcar como falso positivo:** pede motivo e vai ao verificador;
   - **Fechar:** só aparece para o verificador, e nunca para quem entregou.

**Fluxo 3: aprovar com o risco na frente.**
1. O aprovador recebe o item no sino, no My Inbox (com o mesmo texto) e no resumo.
2. A tela de aprovação, que é a nossa, aberta também pelo My Inbox, mostra em cima **o risco de aprovar e o de não aprovar**. Por exemplo: "Tirar as 14 funções: a IA não usa nenhuma há 90 dias; nenhuma chamada nos últimos 90 dias teria sido barrada. Não tirar: a IA continua podendo ler o cadastro de clientes com CPF."
3. Embaixo ficam a mudança exata (antes → depois), quem pediu, a origem e, para o acesso, "pode contra fez" e o resultado da simulação no histórico.
4. Os botões são **Aprovar** e **Rejeitar**. O comentário é obrigatório na rejeição. Se o aprovador for o próprio pedinte ou o responsável pela correção, os botões não aparecem e a tela diz por quê.
5. Depois da aprovação (ou da segunda, na ação de risco alto), o executor roda em segundo plano. A pendência mostra "Executando" e depois "Executada", com a foto do depois e o link do documento de modificação, ou "Falhou" e "Mudou desde a aprovação", com o motivo.
6. A pendência vai para "Aguardando verificação". O produto refaz a checagem. Se o achado não volta mais, a pendência fecha como "corrigida", com a prova, ou espera o verificador humano, conforme a configuração do tipo.

**Fluxo 4: a campanha de revisão (por exemplo, a revisão semestral das IAs).**
1. O administrador cria a campanha: o escopo (todas as IAs conectadas, ou só os terceiros), a janela de uso (90 dias), o coordenador e o prazo (por exemplo, 15 dias). O produto gera um item por acesso (cada IA com cada ferramenta e cada papel do usuário técnico dela) e acha o revisor de cada item (o dono da IA, na `ZAIG_DONO`).
2. Ao abrir a campanha, cada revisor recebe **uma** pendência "Revisar: 3 IAs, 41 acessos", e não 41 pendências.
3. A tela de revisão mostra uma IA por vez. Cada acesso aparece numa linha com o uso real ("usou 312 vezes", "nunca usou") e com a sugestão do produto ("remover: nunca usado"). Os botões por linha são manter, remover, encurtar a validade e "não é meu". Há ações em massa ("aceitar todas as sugestões"), sempre com a lista à vista.
4. O revisor envia. As decisões "remover" e "encurtar" viram **uma correção pronta por IA**, já aprovada pelo próprio ato da revisão (o revisor é o dono). A ação de risco alto ainda passa pelo segundo aprovador. A correção é executada no fechamento da campanha, ou logo, conforme a configuração. "Não é meu" volta ao coordenador, que reatribui.
5. O coordenador vê o progresso (por revisor, por IA, a porcentagem) e o botão "lembrar" para os atrasados. O lembrete entra no resumo do revisor, sem e-mail avulso.
6. Sem resposta no prazo, o item escalona como qualquer pendência. A suspensão automática da IA não revisada é uma opção que o cliente liga, nunca a regra de fábrica (seção 7).
7. No fechamento, o relatório da campanha (quem revisou o quê, as decisões, o que foi executado, com a prova) vai ao Cofre de Evidências.

**Fluxo 5: renovar a exceção, com a prova do compensatório.**
1. Trinta dias antes do fim da validade, o job `ZAIG_VENCER_EXC` cria a pendência "Renovar" para o dono da exceção. Ela entra no resumo e, nos sete dias finais, aparece em destaque.
2. A tela mostra a exceção (a regra, o sujeito, o motivo original) e quantas vezes ela foi usada no período ("a IA X passou 1.240 vezes por esta exceção").
3. Mostra também **a prova do controle compensatório**. Por exemplo, "a conferência semanal do relatório Z rodou 12 de 13 semanas", lida do SAP (o log do job, a execução do relatório, ou uma atestação do dono com anexo).
4. Os botões são: **Renovar** (nova validade, no máximo a da política); **Renovar com mudança** (um escopo menor); e **Deixar vencer** (a exceção expira e a regra volta a valer, com o aviso a quem usa a exceção).
5. Sem prova do compensatório, o botão "Renovar" pede um segundo aprovador, e a exceção fica marcada "sem prova". O controle cai para "em risco" na Torre de Controle.
6. Sem resposta até o fim da validade, a exceção vence sozinha. É o padrão seguro: a exceção que vence volta a proteger. Antes disso, um aviso na hora vai ao dono e ao administrador.

**Fluxo 6: o escalonamento.**
1. O job diário `ZAIG_ESCALONAR` lê as pendências vencidas e sobe o nível conforme os dias de atraso e a gravidade.
2. Quem entra no nível novo recebe a pendência na visão "Do meu time" e no resumo, com a idade e o histórico.
3. O gestor pode reatribuir (fica na trilha), mudar o prazo uma vez com motivo (fica na trilha, e o painel conta as mudanças de prazo) ou cobrar (o lembrete entra no resumo do responsável).
4. Nada some. A pendência só sai da lista fechada com motivo.

### 6.4 O veredito de cada peça

| Peça | Possível no S/4 2023? | Como | Complexidade | Risco principal |
|---|---|---|---|---|
| Pendência com dono, prazo e passo | Sim | RAP BO + app | Média | O passo bem escrito por tipo de regra |
| Quem corrige não fecha; quem pede não aprova | Sim | Validação no RAP BO | Baixa | — |
| Minhas pendências / Do meu time | Sim | Filtro por usuário e pela `ZAIG_DONO` | Baixa | O gestor vir de uma tabela mantida à mão |
| Correção pronta: tirar ferramenta da IA, expirar exceção | Sim | Mudança na nossa tabela, com foto de antes | Baixa | — |
| Correção pronta: tirar papel, encurtar validade, bloquear | Sim | BAPIs de usuário, no `ZAIG_EXEC`, com a foto e a conferência | Média | O IdM, o GRC ou a CUA do cliente; a `ASSIGN` que substitui tudo |
| Correção pronta: desativar ICF | Parcial | Recomendar e guiar; executar só com uma API confirmada | Alta | Derrubar uma integração em uso |
| Aprovação com o risco na frente | Sim | Tela nossa, também aberta pelo My Inbox | Média | — |
| Aprovação no My Inbox | Sim | Workflow clássico genérico + `/IWWRK/WF_STEP` | Média | A determinação de agente; o item órfão quando se aprova pelo app |
| Aprovação no Task Center e no Mobile Start | Sim, se o cliente tiver BTP | Vem do My Inbox | Baixa para nós | Custo por tarefa e o IAS do cliente |
| Níveis configuráveis no Manage Workflows | Sim | Cenário flexível ZAIG | Alta | Os prazos e o escalonamento que variam por release |
| Campanha de revisão | Sim | Objetos próprios + correção em lote | Média | O volume de itens no primeiro ciclo |
| Renovar com prova do compensatório | Sim | Job de vencimento + leitura da prova | Baixa a média | Definir o que é "prova" por tipo de compensatório |
| Escalonamento | Sim | Job nosso | Baixa | — |
| Resumo diário | Sim | Job + `CL_BCS` | Baixa | A SCOT do cliente configurada |
| Aviso no sino | Sim | Provedor de notificação | Baixa a média | Não permitido no ABAP Cloud |
| Chamado no ServiceNow ou no Jira | Sim | SM59 + OAuth, puxando o estado | Média | A liberação da rede e a credencial do cliente |
| Situation Handling | Possível, não recomendado | — | Alta | — |

---

## 7. As perguntas para o dono

1. **Quem provisiona os acessos no cliente-alvo?** Se for o GRC Access Control, o IAG ou um IdM, a nossa correção pronta de papel vira um pedido nesse sistema ou um chamado, e não uma BAPI. O produto executa direto só o que é dele (as ferramentas na porta, as exceções). Pode ser assim no piloto?
2. **O usuário técnico executor (`ZAIG_EXEC`) com autorização de administração de usuário restrita a grupos é aceitável para o cliente?** A alternativa é o produto nunca executar no cadastro de usuário e sempre gerar o pedido ou o chamado.
3. **O My Inbox entra no piloto ou na onda seguinte?** O mínimo funciona só com o nosso app, o sino e o resumo. O My Inbox traz o Task Center e o Mobile Start de graça, mas acrescenta o workflow ao que se instala e se testa.
4. **A verificação automática pode fechar sozinha alguns tipos** (por exemplo, "a ferramenta foi tirada e a checagem não acha mais")? Ou todo fechamento precisa de uma pessoa?
5. **Na campanha, a IA não revisada no prazo é suspensa?** O catálogo diz que sim. A recomendação é deixar como opção do cliente, ligada por campanha, porque suspender uma IA em produção é uma ação de risco que ninguém aprovou.
6. **Um ou dois aprovadores, e para quê?** A proposta: um para a ação de risco baixo e dois para a de risco alto (bloquear uma pessoa, tirar um papel de produção de uma pessoa, renovar sem prova).
7. **De onde vem o gestor?** De uma tabela do produto mantida pelo administrador, ou da estrutura de RH do cliente, quando ele tiver HCM no mesmo S/4?
8. **O resumo:** sai às 7h, todo dia útil, um por pessoa? Teams ou outro canal entram, ou só o e-mail no piloto?
9. **ITSM no piloto:** qual (ServiceNow ou Jira)? Só para as correções que a TI faz à mão?
10. **Os SLAs por gravidade:** a proposta é crítica em 2 dias, alta em 7, média em 30 e baixa em 90, contados da detecção. O cliente pode mudar, e a mudança vale só para as pendências novas, como na Vanta.
11. **Desfazer:** a janela de 30 dias e o desfazer passando por um aprovador está bem?
12. **O dono da IA no negócio tem sempre usuário SAP com launchpad?** Se não tiver, a aprovação dele precisa de outro canal (o e-mail com link para uma página de decisão), o que muda o desenho de segurança.

---

## Lacunas da pesquisa

- As páginas do SAP Community (community.sap.com e blogs.sap.com) recusaram a leitura direta (HTTP 403). O que vem delas foi tirado dos trechos da busca e está marcado assim. Antes de construir, abrir no navegador os blogs do cenário flexível sob medida e do provedor de notificação.
- Várias KBAs só mostraram o título ou o resumo. O conteúdo exige o S-user.
- Não achamos uma API ABAP liberada para desativar um serviço ICF, nem a confirmação de que a mudança no ICF deixa rastro auditável. A desativação fica como "recomendar" até a confirmação.
- Não confirmamos os IDs exatos dos eventos do Security Audit Log para bloqueio e mudança de autorização. O orçamento de busca acabou antes. Conferir na SM19 ou na RSAU_CONFIG do S/4 de teste.
- Não confirmamos se o RAP do S/4 2023 já tem o framework de processamento em segundo plano (bgPF) liberado no on-premise para a execução da correção. A alternativa segura é um job clássico.
- Faltou a documentação da Optro sobre a validação do achado. Só achamos material de marketing e de terceiros.
- Nenhuma fonte trouxe números de quantos itens de workflow ou de e-mails o usuário do GRC recebe por dia. A queixa do excesso está documentada, mas sem medida.

---

## Histórico

| Versão | Data | O que mudou |
|---|---|---|
| 1.0 | 25/11/2026 | Primeira versão: a pesquisa das sete perguntas e o desenho |
