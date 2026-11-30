# Categorias de dado e funções de IA: o código

O desenho está em [docs/REGRAS_DE_GOVERNANCA.md](../../docs/REGRAS_DE_GOVERNANCA.md), "As categorias de dado e as funções de IA". Pacote `ZAIG`, ordem `S4HK914348`.

| Arquivo | O que é |
|---|---|
| `zaig_categ.tabl.asddls` | As categorias (Dado de RH, Pagamento, Contábil, Credencial, Pessoal, Cadastro, Comercial, Código e configuração, Técnico, Sem categoria) |
| `zaig_cat_crit.tabl.asddls` | Os critérios: o critério (GRUPO, COMPONENTE, PACOTE, DOMINIO, ELEMENTO, CAMPO, ENTREGA, TIPO), o valor (aceita `*`), a categoria e a prioridade |
| `zaig_cat_exc.tabl.asddls` | As exceções da empresa: o objeto, a categoria, o motivo, quem e quando |
| `zaig_cat_cache.tabl.asddls` | O resultado guardado por 7 dias (limpo quando muda um critério ou uma exceção) |
| `zaig_funcao.tabl.asddls` | As funções de IA: as de fábrica e as da empresa (categorias com ferramentas, volume ou produção) |
| `zaig_perf_fun.tabl.asddls` | As funções do acesso de cada IA |
| `zcl_aig_categoria.clas.abap` | A classificadora (e os 11 testes ABAP Unit em `.testclasses`) |
| `zcl_aig_funcao.clas.abap` | As funções: o que a chamada exerce, o que o acesso libera, a combinação no dia |
| `zcl_aig_cat_instalar.clas.abap` | Instala o conteúdo de fábrica e migra as listas de tabelas para funções; pode rodar de novo |
| `zcl_aig_cat_prova.clas.abap` | A prova da amostra (F9): 30 objetos de verdade, com a categoria esperada e a conta ingênua para comparar |
| `zcl_aig_cat_ataque.clas.abap` | O atacante no modo DIA (24 tentativas) e duas leituras que só o acesso por categoria barra |

Também mudaram: `ZCL_AIG_REGRAS` (a regra por função), `ZCL_AIG_PORTA` (o acesso por categoria, o motivo `CATEGORIA_FORA_DO_ACESSO`, a categoria no registro) e os testes dela (29), `ZCL_AIG_FERRAMENTAS` (a busca filtra pela categoria), `ZAIG_CHAMADA` (o campo `CATEGORIA`), `ZAIG_REGRA` (`FUNCAO`), `ZAIG_RG_EMP` (`FUNCAO1`, `FUNCAO2`, `COND_AGENTE`), `ZCL_AIG_RG_API` e `ZCL_AIG_RG_HTTP` (as rotas novas), `ZCL_AIG_RG_INSTALAR` (sem o parâmetro TABELAS), `ZCL_AIG_GR_API` e `ZCL_AIG_GR_PORQUE` (o acesso por função; o "sensível" e a "área" vêm da categoria), `ZCL_AIG_POLITICA`, `ZCL_AIG_MON_PORQUE`, `ZCL_AIG_INV_ANOMALIA`, `ZCL_AIG_AG_ATACANTE` e `ZCL_AIG_AG_INSTALAR`, e os apps `ZAIG_REGRAS` e `ZAIG_GUARDRAILS`.

**A escrita presa no Speed Up:** a gravação da `ZCL_AIG_CATEGORIA` e da `ZCL_AIG_GR_PORQUE` pelo `sap.abap.object.write` ficou em intenção `partial` (o reconcile não existe para essa capacidade). O caminho que funciona é o `sap.abap.object.write-and-activate`, que tem outra chave de recurso.
