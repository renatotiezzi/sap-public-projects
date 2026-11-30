# Os agentes do produto, no S/4 de teste

Entregável: A013

O motor dos agentes e o Investigador, construídos em 24/11/2026 no S/4 de teste (pacote `ZAIG`, ordem `S4HK914348`; a porta, o controle de acesso, o serviço e o app seguem na ordem da Central, `S4HK914283`). O desenho está em [AGENTES.md](../../docs/AGENTES.md).

| Peça | Objeto | Estado em 24/11/2026 |
|---|---|---|
| O cadastro, a fila, as execuções, os passos, os relatórios, a conta de IA | tabelas `ZAIG_AG_CAD`, `ZAIG_AG_FILA`, `ZAIG_AG_EXEC`, `ZAIG_AG_PASSO`, `ZAIG_AG_RELAT`, `ZAIG_AG_CHAVE` | ativas |
| A conversa com uma IA, sem saber qual | interface `ZIF_AIG_IA` | ativa |
| O adaptador da Anthropic | `ZCL_AIG_IA_ANTHROPIC` | ativo; o certificado entrou; falta a chave |
| O adaptador do Generative AI Hub da SAP | `ZCL_AIG_IA_SAPHUB` | ativo; não provado (falta um AI Core extended) |
| O que cada agente diz ao motor | interface `ZIF_AIG_AGENTE` | ativa |
| O motor | `ZCL_AIG_AG_MOTOR` e o job `ZAIG_AG_MOTOR` (de 5 em 5 minutos) | ativo e agendado |
| O Investigador | `ZCL_AIG_AG_INVESTIGADOR`, o perfil `INVESTIGADOR` e o agente `INVESTIGADOR` na Central | ativo; 47 casos na fila, esperando a conta |
| A conta de IA | programa `ZAIG_AG_CONTA` (o cliente digita a chave; ela nunca é mostrada) | ativo; conta não cadastrada |
| A porta aceita o agente interno | `ZCL_AIG_PORTA=>processar( iv_agente_id )` (o agente tem de ser do usuário logado) | ativa; 11 testes da porta passam |
| O monitor (dado) | views `ZC_AIG_AG_CAD`, `ZC_AIG_AG_RELAT`, `ZC_AIG_AG_EXEC`, `ZC_AIG_AG_PASSO`, `ZC_AIG_AG_FILA`; o serviço `ZUI_AIG_CENTRAL` com 5 entidades novas; o controle de acesso `ZAIG_CENTRAL` | ativos; o `$metadata` mostra as 5 entidades |
| O monitor (tela) | as abas Agentes do produto, Relatórios, Estranhos, Execuções e Fila no app `ZAIG_CENTRAL` (manifest 1.1.0) | **não publicado**: o deploy na ordem errada foi recusado e o Speed Up segura um novo envio (o resultado ficou "inconclusivo") |
| A instalação | `ZCL_AIG_AG_INSTALAR` (roda de novo sem estragar) | rodou |
| As provas | `ZCL_AIG_AG_PROVA_HTTP` (o S/4 alcança a IA); `ZCL_AIG_AG_PROVA` (o motor sem gastar IA) | 7 de 7; o HTTPS falha no certificado |
| O Atacante de prova (a base fixa, sem IA) | `ZCL_AIG_AG_ATACANTE` (F9 no Eclipse) e o programa `ZAIG_AG_ATACANTE` (`P_MODO` = DIA, DEPOIS ou NOITE); as IAs de prova `PROVA-DENTRO`, `PROVA-CURIOSA`, `PROVA-FORA-SIST` e `PROVA-NOTURNA` e as políticas `PROVA-VOLUME` e `PROVA-EXPEDIENTE` (criadas só quando faltam); o job `ZAIG_ATACANTE_NOITE` (06:00) | 25/11/2026: 24 tentativas pela porta (`ZCL_AIG_PORTA=>processar`), todas como esperado; a rodada de conferência depois da mudança de regra, 3 de 3. O agente "Atacante de prova" da Central (a variação inventada por IA) segue em construção: precisa da chave da Anthropic. O roteiro está em `docs/ROTEIRO_DEMO.md` |

## Os endereços no S/4 de teste (mandante 250)

