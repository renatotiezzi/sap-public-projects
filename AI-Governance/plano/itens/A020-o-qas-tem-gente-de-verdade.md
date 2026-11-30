---
id: A020
titulo: O QAS tem gente de verdade? O dado pessoal real fora de PRD
grupo: Ambiente
responsavel: Renato Tiezzi
sprint: S3
andamento: 
dev: 
qas: 
prd: 
testes: []
---
# A020 — O QAS tem gente de verdade? O dado pessoal real fora de PRD

## O que é

A varredura contínua de DEV, QAS e sandbox que junta três sinais: o rastro da cópia de PRD sem mascaramento depois, a taxa de CPF e CNPJ com dígito verificador válido e a coincidência com PRD por hash, sem que o dado saia de nenhum sistema. Inclui o dado sensível do RH e o perfil de quem acessa, e cruza com a IA ("a IA leu dado real neste QAS"). O resultado diz "pseudonimizado" ou "real", nunca "anonimizado" sem prova. É a frente 5 do [mapa](../../docs/ROADMAP.md) e a 1 do [estudo](../../docs/ESTUDO_DAS_FRENTES.md).

## Como está

- **25/11/2026:** planejado. Os sinais estão marcados "a provar no SAP" no estudo. O primeiro passo é ler no S/4 da RIEVO o rastro da cópia de mandante (SCC3 e CCCFLOW) e uma amostra de CPF por dígito verificador. Complexidade: média (rastro e amostra); alta (comparação por hash entre sistemas).

## Pronto quando

No S/4 da RIEVO, com prova: o rastro de cópia lido, a amostra de CPF classificada, e um QAS com dado real apontado com a força de cada achado.
