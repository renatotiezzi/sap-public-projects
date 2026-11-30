# Monitor MCP: o que está acontecendo no SAP

> Desde 25/11/2026 as regras do Raio-X estão no catálogo único com o ID **L** (L00 a L18; eram R0 a R18, o mesmo número): o de/para está em [REGRAS_DE_GOVERNANCA.md](REGRAS_DE_GOVERNANCA.md), "Um catálogo só". Este documento já usa o ID novo; os arquivos de rodada guardados em `tecnico/raiox-s4/rodadas/` ficam com o ID do dia.

Entregável: A013

Versão 3.0 · 25/11/2026

O Monitor MCP responde à pergunta de quem vigia (o analista de segurança, o Basis, o auditor): **o que pessoas, usuários técnicos e IAs estão fazendo no SAP, e por que isso chamou atenção?** Até a versão 2.x era um Fiori elements de várias abas com listas cruas, que o Renato avaliou com nota 3. A 3.0 segue o padrão visual aprovado na Visão geral: cartões, gráficos, linha do tempo e o porquê de cada regra ([o padrão](PLANO_NOTA_9.md)). A parte técnica está em [tecnico/monitor/README.md](../tecnico/monitor/README.md).

Abre por `#AigMonitor-analyze`, no espaço "Governança de IA", seção Operação. Com `?dia=AAAAMMDD&usuario=X` abre direto no caso (é o caminho para a Investigação e a Visão geral apontarem um caso).

## As telas

### 1. Início: "O que está acontecendo"

| Parte | O que mostra |
|---|---|
| O período | Um dia (o dia escolhido), 7 dias ou 30 dias até o dia escolhido |
| Os números | Casos (um usuário num dia com achado em aberto), graves (alta ou crítica), chamadas pela porta, barradas e entradas por fora. Clicar em Graves filtra os cartões; em Chamadas, abre a aba das chamadas |
| O gráfico | Por hora (num dia) ou dia a dia (no período): achados, graves, barradas e entradas por fora |
| A linha do tempo | O que de mais grave aconteceu, do mais recente para trás: os achados graves do Raio-X, as chamadas barradas pela porta e as entradas por fora, cada um com quem, o quê e o motivo |
| Os casos em cartões | Um cartão por caso, com a cor da gravidade: quem é (pessoa, usuário técnico, IA cadastrada, sem usuário, usuário da SAP), as regras que pegou com quantas vezes, **o que fez** (a frase das atividades do dia) e **por que chamou atenção** (o porquê da regra mais grave). Filtro por tipo, "só os graves" e busca |

### 2. O caso aberto

- **No topo, o resumo em frase:** "MVFLEMOS teve 2 bloco(s) de atividade e 4 regra(s) do Raio-X em aberto. O mais grave: SQL livre pelo Eclipse.", com a pior gravidade em cor.
- **O que fez no dia:** as atividades em linha do tempo. Cada bloco traz o horário, o canal (Eclipse, SAP GUI, RFC, OData, MCP), o que fez em frase, quantos registros e de onde.
- **Por que chamou atenção:** um cartão por regra, juntando as horas, as origens e os detalhes. Cada cartão traz **o porquê** (o risco em linguagem de negócio) e **o que olhar** (o que conferir).
- **As chamadas pela porta MCP** do usuário no dia, quando houver.
- **O parecer do Investigador**, quando houver. Sem parecer, o caso convida a abrir a investigação, que mostra o que a pessoa ou a IA estava construindo.
- **O detalhe técnico:** o dossiê cru (o log de auditoria, a estatística e o RFC), só num botão no fim, até 500 linhas.

### 3. Chamadas pela porta

O gráfico por hora (permitidas, barradas e com erro) e por agente. Abaixo, a lista em cartões compactos, verde ou vermelho, com a ação em frase ("Abriu a conexão", "Pediu a lista de ferramentas", "sap_ler_tabela: KNA1") e o motivo da barrada.

### 4. Exceções e saúde

- **A saúde da coleta em cartões:** a coleta, as horas sem coleta, o job, a licença, o aviso por e-mail, as exceções, a guarda dos achados e o registro do dossiê.
- **As exceções aceitas:** o usuário, a regra, o motivo, quem aprovou e a validade, com a cor de quanto falta para vencer.
- **As regras do Raio-X e o porquê:** as 19 regras, cada uma com o porquê e o que olhar.

## O porquê de cada regra

