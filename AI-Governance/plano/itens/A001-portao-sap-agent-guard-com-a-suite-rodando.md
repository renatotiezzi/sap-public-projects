---
id: A001
titulo: O Portão de laboratório (sap-agent-guard): as camadas avançadas
grupo: Portão
responsavel: Renato Tiezzi
sprint: 
andamento: 12/11/2026 · o coração no guard, só para o MCP homologado (TPM provado), com a malha (duas travas, estado compartilhado, atacante independente: 0 furos); 187 testes passam; a demo prova 20 de 22 cenas e 2 limites; falta o adaptador OData V2 contra um SAP de verdade
dev: 
qas: 
prd: 
testes: []
---
# A001 — O Portão de laboratório (sap-agent-guard): as camadas avançadas

## O que é

O gateway (PEP) de referência que veio do mcp-custodia, em [tecnico/sap-agent-guard](../../tecnico/sap-agent-guard/README.md): instalar o Python 3.11+, rodar a suíte (o README fala em 73 testes, o da pasta em 30) e registrar o número real. Depois, testar o adaptador OData V2, que está escrito e nunca rodou.

## Como está

- **20/11/2026, o papel dele mudou:** o produto para o cliente é a Central de Agentes (A004), em ABAP, dentro do SAP. Este Portão em Python fica como o laboratório da aprovação humana presa à operação e da identidade do agente, que entram na Central quando um cliente pedir.
- **10/11/2026, a suíte:** Python 3.12.10 instalado (winget, escopo do usuário), dependências do `requirements.txt` num ambiente virtual fora do repositório; `python -m pytest -q` em `tecnico/sap-agent-guard`: **73 passam**, 0 falham, em 7,4 s. O README dizia 30; corrigido para 73.
- **11/11/2026, a demo do crivo:** [o relatório](../../docs/evidencias/2026-11-11-demo-do-crivo.md), gerado por `tecnico/demo-crivo/demo.py`: o atacante contra o Portão 0.2 (o protocolo, a identidade, o aceite da pessoa, a extensão, o orçamento, a custódia, os proibidos), a Ronda e o Raio-X; **20 cenas provadas, 2 limites provados** (o que sai de casa não se vê; registro desligado deixa o crivo cego). Corrigidos no `gateway.py` os defeitos da revisão 2: o `top` negativo, a cadeia de auditoria no reinício e a âncora assinada contra a edição da última linha e o corte do fim; 3 testes novos, **76 passam**. O Portão 0.2 mora na demo: levar o coração para dentro do `sap-agent-guard` é o próximo passo.
- **11/11/2026, o coração no guard:** o Portão foi para `guard/portao.py`, e a demo passou a usá-lo. A política fechou a leitura sem agente (`no_actor_allowed_actions: []`). O orçamento passou a ser conferido e reservado no mesmo passo (as chamadas em paralelo não passam do teto). Testes novos: 41 do coração (`test_portao.py`) e 11 de estresse (`test_estresse.py`: concorrência, lixo nos argumentos, tokens adulterados, replay da aprovação, volume, o robô no meio de 500 pessoas, 600 pedidos HTTP de seis tipos ao mesmo tempo); **128 passam**, estáveis em três rodadas. O estresse achou um furo, corrigido no mesmo dia: `top="1e9"` furava o teto do nível mínimo.
- **11/11/2026, o Portão ligado ao MCP:** o `mcp_server.py` fala com o Portão (`POST /mcp`), e não mais com o gateway direto; a rota direta (`/v1/{env}/tools/call`) fechou (410). O `serve.py` sobe o Portão na frente do QAS, com a página do aceite da pessoa (`/aceite`). O mesmo servidor faz o papel do Speed Up (`SAG_AGENT=speedup-desktop`), que declara a extensão e assina o atestado. 6 testes ponta a ponta novos; **134 passam**. [A prova pelo stdio](../../docs/evidencias/2026-11-11-portao-pelo-mcp.md). Não provado com o Claude Code de verdade: o que vem com o app estava sem login.
- **11/11/2026, o MCP homologado:** o Portão só entrega dado à chamada com a prova DPoP (RFC 9449) de uma chave criada no TPM e registrada pela TI (`guard/homologado.py`, `Portao(homologacao=...)`); o dono revoga o PC (`/dono/revogar-mcp`). O `mcp_server.py` assina a prova com `SAG_CHAVE=tpm`. 26 testes novos, **160 passam**. [A demo do atacante contra a defesa](../../docs/evidencias/2026-11-11-mcp-homologado.md), com o TPM de verdade: 11 ataques barrados, 1 limite. Achado: o TPM entrega o blob opaco da chave (só carrega no próprio chip). A TI (MDM) é simulada.
- **12/11/2026, a malha:** a decisão de que vale o protocolo, não importa o atacante. O Portão ganhou a conferência na saída (refaz as perguntas e esconde CPF e CNPJ em qualquer campo), o R5 antes do SAP, o aceite preso ao digest e o alerta de vazamento lento; a memória do protocolo foi para `guard/estado.py` (memória ou SQLite compartilhado). Provas: a trava quebrada, o atacante aleatório com modelo-sombra (120 mil passos, 0 violações), o estresse, os vários Portões e processos, e o [atacante independente](../../docs/evidencias/2026-11-12-atacante-independente.md) (2 furos no cluster, corrigidos: 0). **187 passam.** [O mapa](../../docs/MALHA.md).
- **Falta:** o adaptador OData V2 (`guard/sap_backend.py`) contra um SAP real, só leitura, num sistema com autorização; com ele, o DEV se marca.

## Quando

Desde 25/11/2026 fica para depois do piloto, sem sprint ([a lista de depois do mapa](../../docs/ROADMAP.md)).