| O quê | Endereço |
|---|---|
| O launchpad | https://ndc-s4hana.opus-idc.com.br:8100/sap/bc/ui2/flp?sap-client=250 |
| O Monitor MCP (app) | https://ndc-s4hana.opus-idc.com.br:8100/sap/bc/ui2/flp?sap-client=250#AigMonitor-analyze |
| A Central de Agentes (app; as abas dos agentes entram quando o deploy passar) | https://ndc-s4hana.opus-idc.com.br:8100/sap/bc/ui2/flp?sap-client=250#AigCentralAgentes-manage |
| Os relatórios dos agentes (o dado, em JSON, até a aba entrar) | https://ndc-s4hana.opus-idc.com.br:8100/sap/opu/odata4/sap/zui_aig_central_o4/srvd/sap/zui_aig_central/0001/Relatorios?sap-client=250&$orderby=Criado%20desc |
| Os agentes do produto (JSON) | https://ndc-s4hana.opus-idc.com.br:8100/sap/opu/odata4/sap/zui_aig_central_o4/srvd/sap/zui_aig_central/0001/AgentesDoProduto?sap-client=250 |
| As execuções (JSON) | https://ndc-s4hana.opus-idc.com.br:8100/sap/opu/odata4/sap/zui_aig_central_o4/srvd/sap/zui_aig_central/0001/Execucoes?sap-client=250&$orderby=Inicio%20desc |
| A fila (JSON) | https://ndc-s4hana.opus-idc.com.br:8100/sap/opu/odata4/sap/zui_aig_central_o4/srvd/sap/zui_aig_central/0001/Fila?sap-client=250 |
| Os relatórios na SE16 | https://ndc-s4hana.opus-idc.com.br:8100/sap/bc/gui/sap/its/webgui?~transaction=*SE16%20DATABROWSE-TABLENAME=ZAIG_AG_RELAT&sap-client=250 |
| A conta de IA (a chave) | https://ndc-s4hana.opus-idc.com.br:8100/sap/bc/gui/sap/its/webgui?~transaction=*SA38%20RS38M-PROGRAMM=ZAIG_AG_CONTA&sap-client=250 |
| Rodar o motor agora | https://ndc-s4hana.opus-idc.com.br:8100/sap/bc/gui/sap/its/webgui?~transaction=*SA38%20RS38M-PROGRAMM=ZAIG_AG_MOTOR&sap-client=250 |
| O job do motor (SM37) | https://ndc-s4hana.opus-idc.com.br:8100/sap/bc/gui/sap/its/webgui?~transaction=*SM37%20BTCH2170-JOBNAME=ZAIG_AG_MOTOR;BTCH2170-USERNAME=*&sap-client=250 |
| A porta MCP (para a IA de fora) | https://ndc-s4hana.opus-idc.com.br:8100/sap/bc/zaig/mcp?sap-client=250 |

## A prova de 24/11/2026 (`ZCL_AIG_AG_PROVA`, 7 de 7)

- [x] 24/11/2026, IA, `ZCL_AIG_AG_PROVA`: o gatilho pôs 47 casos de gravidade alta ou crítica na fila; na segunda rodada, 0 (não repete).
- [x] Sem a conta de IA, a fila espera e nada sai do SAP.
- [x] A porta entrega ao INVESTIGADOR só as ferramentas do perfil dele (ler e descrever tabela; ler código não).
- [x] Ele lê os achados do Monitor MCP (`ZAIG_RX_ACHADO`; até 25/11, `ZRIEVO_ACHADO`).
- [x] A senha da `USR02` sai mascarada (`PWDSALTEDHASH`).
- [x] A `KNA1`, fora do perfil, é barrada.
- [x] As 4 chamadas ficaram no registro da porta (`ZAIG_CHAMADA`), com o agente INVESTIGADOR.

## O que falta para o primeiro parecer de verdade

- [x] 24/11/2026, IA com o OK do Renato ("Pode importar"), `ZCL_AIG_AG_CERTIFICADO`: o certificado raiz "GTS Root R4" (Google Trust Services, SHA-256 `34:9D:FA:…:1B:3C:7D`, o mesmo publicado em pki.goog) entrou no PSE "SSL client Anônimo" da STRUST (eram 40 certificados), distribuído, e o ICM recarregou. Prova: `ZCL_AIG_AG_PROVA_HTTP` agora recebe da Anthropic o HTTP 401 "x-api-key header is required" (o TLS passa; só falta a chave). O PSE "SSL client Padrão" não foi mexido.
- [ ] A chave da Anthropic, digitada pelo Renato no programa `ZAIG_AG_CONTA` (SE38).
- [ ] Publicar a tela do monitor: liberar o resultado inconclusivo do deploy no Speed Up e publicar na ordem `S4HK914283`.
- [ ] O motor rodar com o usuário técnico do produto, não com o usuário de uma pessoa.
- [ ] Os botões no monitor: "investigar agora" e "concordo/discordo".
