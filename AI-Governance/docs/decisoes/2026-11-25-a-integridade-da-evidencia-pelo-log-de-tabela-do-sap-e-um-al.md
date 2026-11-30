# A integridade da evidência pelo log de tabela do SAP e um alerta do Raio-X

> **Substituída em 25/11/2026** pela [decisão gravada pelo mapa](2026-11-25-o-registro-do-produto-e-protegido-pelo-log-de-tabela-do-sap.md), mais completa: o alerta do Raio-X vale também para quem limpa o log de tabela ou desliga a gravação de mudanças.

Data: 25/11/2026 · Quem decidiu: o usuário

## Decisão

A integridade da evidência e do registro do produto usa o log de alteração de tabela do próprio SAP (o registro de mudanças da tabela, ligado nas tabelas do registro e da evidência), com uma regra do Raio-X que alerta quem alterar ou apagar esses registros por fora da classe do produto. O lacre assinado (hash encadeado e âncora) só entra se um auditor pedir

> vc manda a AI Governance DEV resolver isso!! (sobre a proposta: ligar o log de tabela do SAP no registro e um alerta do Raio-X para quem mexer nele, agora; o lacre assinado só se um auditor pedir)

## Por quê

É o mecanismo standard do SAP, não cria cofre de criptografia e já deixa rastro e alerta de quem mexer no registro
