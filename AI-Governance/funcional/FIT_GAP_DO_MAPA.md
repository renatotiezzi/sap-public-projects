# Fit-gap do mapa

Entregável: A008

Versão 1.0 · 25/11/2026

O mapa ([ROADMAP.md](../docs/ROADMAP.md) 7.0) comparado com o que existe no código e no S/4. A pergunta é se o mapa é coerente: se o que ele chama de "já temos" existe, se o desenho fecha com as decisões e se a ordem do norte constrói um produto, e não telas. Quem escreve é a conversa de funcional e arquitetura ([os papéis](../AGENTS.md)). Cada lacuna que vira trabalho ganha uma especificação (EF) nesta pasta.

## O que o mapa chama de "Hoje", conferido

| Funcionalidade (mapa) | O mapa diz | O que existe | Fit | A prova |
|---|---|---|---|---|
| Painel: números de 1, 7 e 30 dias | Já temos | Existe e bate com o log bruto | Fit | AUDITORIA_DOS_NUMEROS.md |
| Inventário: o acesso por função "vira autorização real do SAP" | Já temos | A função (`ZAIG_FUNCAO`, `zcl_aig_funcao`) vale só na porta. Nenhum papel PFCG é gerado nem lido para o acesso da IA | **Gap** | grep sem PFCG nem AGR_1251 no caminho do acesso |
| Inventário: suspender e restaurar, "inclusive por caminhos fora da porta" | Já temos | O travamento do usuário (`BAPI_USER_LOCK`, `zcl_aig_bloqueio`) existe, mas no laboratório a simulação é forçada no código; nunca travou um usuário | Parcial | `zcl_aig_bloqueio`, linhas 13 e 14; ROADMAP "Onde estamos" |
| Regras: catálogo único | Já temos | P01 a P18, L00 a L18 e F01 na `ZAIG_REGRA`; as linhas R mortas ainda no estado | Fit | `evi_6d9257d6…` |
| Regras: modelos prontos | Já temos | Existem (`ZAIG_RG_MODELO`) | Fit, sem teste | — |
| Regras: regra criada pela tela, por função e contexto | Já temos | O `/montar` e o `/criar` recebem a função, sem tabela. Mas a regra criada é avaliada por campos fixos no motor de `CASE`, e não há regra por código | Parcial | `zcl_aig_rg_http`; [EF do motor de regras](EF_MOTOR_DE_REGRAS.md) |
| Ocorrências: o Raio-X, o dossiê e a lupa | Já temos | Existem; o Raio-X provado no S/4 | Fit | ROADMAP "Onde estamos" |
| Evidências: o registro de cada chamada | Já temos | Existe; o erro ao gravar é ignorado | Parcial | item 6 da auditoria |

**O que corrigir no mapa:** "acesso por função vira autorização real do SAP" passa a "Novo" ou a "Parcial (vale na porta)". O suspender passa a "Parcial (só simulação)".

## A coerência do desenho

1. **Os oito objetos (Identidade, Controle, Regra, Risco, Caso, Pendência, Exceção, Evidência) não existem no modelo de dados.**
   - Hoje existem a Identidade (`ZAIG_AGENTE`), a Regra (`ZAIG_REGRA` e o estado), a Exceção (`ZAIG_RG_EXC`), o caso do Raio-X e o registro.
   - Não existem o Controle, o Risco, a Pendência nem a Evidência como objetos, e o Caso da porta e o do Raio-X são coisas diferentes.
   - Os sete apps do mapa são telas sobre esses objetos. Construir o Painel, as Pendências ou as Evidências antes do modelo seria repetir o click dummy.
   - **Lacuna de arquitetura.** Vira a próxima EF: o modelo dos objetos, antes da onda 1.
2. **A regra é o elo de quase todo o mapa.**
   - Ela precisa servir para "simular no histórico", "observar", "saúde do controle", "versão aprovada" e "uma evidência, várias normas".
   - A interface de regra que a DEV está construindo ainda não prevê a maioria disso.
   - **Vira a EF que vem agora,** porque a interface está sendo escrita hoje e mudar depois custa caro: [EF do motor de regras](EF_MOTOR_DE_REGRAS.md).
3. **O catálogo é único, mas o motor não.**
   - As regras P rodam na porta (a interface de regra).
   - As L rodam no job do Raio-X (`zcl_aig_rx_regras`), com outro código.
   - A F01 roda no cruzamento.
   - A EF do motor define como as L entram na mesma interface, em fase 2, para "a mesma regra na porta e no log" ser verdade.
4. **Os apps, de quatro para sete, ainda não têm especificação.**
   - O mapa diz o que cada app mostra, mas não diz quem lê qual objeto, nem qual o caminho de cada tela (o OData sobre o RAP, item 9 da auditoria).
   - Cada app ganha a EF dele quando chegar a sua vez no norte, nunca antes do modelo dos objetos.
5. **O tamanho do norte.**
   - Até 22/12 são cerca de 25 funcionalidades de onda 1, em 5 apps, com o produto em 4 de 10 e o uso real zero.
   - Não é decisão minha cortar. Mas registro o risco: o norte só fecha se cada entrega vier com EF e aceite, e a ordem 1 (o produto pronto para um cliente) precisa terminar antes da 2.
   - [A ESCLARECER: o Renato mantém as ondas 1 até 22/12 com este escopo, ou o piloto entra com menos apps?]

## O que vira especificação, na ordem

| Ordem | A EF | Por quê agora | Estado |
|---|---|---|---|
| 1 | [O motor de regras por classe](EF_MOTOR_DE_REGRAS.md) | A DEV está escrevendo a interface hoje; ela é a base de Regras, Ocorrências, Evidências e Painel | Escrita |
| 2 | O modelo dos oito objetos | Sem ele, os sete apps são telas | A escrever |
| 3 | A segurança do produto e a instalação (os itens 3 a 7 da [auditoria](../docs/AUDITORIA_DE_PRODUTO.md)) | O norte 1; parte já em correção | A auditoria serve de EF; o item 3 está validado |
| 4 | Privacidade, onda 1: o QAS tem gente de verdade | O norte 2 | A escrever |

## Histórico de versões

| Versão | Data | O que mudou |
|---|---|---|
| 1.0 | 25/11/2026 | O primeiro fit-gap do mapa 7.0: o "Hoje" conferido, a coerência do desenho e a ordem das EF |
