# RIEVO — AI Governance for SAP — instruções do projeto

<!-- speedup: modelo de projeto, gerado (não edite entre as marcas) -->

## O modelo de projeto (speedup-projeto 2)

Gerado pelo Speed Up. Para mudar, mude o modelo e rode `node Sap-Speed-Up/tools/projeto-migrar.js "<pasta>" --aplicar`.

### Antes de começar

1. Leia `docs/ESTADO.md` (onde estamos e o próximo passo) e o índice do `README.md`.
2. Peça o contexto ao Speed Up (`projeto_contexto`, com o seu papel) em vez de ler a pasta inteira.
3. Antes de gravar, pergunte onde (`projeto_contexto` com `gravar`): cada coisa tem um lugar só.

### Onde cada coisa mora

| Pasta ou arquivo | O que mora | Quem escreve |
|---|---|---|
| `README.md` | o que é o projeto, a linha do modelo e a tabela de todos os documentos (documento novo entra nela) | Gestão, Funcional, ABAP, CPI, CAP, Testes |
| `AGENTS.md` | onde cada coisa mora e quem escreve onde (gerado do modelo) | ninguém (gerado) |
| `docs/ESTADO.md` | onde estamos e o próximo passo, curto, sobrescrito a cada parte | Gestão, Funcional, ABAP, CPI, CAP, Testes |
| `docs/GUIA.md` | o que estamos fazendo, por quê, como funciona, o que já fizemos e o que depende de alguém | Gestão |
| `docs/PLANO.md` | a fase, a meta, os ambientes e as sprints | Gestão |
| `docs/STATUS.md` | cada processo em DEV, QAS e PRD, onde quebra e o próximo passo | Gestão |
| `docs/decisoes/README.md` | as decisões, a mais nova primeiro (mantido pelo tools/decisao.js) | ninguém (gerado) |
| `testes/README.md` | os grupos e os cenários (mantido pelo tools/cenario-novo.js) | ninguém (gerado) |
| `docs/` | o estado, o guia, o plano, o status e os manuais (MANUAL_<ASSUNTO>.md); só .md, o HTML sai deles | Gestão, Funcional, ABAP, CPI, CAP, Testes |
| `docs/decisoes/` | uma decisão por arquivo (AAAA-MM-DD-<assunto>.md), criada pelo tools/decisao.js | Gestão, Funcional, ABAP, CPI, CAP, Testes |
| `docs/evidencias/` | os prints, os logs e as saídas que provam um passo; o .md que as cita diz o que provam | Gestão, Funcional, ABAP, CPI, CAP, Testes |
| `funcional/` | o mapa funcional, as especificações funcionais e as regras de negócio, com as contas (débito e crédito) | Funcional, Gestão |
| `tecnico/` | a arquitetura e as especificações técnicas; o código de cada tecnologia na pasta dela | ABAP, CPI, CAP |
| `plano/itens/` | um item por arquivo (<ID>-<assunto>.md) com o front matter de sprint e ambientes; o tools/plano.js sobe o ambiente | Gestão |
| `testes/` | a collection de cenários do projeto e o índice dela | Testes, Funcional, ABAP, CPI, CAP |
| `testes/cenarios/` | um cenário por arquivo (<grupo>/<ID>-<assunto>.md), criado pelo tools/cenario-novo.js | Testes, Funcional, ABAP, CPI, CAP |
| `testes/resultados/` | o resultado de cada execução, em JSON, gravado pelo Speed Up | ninguém (gerado) |
| `mods/` | os MODs da tela Projeto do Speed Up (um .md por MOD, com o bloco que ele desenha) | Gestão, Funcional, ABAP, CPI, CAP, Testes |
| `segredos/` | as credenciais e os arquivos confidenciais do projeto (o repositório é privado); nunca copiados para um .md e nunca enviados à equipe | Gestão |

### As regras do modelo

- Cada informação mora num lugar só. Antes de criar, procure o que já existe.
- Documento novo entra no índice do `README.md`.
- O que é gerado (o HTML de um manual, o `testes/resultados/`, este bloco) sai da fonte e nunca é editado à mão.
- O que falta decidir vira `[A ESCLARECER: …]` no documento; a decisão vira um arquivo em `docs/decisoes/` (`tools/decisao.js`).
- Sem cópia, sem versão no nome do arquivo: a versão mora no arquivo e o histórico, no git.

### A equipe: o que vai ao servidor

- A pasta do projeto é a mesma no PC de cada pessoa da equipe: o Speed Up baixa antes e envia depois de cada parte.
- Fica só no PC, nunca vai à equipe: `segredos/`, `.local/` e toda pasta que começa com ponto.
- Não vai à equipe, e o Speed Up diz por quê e onde deveria morar: a pasta fora do modelo, o arquivo numa pasta que o seu papel não escreve e o arquivo gerado editado à mão.
- Os gerados se refazem pela ferramenta, igual em todo PC: `docs/decisoes/README.md` (tools/decisao.js), `testes/README.md` (tools/cenario-novo.js), a pasta `testes/resultados/` e este bloco.

