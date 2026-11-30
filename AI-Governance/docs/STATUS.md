# O status do projeto

Versão 1.6 · 25/11/2026

Layout: status

O projeto está na Prepare, com o calendário do [mapa do produto](ROADMAP.md): tudo pronto até 31/12/2026 e o piloto em janeiro. A [auditoria de produto](AUDITORIA_DE_PRODUTO.md) de 25/11 deu **nota 4 de 10**: no S/4 de teste rodam os quatro apps, as regras num catálogo só, a porta e o Raio-X, mas o produto ainda não se protege por inteiro nem se estende, e o uso real é zero (as 438 chamadas são de IAs de prova); nenhum item passou ainda pelo portão de qualidade do [plano](PLANO.md) (a instalação limpa num sistema novo), por isso nenhum está marcado em DEV.

<!-- gerado pelo plano: início (node Sap-Speed-Up/tools/plano.js status --gravar) -->
## Onde cada entregável está

Fase **Prepare**, meta **DEV** verde; agora S2 · O produto pronto para entrar num cliente (24/11 a 30/11). Gerado de [PLANO.md](PLANO.md) e de plano/itens/: não edite aqui, edite o item.

- **0** na meta · **0** atrasados · **5** na sprint · **12** planejados, de 26
- Por ambiente: DEV 0 → QAS 0 → PRD 0

**As sprints**

| Sprint | Período | Quando | Entregue | Os itens |
|---|---|---|---|---|
| **S1** O Raio-X no ar | 10/11 a 23/11 | ✅ encerrada | 0 de 0 | — |
| **S2** O produto pronto para entrar num cliente | 24/11 a 30/11 | 🔵 em andamento | 0 de 5 | 🔵 A002 · 🔵 A004 · 🔵 A008 · 🔵 A014 · 🔵 A019 |
| **S3** Privacidade, onda 1 | 01/12 a 07/12 | ⚪ a seguir | 0 de 4 | ⚪ A005 · ⚪ A020 · ⚪ A021 · ⚪ A025 |
| **S4** Regras e Inventário, onda 1 | 08/12 a 14/12 | ⚪ a seguir | 0 de 3 | ⚪ A015 · ⚪ A017 · ⚪ A018 |
| **S5** Ocorrências, Pendências e o Painel, onda 1 | 15/12 a 21/12 | ⚪ a seguir | 0 de 3 | ⚪ A022 · ⚪ A024 · ⚪ A026 |
| **S6** A oferta e o ensaio | 22/12 a 28/12 | ⚪ a seguir | 0 de 1 | ⚪ A007 |
| **S7** O piloto | 05/01 a 01/02 | ⚪ a seguir | 0 de 1 | ⚪ A006 |

