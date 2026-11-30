---
id: A004
titulo: A Central de Agentes: o caminho da IA, com o servidor MCP gerado e o bloqueio
grupo: Central de Agentes
responsavel: Renato Tiezzi
sprint: S2
andamento: 23/11/2026 · versão 1.1 no S/4 de teste (pacote ZAIG): o endereço MCP, os três perfis, o registro, o bloqueio em simulação, o modo como lista de escolha, os testes automáticos da porta e o manual do cliente MCP; falta editar pela tela (login do Renato), e ligar um cliente MCP de verdade (o usuário técnico de teste existe, bloqueado; falta senha e papel); o atalho do launchpad foi resolvido, falta ver na tela
dev: 
qas: 
prd: 
testes: []
---
# A004 — A Central de Agentes: o caminho da IA, com o servidor MCP gerado e o bloqueio

## O que é

O app em que o cliente cadastra os agentes de IA, escolhe para cada um um perfil pré-definido (e adapta), e a Central gera o servidor MCP: um endereço dentro do SAP que só oferece ao agente as ferramentas do perfil dele, confere limites e registra cada chamada. Com o Raio-X, fecha a história: a Central é o caminho certo, o Raio-X vê quem deu a volta e, se o cliente ligar, bloqueia ([a decisão](../../docs/decisoes/2026-11-20-o-raio-x-pode-bloquear-quem-sai-do-caminho-e-a-central-de-ag.md)). Substitui, como produto, a extensão MCP de 10/11; o Portão em Python (A001) fica como laboratório das camadas avançadas.

## Como está

- **20/11/2026:** a primeira versão construída no S/4 de teste; o desenho e a prova de cada parte estão em [CENTRAL_DE_AGENTES.md](../../docs/CENTRAL_DE_AGENTES.md). Conferido no SAP: 38 chamadas no registro, 20 permitidas e 18 barradas por 9 motivos.
- **23/11/2026, a versão 1.1:** o modo do bloqueio virou lista de escolha; as anotações de tela das quatro entidades de edição foram para as metadata extensions; a porta ganhou testes automáticos (as 10 conferências, incluída a recusa sem autorização SAP e sem licença); o modo avisar foi provado; e saiu o [manual do cliente MCP](../../docs/MANUAL_CLIENTE_MCP_CENTRAL.md), de uma página.
- **Falta:** editar pela tela (o login do S/4 no Chrome expirou; o login é do Renato); ligar um Claude ou Copilot de verdade (o usuário técnico `ZAIG_MCP_TST` e o papel `ZAIG_MCP_CONSULTA`, com o perfil `ZAIG_MCP_C`, estão prontos desde 23/11, feitos pela IA pelo Speed Up; falta só a senha e o desbloqueio na SU01, passo do Renato); abrir pelo launchpad na tela (o atalho `AigCentralAgentes-manage` e o tile entraram no catálogo em 23/11, e o launchpad resolve o atalho).
- **24/11/2026, os guardrails seguintes** ([a decisão](../../docs/decisoes/2026-11-24-os-guardrails-entram-na-central-nesta-ordem-cpf-em-qualquer.md)): primeiro o CPF e o CNPJ procurados em qualquer campo, o limite por dia por agente e o agente restrito a DEV ou QAS; depois a carta de regras do cliente antes do dado; o equipamento homologado e o destino do dado só se o piloto pedir.
- **As travas do bloqueio** (revisão 3): só usuário cadastrado como agente; modos desligado, avisar e bloquear; tudo registrado e desfeito com um clique; um interruptor geral.
