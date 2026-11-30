# Autorização, faixa do cliente e launchpad do AI Governance pelo SAP GUI

Versão 1.0 · 27/11/2026
Tipo: técnico
Entregável: A008

Para quem: a equipe do projeto (desenvolvimento e segurança). Sistema: S/4 da RIEVO (S4H), mandante 250, ordem S4HK914348 (tarefa S4HK914349), pacote ZAIG. Pelo SAP GUI for HTML.

O porquê: as telas do AI Governance conferiam só o `S_ADMI_FCD` (a administração da auditoria). O produto ganha a autorização própria, o objeto `ZAIG_GOV` com o campo `ZAIG_ACAO`, e três papéis modelo. Nenhum papel é atribuído a usuário neste manual.

## 1. O domínio ZAIG_ACAO

Entrega: A008

- [x] **1.1 Gravar e ativar o domínio ZAIG_ACAO** — Desenvolvimento, S4H/250, SE11. Feito em 27/11/2026 pelo Claude (com o OK do Renato); prova: DD07L com VER, CASO, PEND e CONF, e o log "DOMA ZAIG_ACAO foi ativado".
  **Fazer:** SE11, Domínio `ZAIG_ACAO`, Modificar. Descrição "AI Governance: acao de autorizacao"; Definição: CHAR, 4 posições. Interv.vals.: `VER` Ver as telas; `CASO` Investigar e decidir caso; `PEND` Tratar pendencia; `CONF` Configurar regras e IAs. Gravar e Ativar.
  **Esperado:** "ZAIG_ACAO gravado" e o domínio ativo.
  **Se não:** no SAP GUI for HTML a grade de valores fixos perde o que se digita na segunda linha; inserir cada valor com o botão "Inserir linha" e digitar sempre na primeira linha.
- [x] **1.2 Gravar e ativar o elemento de dados ZAIG_ACAO** — Desenvolvimento, S4H/250, SE11. Feito em 27/11/2026 pelo Claude; prova: "Objeto(s) ativado(s)".
  **Fazer:** SE11, Categoria de dados `ZAIG_ACAO`, Modificar. Domínio `ZAIG_ACAO`; denominações Acao / Acao AI Gov / Acao de autorizacao AI Governance / Acao de autorizacao. Gravar e Ativar.
  **Esperado:** o elemento de dados ativo, com o domínio ZAIG_ACAO.
  **Se não:** a ativação do domínio sozinho acusa "Elemento de dados ZAIG_ACAO inconsistente" enquanto ele está vazio; ativar depois de preencher.

## 2. O objeto de autorização ZAIG_GOV

Entrega: A008

- [x] **2.1 Criar a classe de objeto ZAIG** — Desenvolvimento, S4H/250, SU21. Feito em 27/11/2026 pelo Claude; prova: TOBC com ZAIG e E071 SUSC ZAIG na S4HK914349.
  **Fazer:** SU21, "Criar classe de objeto de autorização": classe `ZAIG`, descrição "AI Governance for SAP", pacote `ZAIG`. Gravar na ordem S4HK914348.
  **Esperado:** "O objeto foi gravado".
  **Se não:** conferir se a ordem é a S4HK914348.
- [x] **2.2 Completar o objeto ZAIG_GOV** — Desenvolvimento, S4H/250, SU21. Feito em 27/11/2026 pelo Claude; prova: TOBJ ZAIG_GOV com a classe ZAIG e o campo FIEL1 = ZAIG_ACAO.
  **Fazer:** SU21, objeto `ZAIG_GOV`, Exibir <-> Modificar. Classe `ZAIG`; campo de autorização `ZAIG_ACAO`. Gravar.
  **Esperado:** "O objeto foi gravado".
  **Se não:** o objeto já existia vazio (criado pelo ADT); só modificar, nunca criar de novo.
- [x] **2.3 Ligar o campo ZAIG_ACAO ao elemento de dados** — Desenvolvimento, S4H/250, SU21 (duplo clique no campo). Feito em 27/11/2026 pelo Claude; prova: AUTHX ZAIG_ACAO com ROLLNAME = ZAIG_ACAO.
  **Fazer:** no objeto, duplo clique em `ZAIG_ACAO`, Exibir <-> Modificar, Elemento de dados `ZAIG_ACAO`. Gravar.
  **Esperado:** "O campo de autorização ZAIG_ACAO foi gravado", com o domínio ZAIG_ACAO e o comprimento 4.
  **Se não:** ativar antes o elemento de dados (passo 1.2).

## 3. Os três papéis modelo

Entrega: A008

- [x] **3.1 Copiar o papel ZAIG_GOVERNANCA para os três papéis modelo** — Segurança, S4H/250, PFCG. Feito em 27/11/2026 pelo Claude; prova: AGR_DEFINE com os três, AGR_BUFFI com o catálogo e o espaço ZAIG_GOVERNANCA em cada um, AGR_USERS vazia para os três.
  **Fazer:** PFCG, Função `ZAIG_GOVERNANCA`, "Copiar função" para `ZAIG_GOV_OLHA`, `ZAIG_GOV_INVESTIGA` e `ZAIG_GOV_CONFIGURA`, por "Copiar seletivam.", com as atribuições do RH e as de usuário desmarcadas.
  **Esperado:** "Função copiada", e o menu com o catálogo e o espaço do launchpad.
  **Se não:** nunca "Copiar tudo": ele levaria o usuário do papel de origem.