| Item | Sprint | DEV | QAS | PRD | Testes | Situação |
|---|---|---|---|---|---|---|
| **A002** O Raio-X: detecta IA, robôs e comportamento suspeito no S/4 | S2 | — | — | — | — | 🔵 na sprint |
| **A004** A Central de Agentes: o caminho da IA, com o servidor MCP gerado e o bloqueio | S2 | — | — | — | — | 🔵 na sprint |
| **A008** A fundação do produto: os nomes, o pacote, a instalação limpa e o usuário técnico | S2 | — | — | — | — | 🔵 na sprint |
| **A014** As regras: um catálogo só, por categoria de dado e por função | S2 | — | — | — | — | 🔵 na sprint |
| **A019** A segurança do próprio produto: mudar com outra autorização, a busca com a autorização do usuário, o CPF em qualquer formato e o registro sem perda silenciosa | S2 | — | — | — | — | 🔵 na sprint |
| **A005** A LGPD por artigo e o relógio do incidente | S3 | — | — | — | — | ⚪ planejado |
| **A020** O QAS tem gente de verdade? O dado pessoal real fora de PRD | S3 | — | — | — | — | ⚪ planejado |
| **A021** A privacidade ligada e cobrindo: o log de leitura, o log de auditoria e o ciclo de vida do dado por sistema | S3 | — | — | — | — | ⚪ planejado |
| **A025** O modelo dos oito objetos: identidade, controle, regra, risco, caso, pendência, exceção e evidência | S3 | — | — | — | — | ⚪ planejado |
| **A015** Os caminhos de cada agente e a política de API da SAP | S4 | — | — | — | — | ⚪ planejado |
| **A017** As regras de uso da IA | S4 | — | — | — | — | ⚪ planejado |
| **A018** Simular e observar antes de barrar, a nota de 0 a 100 e o desvio do acesso | S4 | — | — | — | — | ⚪ planejado |
| **A022** A produção aberta e a mudança fora do caminho | S5 | — | — | — | — | ⚪ planejado |
| **A024** Pendências: a caixa única de corrigir, aprovar, revisar e renovar | S5 | — | — | — | — | ⚪ planejado |
| **A026** Cyber Security: as notas de segurança da SAP cruzadas com o uso real, a exploração e a IA | S5 | — | — | — | — | ⚪ planejado |
| **A007** A marca e a oferta comercial | S6 | — | — | — | — | ⚪ planejado |
| **A006** O piloto num cliente | S7 | — | — | — | — | ⚪ planejado |
| **A001** O Portão de laboratório (sap-agent-guard): as camadas avançadas | — | — | — | — | — | ⚪ sem sprint |
| **A003** O Check-up: a configuração de segurança e os acessos críticos, em uma rodada | — | — | — | — | — | ⚪ sem sprint |
| **A009** Acessos: quem pode demais, os conflitos e o acesso nunca usado | — | — | — | — | — | ⚪ sem sprint |
| **A010** Mudanças: tudo o que sobe, cruzado com o chamado do ITSM por MCP | — | — | — | — | — | ⚪ sem sprint |
| **A011** Código Z: o código da casa que é perigoso, morto ou porta dos fundos | — | — | — | — | — | ⚪ sem sprint |
| **A012** Integrações: o CPI, os RFC e os certificados com dono | — | — | — | — | — | ⚪ sem sprint |
| **A013** Os agentes do produto: o motor, os seis agentes e os relatórios no monitor | — | — | — | — | — | ⚪ sem sprint |
| **A016** O código escrito por IA: o inventário, as regras P13 a P15 e o Revisor de código | — | — | — | — | — | ⚪ sem sprint |
| **A023** O que sai do SAP: os destinos para fora, a IA no exterior, os arquivos e o spool | — | — | — | — | — | ⚪ sem sprint |
<!-- gerado pelo plano: fim -->

## O que fazer agora

1. **A014, os testes da porta:** os 29 de 29 verdes no S/4 e as linhas R01 a R19 tiradas da `ZAIG_RG_EST` (quem age: a IA).
2. **A019, a segurança do próprio produto:** mudar regra com outra autorização, a busca com a autorização do usuário, o CPF em qualquer formato e o registro sem perda silenciosa (quem age: a IA).
3. **Semana de 01/12:** a Privacidade da onda 1 do [catálogo dos apps](CATALOGO_DOS_APPS.md): A020 (o QAS tem gente de verdade), começando pelos sinais lidos no S/4 da RIEVO, A021 (as proteções do SAP ligadas) e A005 (o relógio do incidente) (quem age: a IA).
4. **Do Renato:** a data das ondas 2 e 3 do catálogo; onde rodam os agentes, fora ou no ISLM (A013); o texto original da política de API da SAP de 2026 e um parecer jurídico (A015); o OK para apagar os objetos ZRIEVO (A008); a empresa dona do produto (A007).

## Histórico de versões

| Versão | Data | O que mudou |
|---|---|---|
| 1.0 | 10/11/2026 | O status inicial |
| 1.1 | 20/11/2026 | O plano regravado pela revisão 3: doze itens, sete sprints e o que fazer agora |
| 1.2 | 25/11/2026 | O plano regravado pelo mapa: dezoito itens (A014 a A018 novos: as regras, a cobertura, o código escrito por IA, as baratas e simular, observar, a nota e o desvio), as sprints de S2 a S7 pelo norte e as frentes clássicas sem sprint, para depois do piloto |
| 1.3 | 25/11/2026 | A auditoria de produto (nota 4 de 10) no plano: o A019 novo (a segurança do próprio produto), os testes verdes e o BAdI no A014, a instalação no A008 na semana de 01/12; a funcionalidade nova passa uma semana para a frente |
| 1.4 | 25/11/2026 | A auditoria versão 2: a instalação só com o papel do launchpad, a segurança do produto dentro das decisões, a pergunta de onde rodam os agentes |
| 1.5 | 25/11/2026 | O plano pelo mapa 6.0: os itens A020 a A023 das frentes do ambiente (o dado real fora de PRD, a privacidade ligada, a produção aberta, o que sai do SAP), A015, A017 e A005 refeitos como frentes, A018 para depois |
| 1.6 | 25/11/2026 | O plano pelo mapa 7.0: os sete apps do catálogo, a onda 1 nas sprints S2 a S5, o A024 novo (Pendências), o A018 de volta à onda 1, e A013, A016 e A023 sem sprint (onda 2) |
