# O produto se instala em cada sistema e sobe por request, como o SAP

Data: 27/11/2026 · Quem decidiu: o usuário

## Decisão

O AI Governance se instala em cada sistema (DEV, QAS, PRD) e sobe por ordem de transporte: o produto por request de workbench, a configuracao por request de customizing. Ajustar direto no ambiente continua possivel, mas quando a pessoa muda uma configuracao na tela o app oferece gerar uma request nova ou incluir numa existente, como o tile no Fiori, seguindo o que o mandante permite (SCC4). A visao central dos ambientes nao entra nas quatro telas: ela vira um monitor proprio, em discussao (27/11: "ter uma visao central de ambientes... poderia ser um monitor especifico? seria o app 9?").

> entendo que deve ser instalado e subir por request em dev qas e prd.. eh assim que o sap trabalha... sobe tudo por request de workbench + customizing.. e tem sempre a opcao da pessoa editar alterar direto no ambiente.. mas qnd ele ajusta um dado... deveria ter opcao de gerar request e ou incluir em uma existente.. estilo a questao de tile no fiori

## Por quê

E assim que o SAP trabalha: o cliente controla o que muda em cada ambiente pela request, e o auditor rastreia a mudanca pela ordem de transporte.
