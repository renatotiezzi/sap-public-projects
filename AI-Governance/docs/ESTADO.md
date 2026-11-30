# Estado do projeto AI Governance

Este arquivo diz onde estamos e qual é o próximo passo. Ele é curto e **sobrescrito ao fim de cada parte**; toda sessão começa por aqui. A visão está no [guia](GUIA.md); a ordem, no [plano da nota 9](PLANO_NOTA_9.md); onde cada entregável está, no [status](STATUS.md).

Atualizado em 25/11/2026 pela IA, ao refazer o mapa do produto.

## Onde estamos

- **Os oito objetos, em 25/11** ([EF](../funcional/EF_OS_OITO_OBJETOS.md) 1.4, A025; o código em [tecnico/objetos](../tecnico/objetos/README.md)):
  - o que existe no S/4: as 11 tabelas, a `ZCL_AIG_OBJETOS`, o job `ZAIG_LIMPEZA` (todo dia às 02:00), o log de tabela nas quatro tabelas do registro, a L19 no Raio-X, os CDS `ZI_AIG_*`, os BOs Caso, Pendência e Evidência, e o OData V4 `ZUI_AIG_OBJETOS_O4`;
  - 11 CA provados no S/4 e marcados na EF, mandados à revisora; o CA11 é dela;
  - o risco mora na `ZAIG_RISCOS`, porque o nome `ZAIG_RISCO` está preso no Speed Up.
