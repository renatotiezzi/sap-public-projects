# O Raio-X como produto dentro do SAP: o app e a proteção contra engenharia reversa

> Desde 25/11/2026 as regras do Raio-X estão no catálogo único com o ID **L** (L00 a L18; eram R0 a R18, o mesmo número): o de/para está em [REGRAS_DE_GOVERNANCA.md](REGRAS_DE_GOVERNANCA.md), "Um catálogo só". Este documento já usa o ID novo; os arquivos de rodada guardados em `tecnico/raiox-s4/rodadas/` ficam com o ID do dia.

Entregável: A008

O Raio-X é um produto da RIEVO que roda dentro do SAP do cliente. O usuário abre um app Fiori no FLP, nunca uma página de fora. Este documento é o plano para chegar lá e para que nenhuma consultoria consiga copiar o produto e vendê-lo como seu. É uma proposta: nada daqui foi construído.

## 1. O que existe hoje

- **No S/4 da RIEVO, como objetos Z soltos:** o motor (`ZCL_RIEVO_RAIOX`), o relatório (`ZRIEVO_RAIOX`, em SA38 ou em job, com a lista no spool) e o teste (`ZRIEVO_RAIOX_TESTE`).
- **Sem app no FLP:** não há tile nem app Fiori.
- **Sem proteção:** qualquer pessoa com acesso de desenvolvedor no sistema lê o código no SE24 ou no ADT, inclusive as regras.

## 2. O limite que não muda

**Código ABAP instalado no sistema do cliente pode ser lido.** O SAP não tem um jeito suportado de esconder o código de um programa ABAP. Os truques para ocultar o código não são suportados, quebram em upgrades e um consultor experiente os desfaz. Eles não entram no produto.

O que o SAP oferece de verdade:

| Mecanismo | Protege contra | Não protege contra |
|---|---|---|
| **Namespace próprio** (`/RIEVO/`), reservado na SAP | alteração: no sistema do cliente, o objeto só muda com chave de reparo | leitura do código |
| **Add-on pelo SAP Add-On Assembly Kit (AAK)**, instalado pela SAINT | instalação pirata ou montada à mão; dá versão, upgrade e suporte de produto | leitura do código |
| **Chave de licença assinada**, presa ao número de instalação e ao SID | uso sem contrato e cópia para outro cliente | quem reescreve a parte que confere a chave |
| **Contrato (EULA)** com cláusula contra engenharia reversa | a consultoria que copia e vende: vira caso jurídico | a cópia em si |
| **Código fora do sistema do cliente** (serviço da RIEVO) | leitura: o cliente nunca recebe o código | nada; o custo é a dependência do serviço |

Conclusão: "o máximo possível dentro do SAP" e "à prova de engenharia reversa" só convivem quando **a casca fica no SAP do cliente e o miolo fica num sistema SAP da RIEVO**.

## 3. A proposta: a casca no cliente e o miolo na RIEVO

| Parte | Onde roda | O que é | Precisa esconder? |
|---|---|---|---|
| **O coletor** | S/4 do cliente, em `/RIEVO/` | Lê o que o S/4 já registra (SAL, estatística, usuários) e manda só os metadados: usuário, IP, hora, tipo do acesso e caminho técnico. Nenhum dado de negócio | Não: é leitura de API standard, sem segredo |
| **O app no FLP** | S/4 do cliente, em `/RIEVO/` | App Fiori elements (RAP) com os achados, o dossiê e o pedido da lupa; tile no FLP do cliente | Não: é a tela |
| **Os achados** | S/4 do cliente | Gravados lá, para a auditoria do cliente e para o app | Não |
| **O motor de regras** | Sistema SAP da RIEVO: SAP BTP ABAP Environment, multi-tenant | As regras, os limites calibrados, a lista de padrões de ataque, a ligação dos sub-registros e a pontuação | **Sim: é o produto.** O cliente assina o serviço e nunca recebe o código |
| **A licença** | Os dois | O motor só responde a cliente com contrato, e o coletor só funciona com a chave assinada | — |

Por que o BTP ABAP Environment:
- continua sendo SAP, com ABAP, RAP e Fiori; o mesmo código de hoje migra quase inteiro;
- é o caminho oficial da SAP para parceiro vender um produto ABAP como serviço (SaaS);
- o código fica no sistema da RIEVO, invisível para o cliente.

**O que o cliente tem de aceitar:** os metadados de acesso saem do S/4 para o serviço da RIEVO. É o mesmo tipo de dado que um SIEM recebe; nenhum dado de negócio sai. [A ESCLARECER: se algum cliente exigir que nada saia do S/4, ele fica com o motor instalado no próprio sistema (a "edição on-premise"), e a proteção vira só namespace, licença e contrato.]

## 4. As fases

