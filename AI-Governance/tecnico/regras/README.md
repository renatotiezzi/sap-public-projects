# Regras de governança: o código

O desenho e as decisões estão em [docs/REGRAS_DE_GOVERNANCA.md](../../docs/REGRAS_DE_GOVERNANCA.md). Pacote `ZAIG`, ordem `S4HK914348`.

| Arquivo | O que é |
|---|---|
| `zaig_regra.tabl.asddls` | O catálogo único do produto: P01 a P18 (a porta), L00 a L18 (o log, o Raio-X) e F01 (a IA por fora); `VIGIA` diz qual (P, L ou F), `GRAVIDADE` a das regras do log; `FUNCAO` é a função que a regra olha (P06, P08, P09, P10) |
| `zaig_rg_par.tabl.asddls` | Os parâmetros com o valor recomendado, das regras P e dos limiares do Raio-X (L01, L03, L04, L16, L17, L18); P06, P08, P09 e P10 não têm o TABELAS: olham a função |
| `zaig_rg_est.tabl.asddls` | O estado na empresa: ligada, efeito, parâmetros, quem e quando |
| `zaig_rg_modelo.tabl.asddls`, `zaig_modelo_rg.tabl.asddls` | Os modelos e as regras de cada um |
| `zaig_rg_exc.tabl.asddls` | As exceções por IA, com motivo e validade |
| `zaig_rg_emp.tabl.asddls` | As regras criadas pela empresa (E01...): uma ou duas funções (`FUNCAO1`, `FUNCAO2`), a IA (`COND_AGENTE`), o sistema, o horário e o volume |
| `zaig_rg_log.tabl.asddls` | O rastro de toda mudança |
| `zaig_rg_risco.tabl.asddls` | O alerta que não barrou (um por dia, IA e regra) |
| `zaig_rg_depara.tabl.asddls` | O de/para dos IDs antigos (25/11/2026): a origem (P = governança, L = Raio-X), o ID antigo e o novo |
| `zcl_aig_catalogo.clas.abap` | A camada única do catálogo: o ID de hoje para um ID gravado (`ID`), o nome (`TITULO`, `ROTULO`), o interruptor (`LIGADA`), os parâmetros (`PAR_I`), a exceção da IA ou do usuário (`ISENTA`) e os códigos antigos para o WHERE (`CODIGOS`); todos os apps passam por ela |
| `zcl_aig_rg_unico_prova.clas.abap`, `zcl_aig_rg_unico_atq.clas.abap` | A prova do catálogo único (o catálogo, o de/para, o histórico lido com o ID novo) e o atacante nos modos DIA e REGRAS, com o ID gravado |
| `zcl_aig_regras.clas.abap` | O motor que a porta (`ZCL_AIG_PORTA`) chama antes da ferramenta, depois da resposta e depois do registro |
| `zcl_aig_rg_instalar.clas.abap` | Carrega o catálogo e os modelos; roda de novo sem apagar a escolha da empresa |
| `zcl_aig_rg_api.clas.abap`, `zcl_aig_rg_http.clas.abap` | O serviço SICF `/sap/bc/zaig/regras` do app; desde 25/11 também `categorias`, `classificar?objeto=`, `excecao_categoria` e `funcao` |
| `zcl_aig_rg_publicar.clas.abap` | O nó SICF, o índice UI5 e o atalho e o tile no catálogo `ZAIG_GOVERNANCA` |
| `zcl_aig_rg_prova.clas.abap` | A prova: o atacante no modo `REGRAS` |
| `zcl_aig_rg_sonda.clas.abap` | A próxima chamada depois de mudar uma regra na tela |
| `app/` | O app UI5 `ZAIG_REGRAS` (intent `#AigRegras-manage`), com as abas Regras, Funções de IA e Categorias de dado; `node app/preload.js` regera o `Component-preload.js` |

Também mudaram por causa das regras:
- `ZCL_AIG_PORTA` (e os testes dela, agora 27);
- `ZAIG_CHAMADA`, com o campo `regra`;
- `ZCL_AIG_POLITICA`, com a frase do motivo `REGRA_DE_GOVERNANCA`;
- `ZCL_AIG_AG_ATACANTE`, com o modo `REGRAS` e o ID da regra no "veio".

`ZCL_AIG_RG_FLP_VER` só leu o tile da Investigação, que serviu de modelo; ela fica no SAP sem uso.

**25/11/2026, categorias e funções:** nenhuma regra olha lista de tabelas. A categoria do alvo vem da `ZCL_AIG_CATEGORIA` e as funções da `ZCL_AIG_FUNCAO` (o código em [tecnico/categorias](../categorias/README.md)). O assistente "Criar uma regra" escolhe uma ou duas funções, o contexto e o efeito; a E01 virou "Comercial fora do expediente" (Ler comercial, 20h às 7h, alerta).

**25/11/2026, catálogo único** ([REGRAS_DE_GOVERNANCA.md](../../docs/REGRAS_DE_GOVERNANCA.md), "Um catálogo só"): as regras do Raio-X entraram na `ZAIG_REGRA` (L00 a L18) e a R19 virou a F01. O motor da porta aplica só as P (e as E); o do Raio-X (`ZCL_AIG_RX_REGRAS`) lê o interruptor e os limiares do catálogo e grava o ID L; o `ZCL_AIG_BLOQUEIO` é a F01. O histórico com o ID antigo continua gravado como estava: a `ZCL_AIG_CATALOGO=>ID` e a view `ZAIG_RX_I_ACHN` traduzem.