O texto mora no backend (`ZCL_AIG_MON_PORQUE`), para servir à tela, ao aviso e ao Investigador.

| Regra | Nome | Por que existe |
|---|---|---|
| L00 | O Raio-X ficou cego | Sem a fonte de auditoria, qualquer coisa acontece sem rastro: é o primeiro passo de quem quer agir sem ser visto |
| L01 | Senha errada repetida | Tentativas seguidas são o sinal de alguém adivinhando o acesso de outra pessoa, ou de um robô com senha velha |
| L02 | Senha trafegando sem criptografia | A senha e o dado passam abertos pela rede |
| L03 | Leitura genérica de tabela | Ler a tabela crua pula as regras de negócio e as autorizações das transações |
| L04 | Ferramenta de desenvolvimento usada | Debug e SQL direto mudam valores e leem qualquer dado, sem rastro de negócio |
| L05 | Usuário técnico usado por gente | Usuário técnico não é de ninguém: quem entra com ele na tela não responde pelo que fez |
| L06 | Mexeu no registro de auditoria | Desligar ou apagar a auditoria é apagar as pegadas |
| L07 | Usuário ou acesso alterado | Acesso dado fora do fluxo de aprovação vira poder indevido ou porta dos fundos |
| L08 | Download de dado para arquivo | O arquivo sai do controle do SAP |
| L09 | Transação de leitura de tabela | A SE16 e afins mostram a tabela inteira, sem filtro de negócio |
| L10 | SQL livre pelo Eclipse | Lê qualquer tabela sem passar pela tela de negócio |
| L11 | Leitor genérico por RFC | Um programa de fora tira a tabela inteira, sem tela |
| L12 | O mesmo usuário de vários lugares | Senha compartilhada ou roubada |
| L13 | Código executado pelo Eclipse | Executa qualquer coisa com o acesso do usuário, fora do fluxo de transporte |
| L14 | Código criado ou ativado | Fora do DEV, ou sem ordem, é mudança sem controle |
| L15 | Comando do sistema por RFC | O controle total da máquina, de fora para dentro |
| L16 | Dado lido por OData | O caminho mais fácil para um app ou uma IA tirar cadastro em massa |
| L17 | Fora do normal do usuário | Senha roubada ou robô: muito mais do que o usuário costuma fazer |
| L18 | SAP GUI automatizado | Robô com o acesso de uma pessoa: erro e abuso em escala |

## As decisões de desenho

- **Ver as atividades é registrado.** A frase do cartão e o caso aberto vêm do dossiê, que é dado pessoal. Cada abertura vai para o registro (`ZCL_AIG_RX_VIGIA=>REGISTRAR_DOSSIE`), como no app anterior. O job que calcula as atividades antes não registra, porque ninguém está vendo.
- **As atividades ficam guardadas.** O dossiê de um usuário movimentado leva cerca de 30 segundos para ler.
  - O dia passado fica guardado na `ZAIG_MON_ATIV`; o dia de hoje vale por 30 minutos.
  - O job `ZAIG_MON_AQUECER` calcula de hora em hora os 60 casos mais graves de hoje e de ontem.
  - Um caso que ainda não foi calculado leva esses 30 segundos na primeira abertura.
- **"IA cadastrada" só quando o usuário não é de uma pessoa.** O RXTIEZZI é a pessoa e também serve a uma IA de teste. Ele aparece como pessoa, com a nota "também usado pela IA ...".
- **A licença de teste** guarda o nome do laboratório. Na tela, aparece como "o ambiente de teste (laboratório)" até a empresa dona do produto ser definida ([SEM_RIEVO](SEM_RIEVO.md)).

## O que falta

- [ ] Trocar de aba leva alguns segundos: o sap.viz redesenha os gráficos. Melhorar quando houver um UI5 mais novo, ou desenhando os gráficos só na aba visível.
- [ ] Os textos das exceções foram gravados sem acento, porque são dados digitados.
- [ ] O parecer do Investigador espera a chave da Anthropic no `ZAIG_AG_CONTA`.

## Histórico de versões

| Versão | Data | O que mudou |
|---|---|---|
| 3.0 | 25/11/2026 | O Monitor em UI5 freestyle: o início com números, gráfico, linha do tempo e os casos em cartões; o caso aberto com as atividades, os achados com o porquê e o dossiê só no fim; as chamadas em gráfico e cartões; as exceções, a saúde e as regras em cartões; a ponte `/sap/bc/zaig/monitor` e as atividades guardadas |
