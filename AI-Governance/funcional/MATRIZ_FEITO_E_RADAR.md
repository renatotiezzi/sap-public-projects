# Matriz: o que está feito e o que está no radar

Entregável: A008

Versão 1.4 · 27/11/2026

O produto peça por peça, camada por camada. O "feito" vale só o que a conversa de funcional e arquitetura viu funcionar no S/4 pelo Speed Up. O "radar" segue a [sequência do norte](../docs/ROADMAP.md). A nota está na [auditoria de produto](../docs/AUDITORIA_DE_PRODUTO.md). Esta matriz mostra a peça por dentro.

## A legenda

| Marca | O que quer dizer |
|---|---|
| ✅ | Feito e validado no S/4 |
| 🟡 | Existe, mas com lacuna (a lacuna está na coluna "Falta") |
| ⏳ | Pronto no código, preso numa reserva do Speed Up |
| ⬜ | Não começou (no radar) |
| — | A peça não tem essa camada |

**As camadas:**
- **Back end:** a lógica ABAP.
- **Dados:** as tabelas.
- **Serviço:** o que a tela ou a IA chama (OData, RAP, handler, MCP).
- **Tela:** o app no launchpad.
- **Teste:** o teste automático.
- **Prova:** a chamada real no S/4.

## O que está feito

### A porta e a segurança

| Peça | Back end | Dados | Serviço | Tela | Teste | Prova | Falta |
|---|---|---|---|---|---|---|---|
| A porta MCP: recebe a IA, aplica as regras, registra | ✅ | ✅ | ✅ MCP | — | ✅ 29/29 | ✅ | — |
| O registro de cada chamada, com o que ela tocou e o que a regra achou | ✅ | ✅ | — | — | ✅ | ✅ | — |
| O humano da chamada (o dono cadastrado) | ⏳ | ✅ | — | — | 🟡 | 🟡 | Hoje vai por um ajuste provisório; o definitivo espera a porta soltar |
| O registro nunca se perde em silêncio | ⏳ | — | — | — | — | — | A porta soltar (auditoria, item 6) |
| A busca de objeto respeita a autorização do usuário | ⏳ | — | — | — | — | — | A porta soltar (auditoria, item 4) |
| Ver pede uma autorização, mudar pede outra (AUDD e AUDA) | ✅ | — | ✅ | — | ✅ 6/6 | ✅ | — |
| A máscara de CPF e CNPJ em qualquer formato | ✅ | — | — | — | ✅ 9/9 | ✅ | — |
| A máscara do telefone (P12) | ✅ | — | — | — | ✅ | 🟡 | A prova numa chamada real |
| O limite de chamadas por dia barra o laço | ✅ | ✅ | — | — | ✅ 24/24 | ✅ | — (27/11: o atacante no modo DIA, rodado pela classe às 07:37, deu 24 tentativas e 0 fora do esperado, `evi_94387b01…`. O job das 06:00 roda só o modo NOITE: o 24/24 não sai dele) |
| O caso abre só para o que foge da política | ✅ | ✅ | ✅ OData | 🟡 | ✅ | 🟡 | A P02 soma uma vez por IA por dia (D3, conferida em 27/11: a PROVA-DENTRO teve 5 achados P02 e +3 pontos, de 15 para 18, sem caso novo, `evi_2a6681e1…`). **Lacuna nova:** o caso aberto só cresce. A gravidade sai do total acumulado, e não dos pontos da janela. Por isso a PROVA-FORA-SIST passou a CRÍTICA (30 pontos) só por continuar igual, e a PROVA-DENTRO chega lá em poucos dias de ruído da P02 se ninguém analisar. A gravidade passa a vir da pior janela de 24 horas corridas (a mesma do gatilho e da frase "N pontos em 24 horas"), e não do dia do calendário, que separaria 23h50 de 00h10. O acumulado fica só como informação. Pela regra nova, nenhum dos 3 casos abertos muda: CURIOSA crítica (75), FORA-SIST crítica (18 + 12 em menos de 24 h) e DENTRO média (15) |
| Quem mexe no registro por fora deixa rastro e alerta (log de tabela e L19) | ✅ | ✅ | — | — | ✅ | ✅ | A escolha do Renato: o log em tudo ou a sequência sem buraco |
| A limpeza pelo prazo (job ZAIG_LIMPEZA, 1 ano) | ✅ | ✅ | — | — | ✅ | ✅ | O usuário técnico do job (passo do Renato); a limpeza antiga no `initialize` sai quando a porta soltar |