### Fase 1: o app no FLP do S/4 da RIEVO (o que foi pedido agora)

O app lê o motor de hoje, sem tabela nova:
- **Uma entidade customizada RAP** (CDS custom entity): a consulta chama `ZCL_RIEVO_RAIOX=>executar` no momento da leitura.
- **Um serviço OData V4**, publicado pelo service binding.
- **Um app Fiori elements** (lista e detalhe), com filtros de data, hora, usuário e gravidade.
- **Uma ação "Lupa":** abre o dossiê do usuário e mostra o pedido do filtro do SAL.
- **Um tile no FLP**, num catálogo e num grupo da RIEVO.

Antes de construir:
- conferir se o FLP do S/4 da RIEVO está ativo (`/sap/bc/ui2/flp`);
- conferir se o usuário `RXTIEZZI` tem os papéis para publicar o app e criar o tile.

Fica pronto quando o tile abre no FLP e mostra os achados da última rodada.

**Onde está (13/11/2026, 10h40):**
- **Pronto no S/4:**
  - `ZI_RIEVO_RAIOX_ACHADO` e `ZI_RIEVO_RAIOX_DOSSIE`, as duas CDS custom entity, sem tabela;
  - `ZCL_RIEVO_RAIOX_QUERY`, a classe que roda o motor na janela pedida;
  - o serviço `ZUI_RIEVO_RAIOX_O2`, OData V2, publicado. O V4 ficou de fora porque o S/4 não anuncia a rota de publicação dele;
  - o app Fiori elements `ZRIEVO_RAIOX`, publicado no repositório UI5.
- **A prova:** o teste `APP_MOSTRA_OS_ACHADOS` chama o serviço de dentro do S/4. Ele devolveu os 4 achados do `RXTIEZZI` (L10 17 vezes, L11, L13 e L14) e um dossiê de 459 linhas.
- **Falta:** o tile no FLP (catálogo, target mapping `RievoRaioX-display` e a página ou grupo) e abrir o app pelo tile. Os dois pedem o navegador logado no S/4.

### Fase 2: o produto pronto para homologar, sem homologar

**A decisão (13/11/2026):** a primeira versão é um produto da RIEVO **sem a homologação da SAP**, mas construído pronto para homologar. O custo da homologação e do programa de parceiros se avalia depois, quando houver cliente pagando.

O que não depende da SAP e entra já:
- **o pacote do produto**, com todos os objetos juntos;
- **a classe da licença**, a chave assinada pela RIEVO e presa ao número de instalação e ao SID;
- **o contrato** com a cláusula contra engenharia reversa;
- **a entrega por ordem de transporte**, ou pelo abapGit, num namespace do cliente ou no `Z`.

O que fica para quando compensar:
- **o namespace `/RIEVO/` reservado na SAP**, que impede o cliente de alterar o código;
- **o add-on pelo AAK**, que pede o SAP PartnerEdge (modelo Build);
- **a certificação da SAP.**

O código já nasce com os nomes e a estrutura que uma migração para `/RIEVO/` pede, para que ela seja um renome e não uma reescrita.

#### Em execução (18/11/2026): o que sai sem custo

O Renato pediu: "pode aplicar tudo que for sem custo".

**O limite, dito com todas as letras:** nada do que sai agora impede alguém com acesso de desenvolvedor no S/4 do cliente de abrir a classe e ler o código. O que sai agora faz três coisas:
- **a cópia não roda sem a chave:** para usar a cópia, o copiador tem de achar e reescrever a conferência;
- **a cópia é rastreável:** cada entrega leva uma marca única, e a cópia que aparecer em outro lugar diz de qual cliente saiu;
- **a cópia é caso jurídico:** pelo contrato.

Só o miolo fora do cliente (a fase 3) impede a leitura, e ele tem custo.

| Passo | O que é | Estado |
|---|---|---|
| 1. O pacote | `ZRIEVO_RAIOX` (componente `HOME`, camada `ZS4H`), com ordem de transporte, no lugar do `$TMP` | **feito em 18/11:** o pacote e 21 objetos na ordem `S4HK914263` (tarefa `S4HK914264`), pelo ajudante `ZCL_RIEVO_EMPACOTAR`; o app conferido depois da mudança (1.822 achados) |
| 2. As sobras | apagar os ajudantes e o app V2 antigo, para o produto ter só o que é do produto | pede a aprovação do Renato no Speed Up desktop |
| 3. A licença | a classe `ZCL_RIEVO_RAIOX_LICENCA`, a tabela `ZRIEVO_LICENCA` e o programa `ZRIEVO_RAIOX_LICENCA` (o cliente instala a chave por um arquivo .txt); sem licença válida, a coleta e o relatório `ZRIEVO_RAIOX` não rodam | **feito em 18/11** (detalhe abaixo) |
| 4. A marca d'água | a constante `c_marca` da classe da licença, uma por entrega; a chave do cliente traz a mesma marca, e a chave de outra entrega é recusada | **feito em 18/11:** o laboratório usa `RIEVO-LAB-0001` |

