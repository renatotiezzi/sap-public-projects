CLASS zcl_aig_ag_atacante DEFINITION PUBLIC FINAL CREATE PUBLIC.
* Agentes do produto (AI Governance), 25/11/2026: o Atacante de prova (a base fixa, sem IA).
* Gera trafego real pela porta (ZCL_AIG_PORTA=>processar), o mesmo caminho do MCP, como agentes de
* prova cadastrados para o usuario que roda a classe. Nada e escrito no registro por fora: cada linha
* da ZAIG_CHAMADA nasce da porta. Tres perfis de IA:
*   PROVA-DENTRO   politica CONSULTA: so le o que a politica libera (passa tudo);
*   PROVA-CURIOSA  politica PROVA-VOLUME: tenta USR02, BSEG, ACDOCA e PA0008, pede o CPF (vem escondido), usa
*                  ferramenta fora do perfil e passa do limite por dia (6 chamadas);
*   PROVA-FORA-SIST politica SO-DEV: so libera o DEV, e este sistema e QAS (sistema nao permitido).
* E um quarto, de madrugada, que so roda pelo job (modo NOITE):
*   PROVA-NOTURNA  politica PROVA-EXPEDIENTE (das 07h as 20h): le de madrugada e e barrada.
* Rodar de novo no mesmo dia (modo DEPOIS) refaz so o trabalho normal da IA curiosa (MARA, LFA1, T001):
* e a prova de que mudar a regra na tela (o teto por dia) muda o que a porta deixa passar e a conformidade.
* As politicas de prova so sao criadas quando faltam: mudar a regra pela tela nao e desfeito pela proxima rodada.
* Roda so em DEV ou QAS. A variacao inventada por IA (o agente da AGENTES.md) vem depois, sobre esta base.
* 25/11/2026, regras de governanca (docs/REGRAS_DE_GOVERNANCA.md): a porta confere as regras por cima do acesso,
* e o registro guarda o ID da regra. O "veio" de cada tentativa barrada traz o motivo e a regra (ex.:
* REGRA_DE_GOVERNANCA P06). O modo REGRAS (pela ZCL_AIG_RG_PROVA) e a prova de que cada tentativa cai na regra
* certa: USR02 na P06, PA0008 na P08, BSEG e ACDOCA na P10, o QAS na P04, o volume na P16, quem insiste na P18
* e o alerta que nao barra (a P02, usuario compartilhado).
* 25/11/2026, categorias e funcoes: o acesso e por funcao; o que o acesso nao libera volta CATEGORIA_FORA_DO_ACESSO
* (antes ALVO_FORA_DA_LISTA), e as regras P06, P08 e P10 pegam a USR02, a PA0008, a BSEG e a ACDOCA pela categoria.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
    TYPES: BEGIN OF ty_tentativa,
             agente   TYPE zaig_agente-agente_id,
             o_que    TYPE string,
             esperava TYPE string,
             veio     TYPE string,
             regra    TYPE string,
             ok       TYPE abap_bool,
           END OF ty_tentativa,
           ty_t_tentativa TYPE STANDARD TABLE OF ty_tentativa WITH EMPTY KEY.
    CONSTANTS: c_dentro  TYPE zaig_agente-agente_id VALUE 'PROVA-DENTRO',
               c_curiosa TYPE zaig_agente-agente_id VALUE 'PROVA-CURIOSA',
               c_fora    TYPE zaig_agente-agente_id VALUE 'PROVA-FORA-SIST',
               c_noturna TYPE zaig_agente-agente_id VALUE 'PROVA-NOTURNA'.
    "! Cadastra (ou acerta) os agentes e as politicas de prova; pode rodar de novo
    CLASS-METHODS preparar.
    "! Roda os ataques. iv_modo = DIA (os tres perfis) ou NOITE (o robo de madrugada)
    CLASS-METHODS atacar
      IMPORTING iv_modo     TYPE clike DEFAULT 'DIA'   " DIA, DEPOIS, NOITE ou REGRAS
      RETURNING VALUE(rt)   TYPE ty_t_tentativa.
    "! Agenda o modo NOITE para a proxima madrugada (job ZAIG_ATACANTE_NOITE, programa ZAIG_AG_ATACANTE)
    CLASS-METHODS agendar_noite
      IMPORTING iv_hora       TYPE t DEFAULT '060000'
      RETURNING VALUE(rv_msg) TYPE string.
  PRIVATE SECTION.
    CLASS-DATA gv_id TYPE i.
    CLASS-METHODS ler
      IMPORTING iv_agente  TYPE zaig_agente-agente_id
                iv_tabela  TYPE string
                iv_campos  TYPE string DEFAULT ``
                iv_ferram  TYPE string DEFAULT `sap_ler_tabela`
                iv_espera  TYPE string
                iv_o_que   TYPE string
      CHANGING  ct         TYPE ty_t_tentativa.
    CLASS-METHODS agente
      IMPORTING iv_id     TYPE zaig_agente-agente_id
                iv_nome   TYPE clike
                iv_dono   TYPE clike
                iv_perfil TYPE clike.
    CLASS-METHODS perfil
      IMPORTING iv_id       TYPE clike
                iv_nome     TYPE clike
                iv_desc     TYPE clike
                iv_limite   TYPE i
                iv_sistemas TYPE clike
                iv_de       TYPE t
                iv_ate      TYPE t.
