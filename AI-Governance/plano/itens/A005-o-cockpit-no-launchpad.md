---
id: A005
titulo: A LGPD por artigo e o relógio do incidente
grupo: Provar
responsavel: Renato Tiezzi
sprint: S3
andamento: 24/11/2026 · o Cockpit vira a prova (a decisão de 24/11); o registro das chamadas existe, a tela e o relatório não
dev: 
qas: 
prd: 
testes: []
---
# A005 — A LGPD por artigo e o relógio do incidente

## O que é

O terceiro passo do produto (Ver, Controlar, Provar), e a tela de entrada dele no launchpad do S/4 do cliente. Responde o que cada IA fez: que IAs existem, quem é o dono de cada uma, o que leram, o que foi barrado e por quê, e o que o Raio-X achou por fora da porta. Por mês, por IA, por pessoa e por tabela, numa tela e num relatório que não se altera depois de gerado.

Junta o registro de cada chamada da porta (a tabela `ZAIG_CHAMADA`, que já existe) com os casos do Raio-X. Substitui o Cockpit com a nota de cada área ([a decisão de 24/11/2026](../../docs/decisoes/2026-11-24-o-produto-e-a-ia-no-sap-com-controle-ver-controlar-e-provar.md)).

## Como está

- **19/11/2026:** o desenho do Cockpit em [COCKPIT.md](../../docs/COCKPIT.md), de onde vem o tile e o launchpad.
- **24/11/2026:** o item passa a ser a prova. Antes de construir: as perguntas que o relatório responde, a tela e o lacre do relatório gerado.

## Desde o mapa 6.0 (25/11/2026)

A prova para o auditor e a LGPD virou a frente da LGPD por artigo: a lei por ambiente com a força de cada achado, o relógio de 3 dias úteis, o formulário da ANPD preenchido com o que o SAP sabe e o registro de 5 anos dos incidentes. É a frente 10 do [mapa](../../docs/ROADMAP.md) e a 3 do [estudo](../../docs/ESTUDO_DAS_FRENTES.md). Complexidade: média.
