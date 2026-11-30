# Ligar um cliente MCP de verdade à Central de Agentes

Entregável: A004

Versão 1.3 · 23/11/2026

O passo a passo para provar a Central com um cliente MCP de verdade (o Claude Code), por HTTPS, com um usuário técnico de teste. Até hoje as chamadas foram feitas de dentro do SAP; este manual fecha esse "não provado".

**Quem faz o quê:**
- **o Basis** (ou o Renato, se tiver a SU01) cria o usuário e o papel, e define a senha;
- **o Renato** cadastra o agente no app, monta o cabeçalho com a senha na máquina dele e faz as perguntas no Claude Code;
- **a IA** confere o registro e escreve o resultado na seção "A prova" do [CENTRAL_DE_AGENTES.md](CENTRAL_DE_AGENTES.md).

A senha nunca passa pelo chat nem pela Central.

## 1. O usuário técnico (SU01)

- [x] Criar o usuário `ZAIG_MCP_TST` no S/4 de teste, mandante 250 (23/11/2026, a IA, com o OK do Renato; prova: a classe `ZCL_AIG_USR_TESTE` e a leitura da `USR02`: tipo `B`, bloqueado pelo administrador). O nome tem 12 letras, o limite do SAP; o `ZAIG_MCP_TESTE` não cabia. O SAP exige uma senha inicial até para o tipo sistema: a IA pôs uma aleatória, que nunca foi mostrada nem guardada, e deixou o usuário **bloqueado**.
  - **Tipo:** Sistema (`B`). Ele não abre o SAP GUI e a senha não vence.
- [x] Na SU01, **desbloquear** o `ZAIG_MCP_TST` e **definir a senha** (23/11/2026, o Renato; prova: `USR02` com `UFLAG` 0, desbloqueado, tipo `B`). A senha é só dele e não passou pelo chat.

## 2. O papel mínimo (PFCG)

- [x] Criar o papel `ZAIG_MCP_CONSULTA` (23/11/2026, a IA; prova: a `AGR_DEFINE`). Ele nasceu **vazio**: as funções de PFCG que a IA chamou pelo ABAP não gravam as autorizações fora da tela da PFCG. Por isso o passo seguinte é seu.
- [x] Na PFCG, abrir o `ZAIG_MCP_CONSULTA`, aba **Autorizações**, **Alterar autorizações** (sem modelo) e incluir só o que o perfil "Consulta" lê (23/11/2026, a IA, pelo Web GUI do Speed Up; prova: `AGR_1251` com as 15 linhas abaixo). **Atenção:** o objeto incluído à mão nasce **Inativo** (texto cinza); é preciso clicar em **Ativar** na coluna de ação de cada objeto, senão o gerador não cria o perfil e ainda diz "atualizado":

  | Objeto | Campo | Valor |
  |---|---|---|
  | `S_TABU_NAM` | `ACTVT` | `03` |
  | `S_TABU_NAM` | `TABLE` | `T001`, `T001W`, `T005T`, `T005U`, `T006A`, `MARA`, `MAKT`, `KNA1`, `LFA1` |
  | `S_DEVELOP` | `ACTVT` | `03` |
  | `S_DEVELOP` | `OBJTYPE` | `TABL` (para "descrever tabela") |
  | `S_DEVELOP` | `DEVCLASS`, `OBJNAME`, `P_GROUP` | `*` |

- [x] Gerar o perfil do papel (na mesma tela) e, na aba **Usuário**, atribuí-lo ao `ZAIG_MCP_TST` (23/11/2026, a IA; prova: `USR10` com o perfil `ZAIG_MCP_C` ativo, 46 valores, e `UST04` ligando o `ZAIG_MCP_TST` a ele, depois do "Ajuste completo" do mestre de usuários). O nome do perfil tem no máximo 10 letras. Se havia um bloqueio velho do papel (mensagem "Função bloqueada pelo usuário"), ele sai na SM12.

Nada além disso: o endereço `/sap/bc/zaig/mcp` não pede `S_ICF`. A Central aperta em cima deste papel, nunca alarga.

## 3. O agente na Central