- [x] **3.2 Pôr o ZAIG_GOV em cada papel e gerar o perfil** — Segurança, S4H/250, PFCG, aba Autorizações. Feito em 27/11/2026 pelo Claude; prova: AGR_1251 (OLHA: VER; INVESTIGA: VER, CASO, PEND; CONFIGURA: VER, CONF) e AGR_1016 com os perfis T-SH383171, T-SH383172 e T-SH383173.
  **Fazer:** descrição (Governanca de IA: quem olha (VER) / quem investiga (VER CASO PEND) / quem configura (VER CONF)); Modificar dados de autorização, sem modelo; "Manualmente": objeto `ZAIG_GOV`; no campo ZAIG_ACAO, marcar os valores do papel; Gerar.
  **Esperado:** "Perfil(s) atualizado(s)" e o semáforo verde.
  **Se não:** o objeto não aparece se a SU21 (seção 2) não foi gravada.
- [x] **3.3 Pôr os três papéis na ordem de customizing** — Segurança, S4H/250, PFCG, "Transportar função". Feito em 27/11/2026 pelo Claude; prova: E071 ACGR dos três na S4HK914380 (tarefa da S4HK914379, criada aqui: "AI Governance: papeis modelo e launchpad (A008)").
  **Fazer:** para cada papel, Função, "Transportar função", Executar, e a ordem S4HK914379.
  **Esperado:** a lista com o papel e o texto dele.
  **Se não:** papel vai em ordem de customizing, não na de workbench.
- [ ] **3.4 Atribuir os papéis às pessoas** — Segurança, S4H/250, PFCG ou SU01. **Não feito, por decisão do Renato** (nenhum papel a usuário sem o OK dele).
  **Fazer:** quando ele decidir, atribuir o papel de cada pessoa e, ao fim, tirar o S_ADMI_FCD da ZCL_AIG_GOV.
  **Esperado:** a pessoa vê só o que o papel dá.
  **Se não:** a rota responde 403 com o papel que falta.
- [x] **3.5 As rotas conferem o ZAIG_GOV, e o S_ADMI_FCD fica como transição** — Desenvolvimento, S4H/250, ADT. Feito em 27/11/2026 pelo Claude; prova: a ZCL_AIG_GOV ativa e as rotas (ZCL_AIG_GR_API, RG_API, MON_API, INV_HTTP, GR_HTTP, MON_HTTP, RG_HTTP) ativas na S4HK914348; a ZCL_AIG_TESTE_AUTORIZ com 6 testes verdes (a transição) e 3 pulados (ver o "Se não").
  **Fazer:** `zcl_aig_gov=>pode( 'VER' | 'CASO' | 'PEND' | 'CONF' )`; ver pede VER, mudar pede CONF, investigar pede CASO.
  **Esperado:** quem tem o S_ADMI_FCD de hoje continua vendo; quem tem só o papel novo passa também.
  **Se não:** os 3 testes do ZAIG_GOV ficam "ignorados por pré-requisito": o duble do ABAP Unit só restringe o que o usuário que roda já tem, e o RXTIEZZI ainda não tem o ZAIG_GOV (nem papel novo, nem o SAP_ALL gerado de novo). Passam quando ele tiver.

## 4. A faixa do cliente na TRESC

Entrega: A008

- [x] **4.1 Reservar a faixa do cliente na TRESC** — Desenvolvimento, S4H/250, SM30 TRESC (leva ao RDDKOR54). Feito em 27/11/2026 pelo Claude; prova: TRESC com ZAIG_FUNCAO-FUNCAO_ID Z* e ZAIG_CATEG-CATEGORIA_ID Z*, e a E071K das duas na S4HK914349.
  **Fazer:** SM30, tabela `TRESC`, Atual.; avançar os dois avisos; no RDDKOR54, a tabela, marcar "Atualização do conjunto nomes", Executar; selecionar o campo, "Criar reservas", `Z*`, Gravar na ordem S4HK914348. Repetir para a outra tabela.
  **Esperado:** a reserva em "Reservas existentes", com o RXTIEZZI e a data.
  **Se não:** a SM30 avisa "Não efetuar modificações (dados da SAP)" e "só para correções preliminares": são os avisos padrão da TRESC; para tabela Z de classe E, a reserva é esta.

## 5. O launchpad standard

Entrega: A008

- [x] **5.1 Os papéis apontam para o catálogo e o espaço standard** — Segurança, S4H/250, PFCG. Feito em 27/11/2026 pelo Claude; prova: AGR_BUFFI dos três papéis com `X-SAP-UI2-CATALOGPAGE:ZAIG_GOVERNANCA` e o espaço `ZAIG_GOVERNANCA`.
  **Fazer:** vem da cópia do ZAIG_GOVERNANCA (passo 3.1).
  **Esperado:** quem recebe o papel vê o espaço "Governança de IA" com as telas.
  **Se não:** conferir a aba Menu do papel.
- [ ] **5.2 Pôr o espaço, a página e o catálogo numa ordem pelos apps standard** — Basis ou desenvolvimento, launchpad do S4H/250. **Parado: precisa do login do Renato no launchpad** (https://ndc-s4hana.opus-idc.com.br:8100/sap/bc/ui2/flp?sap-client=250).
  **Fazer:** "Manage Launchpad Spaces" e "Manage Launchpad Pages": o espaço e a página ZAIG_GOVERNANCA, Transportar, ordem S4HK914379; no FLP Designer (/UI2/FLPD_CUST), o catálogo ZAIG_GOVERNANCA, Transportar, a mesma ordem. Daqui em diante, mudança de tile, página ou espaço só por esses apps; as classes de console (ZCL_AIG_FLP_*) não rodam mais.
  **Esperado:** o espaço, a página e o catálogo na S4HK914379.
  **Se não:** hoje nada do launchpad está em ordem (E071 e E071K sem ZAIG_GOVERNANCA).

## Histórico de versões

| Versão | Data | O que mudou |
|---|---|---|
| 1.0 | 27/11/2026 | A primeira versão. |