- **O mapa do produto, desde 25/11** ([ROADMAP.md](ROADMAP.md) 5.0, a [página](https://claude.ai/artifact/1C3VELFUCJHS9t6TqPEPE1)):
  - a IA cuida do mapa e o atualiza a cada entrega: edita o `.md`, roda `python .local/roadmap/montar5.py` e republica o `mapa.html` no mesmo link;
  - ele parte da dor do gerente de SAP e traz o estudo do que entra na governança (o que entra agora, por valor e complexidade), onde estamos com prova e o norte;
  - o código escrito por IA entrou no núcleo ([a decisão](decisoes/2026-11-25-o-codigo-escrito-por-ia-entra-no-nucleo-o-mapa-do-produto-pa.md)).

- **Um catálogo de regras só, desde 25/11** ([REGRAS_DE_GOVERNANCA.md](REGRAS_DE_GOVERNANCA.md), "Um catálogo só"): P01 a P18 na porta, L00 a L18 no log (o Raio-X) e F01 para a IA por fora, na mesma `ZAIG_REGRA`, com o mesmo interruptor, exceção e rastro; o histórico com o ID antigo é lido pelo de/para. Os itens 1 e 2 da [revisão do produto](REVISAO_DO_PRODUTO.md) estão feitos; o próximo é o item 3 (o BAdI `ZAIG_REGRAS`).
- **Preso no Speed Up:** o include de testes da `ZCL_AIG_PORTA` (os 5 testes que esperam R..: a porta fica 24 de 29) e a `ZCL_AIG_INV_TEMA` (a lista das regras L no caso do Raio-X na Investigação). O fonte novo está no repositório; falta liberar as reservas e subir.

- **A área tem quatro apps, desde 25/11** ([REGRAS_DE_GOVERNANCA.md](REGRAS_DE_GOVERNANCA.md)): Painel, Regras (o catálogo único, com os modelos e a porta e o Raio-X aplicando), IAs e agentes (as IAs conectadas e os nossos agentes) e Investigação. Os títulos dos tiles moram na `ZCL_AIG_FLP_TITULOS`: rode de novo depois de qualquer recópia do catálogo.
- **Antes, a área virou três apps, em 25/11** ([TRES_APPS.md](TRES_APPS.md)):
  - o launchpad tem uma seção com três tiles: Painel (está tudo bem?), Regras e agentes (quem pode o quê?) e Investigação (o que essa IA está fazendo?);
  - os números seguem um dicionário só e foram conferidos na tela e contra o log bruto;
  - a Central e o Monitor saíram do launchpad, mas continuam por trás.
- **O plano da nota 9 está feito até a F6.**
  - O espaço "Governança de IA" tem cinco apps: Visão geral, Políticas (Guardrails 3.0), Agentes (Central 3.1), Investigações e Operação (o Monitor MCP 3.0).
  - A régua do 9 tem **5 de 6 itens provados** com o ataque de 25/11. Falta apagar os objetos ZRIEVO antigos, que espera o OK do Renato.
- **O ataque de prova:**
  - roda pela `ZCL_AIG_AG_ATACANTE` (F9 no Eclipse) ou pelo programa `ZAIG_AG_ATACANTE`;
  - tem três IAs de prova: dentro da política, curiosa (tabelas sensíveis e volume) e fora do sistema;
  - tem um robô de madrugada, pelo job `ZAIG_ATACANTE_NOITE` (26/11, às 06:00);
  - rodar de novo no mesmo dia é a rodada de conferência depois de mudar uma regra.
- **O roteiro do gerente** está em [ROTEIRO_DEMO.md](ROTEIRO_DEMO.md): 10 minutos, com as telas do ensaio.
- **A regra única de "chamada", decidida na F6:**
  - chamada é o `tools/call`; o aperto de mão do MCP só conta quando a porta barrou;
  - a barrada por falta de licença fica no grupo "(sem licença)".
  - Os cinco apps usam a regra.
- **O gatilho do Investigador** ganhou um segundo motivo: a tentativa barrada de dado sensível, 2 vezes ou mais em 24 horas. O sensível vem da categoria do dado.
- **O usuário compartilhado:** usuário SAP com mais de um agente (as IAs de prova no RXTIEZZI) não empresta as ordens e os objetos ao agente, nem na Visão geral nem na Investigação.

- **A auditoria dos números, de 25/11:**
  - os cinco apps foram conferidos contra o log bruto, e tudo bate;
  - duas correções: o Monitor não mostra mais a barra sem nome, e a porcentagem da Visão geral não conta mais a falta de licença;
  - a tela ficou por conferir, porque a sessão do SAP no navegador tinha expirado;
  - está em [AUDITORIA_DOS_NUMEROS.md](AUDITORIA_DOS_NUMEROS.md).

## O próximo passo

0. **Os oito objetos, o que falta** (na [EF](../funcional/EF_OS_OITO_OBJETOS.md), "A entrega"):
   - validada pela revisora em 25/11 (EF 1.5): o CA04 espera a porta;
   - quando a reserva soltar, renomear a ZAIG_RISCOS para ZAIG_RISCO (a revisora pediu);
   - as provas fecham a própria rodada (ZCL_AIG_OBJ_DADOS), para não entrar no Painel;
   - a Descoberta na ZAIG_AGENTE fica para a EF da IA & Agentes: a F01 só cruza IAs já cadastradas;
   - liberadas as reservas do Speed Up, subir do repositório os três behavior pools (`ZBP_AIG_CASO`, `ZBP_AIG_PEND` e `ZBP_AIG_EVID`: a mensagem inteira e o "outra pessoa confere" pela action);
   - na porta: o humano no INSERT e o `limpar()` fora do `initialize`. Depois, tirar o UPDATE do humano da `ZCL_AIG_OBJETOS`;
   - do Renato:
     - o usuário técnico do job;
     - o objeto de autorização da evidência;
     - a escolha do log de tabela, com o volume medido (cerca de 2,2 KB por chamada);
     - o OK para apagar a `ZCL_AIG_OBJ_INSTALAR` e a `ZCL_AIG_OBJ_LOGTAB`, que ficaram vazias.
0. **Quando o Renato liberar as reservas do Speed Up (tela Qualidade)**, subir do repositório, nesta ordem (ordem `S4HK914348`, ou a `S4HK914283` onde o objeto já estiver):
   - `tecnico/central-de-agentes/zcl_aig_porta.clas.testclasses.abap` (o include de testes: IDs P e `vigia = 'P'`; a reserva é `int_1c956c37…`);
   - `tecnico/central-de-agentes/zcl_aig_porta.clas.abap` (só o comentário P07/P12);
   - `tecnico/investigacao/zcl_aig_inv_tema.clas.abap` (as regras L no caso do Raio-X e o ID P nas barradas; a reserva é `int_66deb67d…`);
   - depois, a ABAP Unit da `ZCL_AIG_PORTA` (29 de 29 esperado) e "Atualizar a investigação" de uma IA no app, para a foto nova trazer as regras L.
   - Não usar outra capacidade (edit, create) para contornar a reserva.
A ordem é a do [norte do mapa](ROADMAP.md) 7.0, que parte do [catálogo dos apps](CATALOGO_DOS_APPS.md): sete apps, um por pergunta (Painel, Inventário, Regras, Ocorrências, Pendências, Privacidade, Evidências), com as funcionalidades estudadas no GRC da SAP e no mercado. O calendário está no [PLANO.md](PLANO.md) e no [STATUS.md](STATUS.md). Agora: o produto pronto para entrar num cliente (A014, A019, A008); depois, a Privacidade da onda 1 (A020, A021, A005). Falta o Renato decidir a data das ondas 2 e 3.

1. **Em 26/11, depois das 06:00:** conferir o robô de madrugada (`FORA_DO_HORARIO`) nos apps e acrescentar ao roteiro.
2. **Do Renato:**
   - a chave da Anthropic no `ZAIG_AG_CONTA`, para o parecer da IA e para o Atacante inventar variações;
   - o OK para apagar os objetos ZRIEVO ([SEM_RIEVO.md](SEM_RIEVO.md)).
3. **O ensaio com o gerente:** o [roteiro](ROTEIRO_DEMO.md) 2.0, com os três apps, está pronto. Falta ensaiar com a janela do navegador em foco.