<!-- speedup: fim do modelo de projeto -->

Leia primeiro o [README.md](README.md) e o [docs/ESTADO.md](docs/ESTADO.md) (onde estamos e o próximo passo, sobrescrito a cada parte), e depois o [guia](docs/GUIA.md) sob demanda.

**As três conversas e o papel de cada uma** ([a decisão](docs/decisoes/2026-11-25-tres-conversas-tres-papeis-funcional-e-arquitetura-desenvolv.md)). Toda conversa deste projeto sabe qual é a sua antes de começar:

| Conversa | O papel | O que faz | O que nunca faz | Onde grava |
|---|---|---|---|---|
| **Funcional e arquitetura** (a revisora) | O funcional e o arquiteto da solução | Valida se o produto é coerente; faz o fit-gap do mapa; escreve a especificação (EF) de cada entrega, com o critério de aceite; valida a entrega no S/4 contra a EF e as decisões; dá a nota do produto | Codificar, criar ou ativar objeto no SAP | `funcional/` (o fit-gap e as EF), `docs/AUDITORIA_*.md` |
| **AI Governance DEV** | O desenvolvimento | Constrói a partir da EF, no S/4 pelo Speed Up; marca a prova de cada critério de aceite na EF; pede à revisora a validação | Construir sem EF, ou mudar o que é decisão do Renato | `tecnico/` (o código e a especificação técnica), a seção "A entrega" de cada EF |
| **Mapa e governança** | A visibilidade | Procura o que entra no produto e como encaixar; mantém o mapa, o plano e o status; mostra onde estamos | Codificar, ou afirmar "provado" sem a prova que a revisora validou | `docs/ROADMAP.md`, `docs/PLANO.md`, `docs/STATUS.md`, `plano/itens/` |

O fluxo: o mapa diz **o quê e quando** → a revisora faz o fit-gap e escreve a EF (**como, e como saber que ficou certo**) → a DEV constrói → a revisora valida no S/4 → o mapa marca "provado". As três usam o Speed Up para tudo no SAP e gravam o que descobrem e decidem em `.md` na pasta do projeto, nunca só na conversa.

**A sessão curta:** uma sessão por entrega. O trabalho pesado (a suíte inteira de testes, varreduras, leituras grandes, logs) vai a subagentes, que devolvem só o resumo. Ao acabar uma parte, a sessão sobrescreve o `ESTADO.md` e grava cada decisão do usuário em `docs/decisoes/`, uma por arquivo, pelo caminho único (`node Sap-Speed-Up/tools/decisao.js nova "RIEVO/AI Governance for SAP" --titulo ... --decisao ... --porque ... --frase ...`).

**O Speed Up primeiro.** Todo trabalho no SAP passa pelo Speed Up (MCP `speedup`): `speedup_status`, `sap_capabilities` e `sap_execute`. Este projeto é também um usuário do Speed Up: cada coisa que ele não faz e de que o projeto precisa vira uma lacuna registrada no board do Speed Up.

**A gestão é o plano na pasta**, pelo modelo do Speed Up (o [board 9](https://github.com/users/renatotiezzi/projects/9) só liga o projeto ao Speed Up): a fase e as sprints no [docs/PLANO.md](docs/PLANO.md), um entregável por arquivo em `plano/itens/` (`A001`, `A002`…), e o [docs/STATUS.md](docs/STATUS.md) gerado deles (`node Sap-Speed-Up/tools/plano.js status "RIEVO/AI Governance for SAP" --gravar`). Um ambiente só se marca com a prova (`plano.js subir`). Entrega nova vira item novo, com o próximo ID. Ao fim de todo pedido que muda o projeto: o item em dia, o STATUS regerado, o índice do README em dia, a conferência da fonte única e o commit citando o item (`Refs A001`).

**Limites deste projeto, sempre:**

- Nada de leitura em ambiente de cliente real sem **autorização por escrito** do cliente (LGPD e contrato). Ler logs de acesso sem autorização faz da ferramenta o problema que ela combate.
- Nunca prometer distinguir humano de agente quando os dois usam a mesma credencial.
- Nada de contra-ataque (hack-back), nem rastreador que reporta de dentro da máquina de outro: é crime. O caminho é cortar na origem, preservar a prova assinada e entregar a quem investiga.
- Não usar "SAP" no nome do produto, do domínio ou do logo; só a forma descritiva "for SAP".

Não mexer em outros projetos do monorepo. Tudo do projeto vai ao repositório privado; nunca copie um segredo para issue, comentário ou documento.