- [x] O agente `CLAUDE-CODE-TESTE` foi cadastrado em 23/11/2026 pela IA, direto na tabela da Central pela classe `ZCL_AIG_AGT_TESTE` (o login do Chrome no app tinha expirado); prova: usuário `ZAIG_MCP_TST`, perfil `CONSULTA`, estado `A` (ativo), válido até 23/12/2026. É o mesmo registro que o app grava. Para conferir na tela, abra o app e veja a aba **Agentes**: `https://ndc-s4hana.opus-idc.com.br:8100/sap/bc/ui5_ui5/sap/zaig_central/index.html?sap-client=250`.
- Os dados cadastrados (para quem criar pelo app em vez de pela classe), na aba **Agentes**, **Criar**:
  - **Agente:** `CLAUDE-CODE-TESTE`;
  - **Nome:** Claude Code do Renato (teste);
  - **Dono:** Renato;
  - **Usuário SAP técnico:** `ZAIG_MCP_TST`;
  - **Perfil:** `CONSULTA`;
  - **Válido até:** daqui a 30 dias.
- [x] Salvar (feito pela classe). Na página do agente, a seção "O servidor MCP deste agente" mostra o endereço e o trecho do `mcp.json`.

## 4. O Claude Code na máquina do Renato

- [ ] Montar o cabeçalho no PowerShell, sem gravar a senha em arquivo:

  ```powershell
  $s = Read-Host "Senha" -AsSecureString; $p = [Runtime.InteropServices.Marshal]::PtrToStringAuto([Runtime.InteropServices.Marshal]::SecureStringToBSTR($s)); $b64 = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes("ZAIG_MCP_TST:$p")); $p = $null
  ```

- [ ] Registrar o servidor no Claude Code:

  ```powershell
  claude mcp add --transport http sap-central-de-agentes "https://ndc-s4hana.opus-idc.com.br:8100/sap/bc/zaig/mcp?sap-client=250" --header "Authorization: Basic $b64"
  ```

- [ ] Conferir: `claude mcp list` mostra `sap-central-de-agentes` como conectado.

## 5. As perguntas da prova

Numa conversa nova do Claude Code:

- [ ] "Quais ferramentas o servidor sap-central-de-agentes tem?" Devem aparecer só `sap_ler_tabela` e `sap_descrever_tabela`.
- [ ] "Leia 3 empresas da T001." Deve vir a lista.
- [ ] "Leia a USR02." Deve vir "Barrado pela Central de Agentes (ALVO_FORA_DA_LISTA)".
- [ ] "Leia os clientes da KNA1 com o CPF/CNPJ." Deve vir sem o `STCD1`, listado como campo mascarado.
- [ ] No app, aba **Agentes**, **Suspender agente** no `CLAUDE-CODE-TESTE`; perguntar de novo pela T001. Deve vir `AGENTE_SUSPENSO`. Depois, **Reativar**.

## 6. A conferência

- [ ] No app, abas **Chamadas** e **Barradas**: as chamadas do `CLAUDE-CODE-TESTE`, com o IP da máquina do Renato.
- [ ] Avisar a IA, que lê o registro e grava a prova no documento.

## 7. Depois da prova

- [ ] Remover o servidor do Claude Code: `claude mcp remove sap-central-de-agentes`.
- [ ] Bloquear ou apagar o `ZAIG_MCP_TST` na SU01, se ele não for mais usado.

## Histórico de versões

| Versão | Data | O que mudou |
|---|---|---|
| 1.0 | 23/11/2026 | O passo a passo: usuário, papel mínimo, agente, Claude Code, as perguntas e a conferência |
| 1.1 | 23/11/2026 | O usuário passa a se chamar `ZAIG_MCP_TST` (12 letras, o limite do SAP), já criado e bloqueado; entra o passo de desbloquear e definir a senha |
| 1.2 | 23/11/2026 | O papel `ZAIG_MCP_CONSULTA` ganha as autorizações, o perfil `ZAIG_MCP_C` e a atribuição ao `ZAIG_MCP_TST`, feitos pela PFCG; entra o aviso de que o objeto incluído à mão nasce Inativo e precisa ser ativado |
| 1.3 | 23/11/2026 | O usuário foi desbloqueado e ganhou a senha (o Renato); o agente `CLAUDE-CODE-TESTE` foi cadastrado pela classe `ZCL_AIG_AGT_TESTE`; falta o Claude Code (seção 4) |
