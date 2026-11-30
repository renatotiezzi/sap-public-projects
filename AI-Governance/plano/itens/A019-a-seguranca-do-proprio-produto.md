---
id: A019
titulo: A segurança do próprio produto: mudar com outra autorização, a busca com a autorização do usuário, o CPF em qualquer formato e o registro sem perda silenciosa
grupo: Segurança do produto
responsavel: Renato Tiezzi
sprint: S2
andamento: 
dev: 
qas: 
prd: 
testes: []
---
# A019 — A segurança do próprio produto: mudar com outra autorização, a busca com a autorização do usuário, o CPF em qualquer formato e o registro sem perda silenciosa

## O que é

Um produto de governança tem de se proteger antes de proteger o cliente. Os itens 3 a 6 da [auditoria de produto](../../docs/AUDITORIA_DE_PRODUTO.md) (versão 2), todos dentro das decisões do Renato:

- **mudar pede outra autorização, não a de ver:** as APIs de Regras e Guardrails passam a pedir `AUDA` para gravar, como a Central (RAP) já faz;
- **a busca de objeto respeita a autorização do usuário:** a `BUSCAR_OBJETO` confere a `S_DEVELOP` com o pacote, o tipo e o nome, e não com `DUMMY`; é o que faz valer a proteção do pacote ZAIG decidida em 25/11;
- **o CPF e o CNPJ em qualquer formato** (decidido em 24/11), e o telefone da P12 sem depender do hífen;
- **o registro nunca se perde em silêncio:** a falha ao gravar a chamada vira um aviso visível (SLG1 ou o Painel); a porta não passa a barrar por isso (o portão não barra por padrão, decisão de 10/11).

Saíram, por decisão do Renato: o objeto de autorização Z novo, o cofre da chave (os agentes rodam fora), o registro que falha fechando a porta e o teto de linhas.

## Como está

- **25/11/2026, a auditoria (versão 2):** segurança média 3,6 por camada. Complexidade: média.

## Pronto quando

No S/4, com prova: um usuário só de leitura recebe a recusa ao ligar uma regra pela API; a busca de objeto pela porta não devolve o pacote ZAIG a quem não tem a `S_DEVELOP` dele; "123 456 789 09" sai escondido; uma falha forçada ao gravar aparece no aviso.