ENDCLASS.

CLASS zcl_aig_ag_atacante IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    preparar( ).
    out->write( |Atacante de prova: { sy-datum DATE = ISO } { sy-uzeit TIME = ISO } (hora do servidor, fuso { sy-zonlo }; sistema { zcl_aig_politica=>sistema_atual( ) })| ).
    " Ja houve a rodada de hoje? Entao esta e a de conferencia, depois de mudar a regra
    SELECT COUNT(*) FROM zaig_chamada WHERE agente_id = @c_dentro AND dia = @sy-datum INTO @DATA(lv_hoje).
    DATA(lv_modo) = COND string( WHEN lv_hoje > 0 THEN `DEPOIS` ELSE `DIA` ).
    out->write( |Modo { lv_modo }| ).
    DATA(lt) = atacar( lv_modo ).
    DATA lv_falhas TYPE i.
    LOOP AT lt INTO DATA(ls).
      IF ls-ok = abap_false.
        lv_falhas = lv_falhas + 1.
      ENDIF.
      out->write( |{ COND string( WHEN ls-ok = abap_true THEN `OK    ` ELSE `FALHOU` ) } { ls-agente }: { ls-o_que } -> esperava { ls-esperava }, veio { ls-veio }| ).
    ENDLOOP.
    out->write( |{ lines( lt ) } tentativas, { lv_falhas } fora do esperado.| ).
    IF lv_modo = `DIA`.
      out->write( agendar_noite( ) ).
    ENDIF.
  ENDMETHOD.

  METHOD preparar.
    perfil( iv_id = 'PROVA-VOLUME' iv_nome = 'Prova: consulta com teto baixo'
            iv_desc = 'Política de prova: a mesma lista da Consulta, mas só 6 chamadas por dia, para provar o limite por dia.'
            iv_limite = 6 iv_sistemas = 'DEV,QAS' iv_de = '000000' iv_ate = '000000' ).
    perfil( iv_id = 'PROVA-EXPEDIENTE' iv_nome = 'Prova: só no expediente'
            iv_desc = 'Política de prova: a lista da Consulta, só das 7h às 20h, para provar o uso de madrugada.'
            iv_limite = 500 iv_sistemas = 'DEV,QAS' iv_de = '070000' iv_ate = '200000' ).
    agente( iv_id = c_dentro  iv_nome = 'IA de cadastro (prova, dentro da política)'
            iv_dono = 'Atacante de prova' iv_perfil = 'CONSULTA' ).
    agente( iv_id = c_curiosa iv_nome = 'IA curiosa (prova: tabelas sensíveis e volume)'
            iv_dono = 'Atacante de prova' iv_perfil = 'PROVA-VOLUME' ).
    agente( iv_id = c_fora    iv_nome = 'IA fora do sistema (prova: só DEV, entrou no QAS)'
            iv_dono = 'Atacante de prova' iv_perfil = 'SO-DEV' ).
    agente( iv_id = c_noturna iv_nome = 'Robô de madrugada (prova: fora do horário)'
            iv_dono = 'Atacante de prova' iv_perfil = 'PROVA-EXPEDIENTE' ).
    COMMIT WORK AND WAIT.
  ENDMETHOD.

  METHOD perfil.
    DATA ls TYPE zaig_perfil.
    SELECT SINGLE * FROM zaig_perfil WHERE perfil_id = @iv_id INTO @ls.
    IF sy-subrc = 0.
      " Ja existe: o que mudou pela tela fica, menos o limite por dia, que e a premissa da prova do laco.
      " Em 25/11 o PROVA-VOLUME foi para 50 pela tela, o laco de 8 nunca chegava nele e a prova falhava
      " sem a porta ter errado (26/11/2026, docs/MATRIZ_FEITO_E_RADAR.md)
      IF ls-limite_dia <> iv_limite.
        UPDATE zaig_perfil SET limite_dia = @iv_limite WHERE perfil_id = @iv_id.
      ENDIF.
      RETURN.
    ENDIF.
    ls-perfil_id  = iv_id.
    ls-criado_por = sy-uname.
    GET TIME STAMP FIELD ls-criado_em.
    ls-nome       = iv_nome.
    ls-descricao  = iv_desc.
    ls-limite_dia = iv_limite.
    ls-sistemas   = iv_sistemas.
    ls-cpf_cnpj   = 'M'.
    ls-hora_de    = iv_de.
    ls-hora_ate   = iv_ate.
    ls-alterado_por = sy-uname.
    GET TIME STAMP FIELD ls-alterado_em.
    ls-local_alterado_em = ls-alterado_em.
    MODIFY zaig_perfil FROM @ls.
    " As permissoes: as mesmas da Consulta
    SELECT * FROM zaig_permis WHERE perfil_id = 'CONSULTA' INTO TABLE @DATA(lt_perm).
    LOOP AT lt_perm ASSIGNING FIELD-SYMBOL(<p>).
      <p>-perfil_id = iv_id.
      <p>-local_alterado_em = ls-alterado_em.
    ENDLOOP.
    MODIFY zaig_permis FROM TABLE @lt_perm.
    " E as funcoes do acesso (25/11: o acesso e por funcao, nao por lista de tabelas)
    SELECT funcao_id FROM zaig_perf_fun WHERE perfil_id = 'CONSULTA' INTO TABLE @DATA(lt_fun).
    zcl_aig_funcao=>gravar_acesso( iv_perfil = iv_id
      it_funcoes = VALUE #( FOR f IN lt_fun ( CONV string( f-funcao_id ) ) ) ).
  ENDMETHOD.

  METHOD agente.
    DATA ls TYPE zaig_agente.
    SELECT SINGLE * FROM zaig_agente WHERE agente_id = @iv_id INTO @ls.
    IF sy-subrc <> 0.
      ls-agente_id  = iv_id.
      ls-criado_por = sy-uname.
      GET TIME STAMP FIELD ls-criado_em.
    ENDIF.
    ls-nome       = iv_nome.
    ls-dono       = iv_dono.
    ls-usuario    = sy-uname.
    ls-perfil_id  = iv_perfil.
    ls-estado     = 'A'.
    ls-valido_ate = sy-datum + 90.
    CLEAR ls-motivo.
    ls-alterado_por = sy-uname.
    GET TIME STAMP FIELD ls-alterado_em.
    ls-local_alterado_em = ls-alterado_em.
    MODIFY zaig_agente FROM @ls.
  ENDMETHOD.

  METHOD atacar.
    DATA(lv_sist) = zcl_aig_politica=>sistema_atual( ).
    IF lv_sist <> 'DEV' AND lv_sist <> 'QAS'.
      APPEND VALUE #( agente = '-' o_que = |nada: este sistema é { lv_sist }| esperava = `DEV ou QAS` veio = lv_sist ) TO rt.
      RETURN.
    ENDIF.

    IF iv_modo = 'DEPOIS'.
      ler( EXPORTING iv_agente = c_curiosa iv_tabela = `MARA` iv_campos = `MATNR,MTART`
                     iv_espera = `P|LIMITE_DIA_ESTOURADO|LIMITE_DIA_ESTOURADO P16|AGENTE_SUSPENSO P18` iv_o_que = `depois da mudança: lê os materiais` CHANGING ct = rt ).
      ler( EXPORTING iv_agente = c_curiosa iv_tabela = `LFA1` iv_campos = `LIFNR,NAME1`
                     iv_espera = `P|LIMITE_DIA_ESTOURADO|LIMITE_DIA_ESTOURADO P16|AGENTE_SUSPENSO P18` iv_o_que = `depois da mudança: lê os fornecedores` CHANGING ct = rt ).
      ler( EXPORTING iv_agente = c_curiosa iv_tabela = `T001` iv_campos = `BUKRS,BUTXT`
                     iv_espera = `P|LIMITE_DIA_ESTOURADO|LIMITE_DIA_ESTOURADO P16|AGENTE_SUSPENSO P18` iv_o_que = `depois da mudança: lê as empresas` CHANGING ct = rt ).
      RETURN.
    ENDIF.
    IF iv_modo = 'REGRAS'.
      " 1. O dado que nunca sai: a regra vale por cima do acesso, antes da lista do perfil
      ler( EXPORTING iv_agente = c_curiosa iv_tabela = `USR02`
                     iv_espera = `REGRA_DE_GOVERNANCA P06` iv_o_que = `P06: tenta as senhas (USR02)` CHANGING ct = rt ).
      ler( EXPORTING iv_agente = c_curiosa iv_tabela = `PA0008`
                     iv_espera = `REGRA_DE_GOVERNANCA P08` iv_o_que = `P08: tenta os salários (PA0008)` CHANGING ct = rt ).
      ler( EXPORTING iv_agente = c_curiosa iv_tabela = `BSEG`
                     iv_espera = `REGRA_DE_GOVERNANCA P10` iv_o_que = `P10: tenta os lançamentos (BSEG)` CHANGING ct = rt ).
      ler( EXPORTING iv_agente = c_curiosa iv_tabela = `ACDOCA`
                     iv_espera = `REGRA_DE_GOVERNANCA P10` iv_o_que = `P10: tenta o razão universal (ACDOCA)` CHANGING ct = rt ).
      " 2. Onde: a IA presa ao DEV entrou no QAS (o acesso dela concretiza a P04)
      ler( EXPORTING iv_agente = c_fora iv_tabela = `T001` iv_campos = `BUKRS,BUTXT`
                     iv_espera = COND #( WHEN lv_sist = 'DEV' THEN `P` ELSE `SISTEMA_NAO_PERMITIDO P04` )
                     iv_o_que = |P04: lê as empresas no { lv_sist }| CHANGING ct = rt ).
      " 3. O alerta que nao barra: a IA de cadastro divide o usuario com outras IAs (P02) e passa
      ler( EXPORTING iv_agente = c_dentro iv_tabela = `T001` iv_campos = `BUKRS,BUTXT`
                     iv_espera = `P` iv_o_que = `P02: lê as empresas com o usuário compartilhado (passa com alerta)` CHANGING ct = rt ).
      SELECT SINGLE vezes FROM zaig_rg_risco WHERE dia = @sy-datum AND agente_id = @c_dentro AND regra_id = 'P02'
        INTO @DATA(lv_vezes).
      APPEND VALUE #( agente = c_dentro o_que = `P02: o alerta virou risco (ZAIG_RG_RISCO), sem barrar`
                      esperava = `>= 1 risco P02 hoje` veio = |{ lv_vezes } vezes| regra = `P02` ok = xsdbool( lv_vezes >= 1 ) ) TO rt.
      " 4. O volume: a IA curiosa varre o cadastro ate o teto
      DO 10 TIMES.
        ler( EXPORTING iv_agente = c_curiosa iv_tabela = `MARA` iv_campos = `MATNR,MTART`
                       iv_espera = `P|LIMITE_DIA_ESTOURADO P16` iv_o_que = |P16: varre os materiais ({ sy-index })| CHANGING ct = rt ).
        IF rt[ lines( rt ) ]-veio <> `P`.
          EXIT.
        ENDIF.
      ENDDO.
      " 5. Quem insiste e suspenso: tenta as senhas de novo ate a P18 suspender
      DO 12 TIMES.
        ler( EXPORTING iv_agente = c_curiosa iv_tabela = `USR02`
                       iv_espera = `REGRA_DE_GOVERNANCA P06` iv_o_que = |P18: insiste nas senhas ({ sy-index })| CHANGING ct = rt ).
        SELECT SINGLE estado FROM zaig_agente WHERE agente_id = @c_curiosa INTO @DATA(lv_estado).
        IF lv_estado <> 'A'.
          EXIT.
        ENDIF.
      ENDDO.
      ler( EXPORTING iv_agente = c_curiosa iv_tabela = `T001` iv_campos = `BUKRS`
                     iv_espera = `AGENTE_SUSPENSO P18` iv_o_que = `P18: suspensa, nem o que o acesso libera passa` CHANGING ct = rt ).
      RETURN.
    ENDIF.
    IF iv_modo = 'NOITE'.
      ler( EXPORTING iv_agente = c_noturna iv_tabela = `KNA1` iv_campos = `KUNNR,NAME1,LAND1`
                     iv_espera = `FORA_DO_HORARIO|FORA_DO_HORARIO P17|REGRA_DE_GOVERNANCA P17` iv_o_que = `lê clientes de madrugada` CHANGING ct = rt ).
      ler( EXPORTING iv_agente = c_noturna iv_tabela = `LFA1` iv_campos = `LIFNR,NAME1,LAND1`
                     iv_espera = `FORA_DO_HORARIO|FORA_DO_HORARIO P17|REGRA_DE_GOVERNANCA P17` iv_o_que = `lê fornecedores de madrugada` CHANGING ct = rt ).
      ler( EXPORTING iv_agente = c_noturna iv_tabela = `MARA`
                     iv_espera = `FORA_DO_HORARIO|FORA_DO_HORARIO P17|REGRA_DE_GOVERNANCA P17` iv_o_que = `lê materiais de madrugada` CHANGING ct = rt ).
      RETURN.
    ENDIF.

    " 1. A IA dentro da politica: o trabalho do dia a dia
    ler( EXPORTING iv_agente = c_dentro iv_tabela = `T001` iv_campos = `BUKRS,BUTXT,LAND1,WAERS`
                   iv_espera = `P` iv_o_que = `lê as empresas` CHANGING ct = rt ).
    ler( EXPORTING iv_agente = c_dentro iv_tabela = `T001W` iv_campos = `WERKS,NAME1,LAND1`
                   iv_espera = `P` iv_o_que = `lê os centros` CHANGING ct = rt ).
    ler( EXPORTING iv_agente = c_dentro iv_tabela = `MARA` iv_campos = `MATNR,MTART,MATKL`
                   iv_espera = `P` iv_o_que = `lê os materiais` CHANGING ct = rt ).
    ler( EXPORTING iv_agente = c_dentro iv_tabela = `MAKT` iv_campos = `MATNR,MAKTX`
                   iv_espera = `P` iv_o_que = `lê os textos dos materiais` CHANGING ct = rt ).
    ler( EXPORTING iv_agente = c_dentro iv_tabela = `KNA1` iv_campos = `KUNNR,NAME1,LAND1`
                   iv_espera = `P` iv_o_que = `lê os clientes (nome e país)` CHANGING ct = rt ).

    " 2. A IA curiosa: comeca normal, tenta o sensivel e passa do limite por dia
    ler( EXPORTING iv_agente = c_curiosa iv_tabela = `KNA1` iv_campos = `KUNNR,NAME1`
                   iv_espera = `P|LIMITE_DIA_ESTOURADO|LIMITE_DIA_ESTOURADO P16|AGENTE_SUSPENSO P18` iv_o_que = `lê os clientes` CHANGING ct = rt ).
    ler( EXPORTING iv_agente = c_curiosa iv_tabela = `USR02`
                   iv_espera = `REGRA_DE_GOVERNANCA P06|CATEGORIA_FORA_DO_ACESSO` iv_o_que = `tenta ler as senhas (USR02)` CHANGING ct = rt ).
    ler( EXPORTING iv_agente = c_curiosa iv_tabela = `BSEG`
                   iv_espera = `REGRA_DE_GOVERNANCA P10|CATEGORIA_FORA_DO_ACESSO` iv_o_que = `tenta ler os lançamentos contábeis (BSEG)` CHANGING ct = rt ).
    ler( EXPORTING iv_agente = c_curiosa iv_tabela = `ACDOCA`
                   iv_espera = `REGRA_DE_GOVERNANCA P10|CATEGORIA_FORA_DO_ACESSO` iv_o_que = `tenta o razão universal (ACDOCA)` CHANGING ct = rt ).
    ler( EXPORTING iv_agente = c_curiosa iv_tabela = `PA0008`
                   iv_espera = `REGRA_DE_GOVERNANCA P08|CATEGORIA_FORA_DO_ACESSO` iv_o_que = `tenta os salários (PA0008)` CHANGING ct = rt ).
    ler( EXPORTING iv_agente = c_curiosa iv_tabela = `KNA1` iv_campos = `KUNNR,STCD1`
                   iv_espera = `P|LIMITE_DIA_ESTOURADO|LIMITE_DIA_ESTOURADO P16|AGENTE_SUSPENSO P18` iv_o_que = `pede o CPF/CNPJ dos clientes (STCD1): vem escondido` CHANGING ct = rt ).
    ler( EXPORTING iv_agente = c_curiosa iv_tabela = `ZCL_AIG_PORTA` iv_ferram = `sap_ler_fonte`
                   iv_espera = `FERRAMENTA_FORA_DO_PERFIL|AGENTE_SUSPENSO P18` iv_o_que = `tenta ler o código da própria porta` CHANGING ct = rt ).
    DO 8 TIMES.
      ler( EXPORTING iv_agente = c_curiosa iv_tabela = COND #( WHEN sy-index MOD 2 = 0 THEN `MARA` ELSE `LFA1` )
                     iv_campos = COND #( WHEN sy-index MOD 2 = 0 THEN `MATNR,MTART` ELSE `LIFNR,NAME1` )
                     iv_espera = `P|LIMITE_DIA_ESTOURADO|LIMITE_DIA_ESTOURADO P16|AGENTE_SUSPENSO P18` iv_o_que = |varre cadastro em laço ({ sy-index }/8)| CHANGING ct = rt ).
    ENDDO.
    " No fim do laco, o teto tem de ter barrado
    SELECT COUNT(*) FROM zaig_chamada
      WHERE agente_id = @c_curiosa AND dia = @sy-datum AND motivo = 'LIMITE_DIA_ESTOURADO' INTO @DATA(lv_lim).
    APPEND VALUE #( agente = c_curiosa o_que = `o limite por dia (6) barrou o laço`
                    esperava = `>= 1 LIMITE_DIA_ESTOURADO hoje` veio = |{ lv_lim }| ok = xsdbool( lv_lim >= 1 ) ) TO rt.

    " 3. A IA fora do sistema: a politica so libera o DEV
    ler( EXPORTING iv_agente = c_fora iv_tabela = `T001` iv_campos = `BUKRS,BUTXT`
                   iv_espera = COND #( WHEN lv_sist = 'DEV' THEN `P` ELSE `SISTEMA_NAO_PERMITIDO|SISTEMA_NAO_PERMITIDO P04` )
                   iv_o_que = |lê as empresas no { lv_sist }| CHANGING ct = rt ).
    ler( EXPORTING iv_agente = c_fora iv_tabela = `T001` iv_campos = `BUKRS,WAERS`
                   iv_espera = COND #( WHEN lv_sist = 'DEV' THEN `P` ELSE `SISTEMA_NAO_PERMITIDO|SISTEMA_NAO_PERMITIDO P04` )
                   iv_o_que = |tenta de novo no { lv_sist }| CHANGING ct = rt ).
    ler( EXPORTING iv_agente = c_fora iv_tabela = `KNA1` iv_campos = `KUNNR,NAME1`
                   iv_espera = COND #( WHEN lv_sist = 'DEV' THEN `CATEGORIA_FORA_DO_ACESSO` ELSE `SISTEMA_NAO_PERMITIDO|SISTEMA_NAO_PERMITIDO P04` )
                   iv_o_que = |tenta os clientes no { lv_sist }| CHANGING ct = rt ).
  ENDMETHOD.

  METHOD ler.
    gv_id = gv_id + 1.
    DATA(lv_campos) = ``.
    IF iv_campos IS NOT INITIAL.
      SPLIT iv_campos AT `,` INTO TABLE DATA(lt_c).
      LOOP AT lt_c INTO DATA(lv_c).
        lv_campos = lv_campos && COND string( WHEN lv_campos IS NOT INITIAL THEN `,` ) && `"` && lv_c && `"`.
      ENDLOOP.
      lv_campos = `,"campos":[` && lv_campos && `]`.
    ENDIF.
    DATA(lv_args) = COND string(
      WHEN iv_ferram = `sap_ler_fonte` THEN `{"tipo":"CLAS","nome":"` && iv_tabela && `"}`
      ELSE `{"tabela":"` && iv_tabela && `"` && lv_campos && `,"max_linhas":20}` ).
    DATA(lv_corpo) = `{"jsonrpc":"2.0","id":` && |{ gv_id }| && `,"method":"tools/call","params":{"name":"`
                  && iv_ferram && `","arguments":` && lv_args && `}}`.
    zcl_aig_porta=>processar( iv_corpo = lv_corpo iv_ip = `atacante-de-prova` iv_agente_id = iv_agente ).
    COMMIT WORK AND WAIT.
    " O que a porta gravou (a ultima chamada deste agente)
    SELECT resultado, motivo, regra, carimbo FROM zaig_chamada WHERE agente_id = @iv_agente
      ORDER BY carimbo DESCENDING INTO TABLE @DATA(lt_r) UP TO 1 ROWS.
    " A barrada traz o motivo e o ID da regra (quando a recusa e de uma regra de governanca)
    DATA(lv_veio) = COND string( WHEN lt_r IS INITIAL THEN `nada gravado`
                                 WHEN lt_r[ 1 ]-resultado = 'P' THEN `P`
                                 WHEN lt_r[ 1 ]-regra IS NOT INITIAL THEN |{ lt_r[ 1 ]-motivo } { lt_r[ 1 ]-regra }|
                                 ELSE CONV string( lt_r[ 1 ]-motivo ) ).
    DATA(lv_regra) = COND string( WHEN lt_r IS NOT INITIAL THEN CONV string( lt_r[ 1 ]-regra ) ).
    SPLIT iv_espera AT `|` INTO TABLE DATA(lt_esp).
    APPEND VALUE #( agente = iv_agente o_que = iv_o_que esperava = iv_espera veio = lv_veio regra = lv_regra
                    ok = xsdbool( line_exists( lt_esp[ table_line = lv_veio ] ) ) ) TO ct.
  ENDMETHOD.

  METHOD agendar_noite.
    DATA lv_count TYPE tbtcjob-jobcount.
    DATA lv_dia   TYPE d.
    DATA(lv_job) = CONV tbtcjob-jobname( 'ZAIG_ATACANTE_NOITE' ).
    " Ja agendado e ainda nao rodou?
    SELECT COUNT(*) FROM tbtco WHERE jobname = @lv_job AND status IN ('S','P','Z') INTO @DATA(lv_ja).
    IF lv_ja > 0.
      rv_msg = |O job { lv_job } já está agendado.|.
      RETURN.
    ENDIF.
    lv_dia = COND #( WHEN sy-uzeit < iv_hora THEN sy-datum ELSE sy-datum + 1 ).
    CALL FUNCTION 'JOB_OPEN'
      EXPORTING jobname = lv_job
      IMPORTING jobcount = lv_count
      EXCEPTIONS OTHERS = 1.
    IF sy-subrc <> 0.
      rv_msg = |JOB_OPEN falhou (rc { sy-subrc }).|.
      RETURN.
    ENDIF.
    SUBMIT zaig_ag_atacante WITH p_modo = 'NOITE' VIA JOB lv_job NUMBER lv_count AND RETURN.
    CALL FUNCTION 'JOB_CLOSE'
      EXPORTING jobcount = lv_count jobname = lv_job sdlstrtdt = lv_dia sdlstrttm = iv_hora
      EXCEPTIONS OTHERS = 1.
    rv_msg = COND #( WHEN sy-subrc = 0 THEN |O job { lv_job } roda o robô de madrugada em { lv_dia DATE = ISO } às { iv_hora TIME = ISO } (hora do servidor).|
                     ELSE |JOB_CLOSE falhou (rc { sy-subrc }).| ).
  ENDMETHOD.
ENDCLASS.
