# O Raio-X separa usuário de pessoa, usuário técnico e usuário da SAP

Data: 18/11/2026 · Quem decidiu: o usuário

## Decisão

O relatório e o app separam os achados pelo tipo do usuário (USR02-USTYP): pessoa (diálogo), técnico (sistema, comunicação, serviço, referência) e usuário entregue pela SAP (SAP*, DDIC, SAP_WFRT, SAP_SYSTEM, TMSADM, EARLYWATCH, BGRRFDEST). Os da SAP saem da lista principal e ficam numa aba própria.

> vamos separar então no relatorio user de sistema e user de pessoas.. e o que for user da SAP, entendo que nem faz sentido

## Por quê

O SAP_WFRT e o SAP_SYSTEM enchiam o topo da lista com milhares de falhas de logon que são configuração quebrada, não ataque. O usuário técnico continua visível porque é o caminho mais provável de uma IA ou MCP entrar.
