# O agente roda dos dois jeitos: fora com a LLM pela API, e no S/4 pelo ISLM

Data: 25/11/2026 · Quem decidiu: o usuário

## Decisão

O produto suporta os dois caminhos para os nossos agentes, e o cliente escolhe: (1) o agente cadastrado na nossa plataforma, conectado a uma LLM fora da SAP (Anthropic e outras) ou ao Generative AI Hub pela API, rodando fora do S/4; (2) o agente no S/4 pelo ISLM, com o modelo no SAP AI Core. Os pré-requisitos de cada caminho (as notas SAP 3513374 e 3490653, a conta BTP com AI Core, as premissas de versão) são documentados e feitos: no laboratório (o S/4 da RIEVO), as notas são implementadas para validar o caminho ISLM. O caminho 1 tem de funcionar já. Esclarece a decisão de conexão de IA de 25/11 no ponto 4

> AMBOS, tem que estar preparado para ambos, o setup notas e premissas tem que ser feito; mas a questão é um agent cadastrado na nossa plataforma e conectado com a LLM fora da SAP deveria funcionar

## Por quê

O cliente com BTP vai querer o motor da SAP dentro do S/4; o cliente sem BTP, ou que já tem uma LLM, precisa que o agente funcione com ela
