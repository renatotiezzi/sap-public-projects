---
id: A008
titulo: A fundação do produto: os nomes, o pacote, a instalação limpa e o usuário técnico
grupo: Fundação
responsavel: Renato Tiezzi
sprint: S2
andamento: 23/11/2026 · o pacote, a ordem S4HK914263 e os atalhos dos dois apps no launchpad (o launchpad resolve os dois; falta ver na tela); falta a troca dos nomes, o usuário técnico e a instalação limpa
dev: 
qas: 
prd: 
testes: []
---
# A008 — A fundação do produto: os nomes, o pacote, a instalação limpa e o usuário técnico

## O que é

O que faz do conjunto de objetos um produto que se instala: uma arquitetura só nos documentos, os objetos com o prefixo do produto (`ZAIG_`, sem RIEVO), o certificado da licença com o nome da empresa dona, a instalação por ordem de transporte num sistema limpo com o manual de uma página, o tile abrindo no launchpad, o usuário técnico do produto com o papel mínimo, e a limpeza das sobras.

## Como está

- **Feito:** o pacote e a ordem de transporte (18/11); o repositório próprio `ai-governance` (19/11); os documentos com uma verdade só (20/11).
- **Falta:**
  - renomear os objetos `ZRIEVO_*` e `ZCL_RIEVO_*` para `ZAIG_*`, e gerar de novo o certificado da licença (depende da empresa dona);
  - o launchpad: os atalhos dos dois apps foram resolvidos em 23/11 ([a causa e o conserto](../../docs/RAIOX_APP_FIORI.md)); falta abrir na tela e entregar a página inicial (grupo ou espaço) e o papel do produto;
  - o usuário técnico do produto: hoje o job da coleta roda com o usuário de uma pessoa;
  - a prova de instalação por transporte num sistema limpo e o manual de instalação;
  - a licença testada com um usuário sem poderes, e a regra do vencimento (parar na hora ou 30 dias de aviso);
  - apagar as sobras do S/4 de teste (pede a aprovação do Renato no Speed Up desktop).

## Pela auditoria de produto (25/11/2026, versão 2)

O pacote ZAIG é transportável (camada ZS4H) e sobe por ordem de transporte; dos objetos "AIG" no `$TMP`, só 3 auxiliares são nossos (ZCL_AIG_PACOTE, ZCL_AIG_TMP_FONTES, ZCL_AIG_TMP_ATIV). Falta: o papel do launchpad, hoje `ZRIEVO_RAIOX_FLP` gravado por `INSERT` na AGR_HIER, AGR_BUFFI e AGR_HIERT, passa a ter o nome ZAIG e a ser criado pelo caminho standard; os 3 auxiliares saem com o OK do Renato. Transporte ou abapGit valem (decisão de 13/11). Complexidade: baixa, semana de 01/12. **Pronto quando:** o produto sobe num sistema sem nada dele só pela ordem, e o tile abre com o papel ZAIG.

## Desde o mapa 7.0 (25/11/2026)

A instalação sobe para a primeira entrega do norte: o produto pronto para entrar num cliente.