### As regras

| Peça | Back end | Dados | Serviço | Tela | Teste | Prova | Falta |
|---|---|---|---|---|---|---|---|
| O motor de regras por classe Z (sem `CASE`, sem BAdI) | ✅ | ✅ | — | — | ✅ 19/19 | ✅ | — |
| A regra do cliente: uma classe dele, que aparece sozinha | ✅ | ✅ | ⏳ | ⏳ | ✅ | ✅ | Aparecer na tela Regras (a API presa) |
| O modo observar (registra, não incomoda) | ✅ | ✅ | ⏳ | ⏳ | ✅ | ✅ | O seletor na tela |
| Simular no histórico ("teria pegado 94") | ✅ | — | ⏳ | ⏳ | ✅ | ✅ | O botão na tela |
| O catálogo único, os modelos, ligar e desligar, a exceção | ✅ | ✅ | 🟡 handler | ✅ | ✅ 20/20 | ✅ | O serviço passar a OData (vem com a tela nova) |
| As categorias de dado (o SAP diz o que é o dado) | ✅ | ✅ | 🟡 handler | ✅ | ✅ 11/11 | ✅ | — |

### Os oito objetos (o motor comum)

| Peça | Back end | Dados | Serviço | Tela | Teste | Prova | Falta |
|---|---|---|---|---|---|---|---|
| O caso que abre pela soma de pontos em 24 horas | ✅ | ✅ | ✅ RAP | ⬜ | ✅ | ✅ | A tela (a lente Raio-X) |
| A pendência que fecha com a prova | ✅ | ✅ | ✅ RAP | ⬜ | ✅ | ✅ | A tela (Central de Ação) |
| A evidência que só inclui | ✅ | ✅ | ✅ RAP | ⬜ | ✅ | ✅ | A tela (Cofre de Evidências); o objeto de autorização dela espera o OK do Renato |
| O controle com a saúde calculada; o risco com o residual | ✅ | ✅ | 🟡 | ⬜ | ✅ | ✅ | A tela (Torre de Controle); o nome `ZAIG_RISCOS` provisório |
| A exceção e o silêncio, com validade | ✅ | ✅ | 🟡 | 🟡 | ✅ | ✅ | O silêncio na tela |
| A identidade (gerenciada, compartilhada, descoberta) | 🟡 | ✅ | 🟡 | 🟡 | ✅ | ✅ | Cadastrar a Descoberta (a EF da IA & Agentes) |

### O Raio-X e as telas de hoje

| Peça | Back end | Dados | Serviço | Tela | Teste | Prova | Falta |
|---|---|---|---|---|---|---|---|
| O Raio-X: lê o log do SAP de hora em hora, casos, lupa | ✅ | ✅ | ✅ OData | ✅ Fiori elements | 🟡 | ✅ | Os 41 testes das regras L (presos numa reserva) |
| Painel | ✅ | ✅ | 🟡 handler | ✅ | ✅ 7 + OPA | ✅ | Ainda não lê os objetos novos |
| IAs e agentes (e a Central) | ✅ | ✅ | 🟡 V4 + handler | ✅ | ✅ 12 + OPA | ✅ | — |
| Investigação | 🟡 | ✅ | 🟡 V4 + handler | ✅ | ✅ 14 + OPA | ✅ | O texto sai de fórmula; as tabelas sensíveis são lista fixa |
| Monitor | ✅ | ✅ | 🟡 handler | ✅ | ✅ 12 + OPA | ✅ | — |
| A tradução das telas (pt e en, 700 textos) | — | — | — | ✅ | — | ✅ | — |

### Os agentes e a instalação

