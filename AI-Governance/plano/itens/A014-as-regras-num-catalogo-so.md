---
id: A014
titulo: As regras: um catálogo só, por categoria de dado e por função
grupo: Regras
responsavel: Renato Tiezzi
sprint: S2
andamento: 25/11/2026 · o catálogo único e as categorias no S/4 de teste; a porta roda 24 de 29 testes; falta os testes verdes, tirar as linhas R01 a R19 e o BAdI ZAIG_REGRAS
dev: 
qas: 
prd: 
testes: []
---
# A014 — As regras: um catálogo só, por categoria de dado e por função

## O que é

O app Regras e o que está por trás dele: o catálogo único de regras (`ZAIG_REGRA`), os modelos prontos, as categorias de dado e as funções de IA, com a porta e o Raio-X aplicando. O desenho está em [REGRAS_DE_GOVERNANCA.md](../../docs/REGRAS_DE_GOVERNANCA.md); a ordem, na [revisão do produto](../../docs/REVISAO_DO_PRODUTO.md).

## Como está

- **25/11/2026, a IA:** as categorias de dado e as funções; nenhuma tela pede tabela (a amostra de 30 objetos, 30 certos; [evidências](../../docs/evidencias/2026-11-25-categorias/)).
- **25/11/2026, a IA:** um catálogo só, com o de/para do histórico, sem apagar nada; o atacante com 24 de 24 e o modo REGRAS com 14 de 14 nos IDs novos.
- **25/11/2026, a [auditoria de produto](../../docs/AUDITORIA_DE_PRODUTO.md):** o ABAP Unit da porta roda 24 de 29 no S/4 (cinco testes ligam as regras pelo ID antigo; o do CPF já não prova a máscara), e a `ZAIG_RG_EST` guarda as linhas R01 a R19 mortas.
- **Falta:** os 29 testes da porta verdes e as linhas R01 a R19 tiradas (complexidade baixa, semana de 26/11); o motor por interface no BAdI `ZAIG_REGRAS`, com as P01 a P18 como implementações e uma regra de cliente feita só por BAdI barrando uma chamada real (complexidade média, semana de 01/12).

## Pronto quando

Os 29 testes da porta verdes no S/4; o atacante e os testes seguem verdes com o motor no BAdI; uma regra de cliente feita só por BAdI aparece na tela e barra uma chamada real na `ZAIG_CHAMADA`.