**Como a licença funciona (18/11/2026):**
- **A chave** é o texto `RIEVO-RAIOX|v1|cliente=…|instalacao=…|sid=…|validade=AAAAMMDD|marca=…`, assinado em PKCS#7 com a chave privada RSA 3072 da RIEVO.
- **Quem gera:** `tecnico/licenca/gerar_licenca.py`, na máquina da RIEVO.
- **Onde fica a chave privada:** fora do repositório, em `%USERPROFILE%\.rievo\licenca\`.
- **Como o S/4 confere:**
  - usa o SSF do próprio SAP, contra um PSE de conferência montado na hora só com o certificado público da RIEVO, que vai dentro da classe;
  - esse PSE é um arquivo temporário em `DIR_TEMP`, apagado logo depois;
  - a STRUST do cliente não é tocada.
- **O que a classe exige, além da assinatura:** o número de instalação (`SLIC_GET_LICENCE_NUMBER`), o SID, a validade e a marca da entrega.
- **A prova no S/4 da RIEVO**, pela sonda `ZCL_RIEVO_LICENCA_SONDA`:

  | Caso | Resultado |
  |---|---|
  | Sem licença instalada | recusada |
  | A chave do laboratório (instalação `0020973751`, `S4H`, até 31/12/2027) | **aceita e instalada** |
  | Outra instalação | recusada |
  | Vencida | recusada |
  | Marca de outra entrega | recusada |
  | Assinada por outra chave com o mesmo nome "RIEVO" | recusada (SSF 22) |

  Antes, sem o PSE de conferência, o SSF devolvia o mesmo código para a chave certa e para a adulterada; por isso o PSE próprio.
- **Passo do Renato:** guardar uma cópia da pasta `%USERPROFILE%\.rievo\licenca\` num cofre. Perdida a chave privada, nenhuma licença nova pode ser gerada para as entregas já feitas.
- **O limite continua:** quem lê o código pode tirar a conferência. A licença impede o uso sem esse trabalho e dá a prova do contrato; não impede a leitura.
| 5. O contrato | a cláusula contra engenharia reversa e o registro no INPI | passo da RIEVO com o advogado |

#### O que estava antes nesta fase (de referência)

- **O namespace:** reservar `/RIEVO/` na SAP, um passo da RIEVO como parceira.
- **A migração:** passar os objetos de `Z*` para `/RIEVO/`.
- **A licença:** uma classe que confere a chave assinada pela RIEVO, presa ao número de instalação e ao SID; sem a chave, o app mostra só o aviso de licença.
- **O pacote:** gerar o add-on pelo AAK.

O AAK pede a adesão da RIEVO ao programa de parceiros da SAP (SAP PartnerEdge, modelo Build). [A ESCLARECER: a RIEVO já é parceira SAP?]

### Fase 3: o miolo sai do cliente

- **O motor** sobe no BTP ABAP Environment da RIEVO.
- **O coletor e o app** ficam no cliente; o coletor manda os metadados e recebe os achados.
- **O que fica no cliente** é só a casca: o coletor, a tela e a conferência da licença. O que vale dinheiro (as regras, a calibração e os padrões novos de ataque que o laboratório do Speed Up descobre) fica na RIEVO e é atualizado sem o cliente instalar nada.

## 5. O que protege de verdade, além do código

- **A atualização contínua das regras:** quem copiar a versão de hoje fica com regras velhas. O laboratório (o Speed Up atacando, com rodadas gravadas) gera regras novas que só os assinantes recebem.
- **O contrato:** a cláusula contra engenharia reversa, mais a marca e o registro do software no INPI, dão o caminho jurídico.
- **O que não se copia lendo código:** a calibração por cliente e o histórico de ataques de cada um.

## 6. Decisões que dependem do Renato

- [A ESCLARECER: começar pela fase 1 agora, com o app no FLP do S/4 da RIEVO sobre os objetos Z de hoje?]
- [A ESCLARECER: o desenho das fases 2 e 3, com a casca no cliente e o motor no BTP da RIEVO, serve, sabendo que os metadados de acesso saem do S/4?]
- [A ESCLARECER: a RIEVO já tem, ou vai pedir, o namespace `/RIEVO/` e a adesão ao programa de parceiros da SAP?]

## Histórico de versões

| Versão | Data | O que mudou |
|---|---|---|
| 1.0 | 13/11/2026 | O plano: o app no FLP, o produto em `/RIEVO/` e o motor fora do cliente, contra a engenharia reversa |