| Peça | Back end | Dados | Serviço | Tela | Teste | Prova | Falta |
|---|---|---|---|---|---|---|---|
| O Investigador com uma LLM fora da SAP (caminho 1) | 🟡 | ✅ | 🟡 | 🟡 | ⬜ | ⬜ | Nunca rodou com modelo: falta a chave da Anthropic, que o Renato digita no `ZAIG_AG_CONTA` |
| O agente no S/4 pelo ISLM (caminho 2) | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | O laboratório: as notas (em andamento) e a conta BTP (passo do Renato) |
| Os outros cinco agentes | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | Depois do Investigador |
| O pacote ZAIG por transporte | ✅ | — | — | — | — | ✅ | — |
| O papel do launchpad com o nome ZAIG | ⬜ | — | — | — | — | — | Hoje se chama `ZRIEVO_RAIOX_FLP` (auditoria, item 7) |
| As sobras (R20, ZRIEVO, o `$TMP`) | — | 🟡 | — | — | — | — | Saem com o OK do Renato |

## O que está no radar, na sequência

| Passo | O que é | Back end | Dados | Serviço | Tela | EF | Onde está |
|---|---|---|---|---|---|---|---|
| 1. O produto confiável | Os itens 4, 6 e 7 da auditoria, mais o humano no registro | ⏳ | ✅ | — | — | [Auditoria](../docs/AUDITORIA_DE_PRODUTO.md) | Preso na reserva da porta; o papel do launchpad não começou |
| 2. O motor comum | As regras por classe e os oito objetos | ✅ | ✅ | ✅ | — | [Motor](EF_MOTOR_DE_REGRAS.md), [Objetos](EF_OS_OITO_OBJETOS.md) | Feito; falta o CA04 dos objetos e as telas de regra |
| 3. O sensor que só nós temos | "O QAS tem gente de verdade?" (Escudo LGPD) | ⬜ | ⬜ | ⬜ | ⬜ | A escrever | Não começou |
| 4. Um ciclo inteiro de ponta a ponta | O achado vira caso, pendência com dono, correção provada e evidência, com um aprovador quando houver ação | 🟡 | ✅ | ✅ | ⬜ | A escrever (a aprovação) | Os objetos já fazem o ciclo; faltam a aprovação e a tela |
| 5. Um cliente de verdade | A oferta, o ensaio, a primeira IA real pela porta | — | — | — | — | — | Depende do Renato |
| 6. As lentes e as áreas | As oito telas sobre os objetos: Torre de Controle, IA & Agentes (a conexão de IA, decidida), Guardrails, Raio-X, Central de Ação, Escudo LGPD, Cofre de Evidências e Cyber Security | — | — | ⬜ | ⬜ | A escrever, uma por tela | Não começou; cada tela nasce com OData, i18n e teste |

## A leitura

- **O back end e os dados estão na frente:** a maior parte das peças está ✅ nas duas camadas, com teste e prova.
- **A tela é a camada mais atrasada.** As quatro telas de hoje funcionam e estão traduzidas, mas são as antigas. Elas não mostram o caso, a pendência, a evidência nem o controle, que já existem por baixo.
- **O ⏳ é o Speed Up, não o produto.** Cinco peças estão prontas e não sobem por causa da reserva.
- **Os agentes são a única peça sem nenhuma prova.** Isso pede a chave.

## Histórico de versões

| Versão | Data | O que mudou |
|---|---|---|
| 1.0 | 26/11/2026 | A primeira matriz: o feito por camada, com a prova no S/4, e o radar pela sequência do norte |
| 1.1 | 26/11/2026 | Dois achados da rodada do atacante: o limite por dia não barrou o laço, e a IA dentro da política abriu caso |
| 1.2 | 26/11/2026 | O limite por dia: a porta estava certa; o atacante não repunha o limite da política de prova |
| 1.3 | 27/11/2026 | O 24/24 e a D3 conferidos; a lacuna da gravidade que sobe só pelo acumulado |
| 1.4 | 27/11/2026 | A gravidade do caso pela pior janela de 24 h corridas |
