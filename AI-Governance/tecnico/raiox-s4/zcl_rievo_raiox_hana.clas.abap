CLASS zcl_rievo_raiox_hana DEFINITION PUBLIC FINAL CREATE PUBLIC.
* O Raio-X confere a auditoria do HANA (so leitura, pelo ADBC, com o usuario do schema do ABAP).
* O ABAP nao enxerga quem entra direto no banco (hdbsql, HANA Studio, ODBC): so a auditoria do HANA ve.
* Esta classe so diz se ela esta ligada e quais politicas existem. Ligar e passo do Basis/DBA
* (manual docs/manuais/auditoria-do-hana-nas-tabelas-sensiveis.md). Rodar pelo ADT (classrun).
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
    TYPES: BEGIN OF ty_linha,
             chave TYPE string,
             valor TYPE string,
           END OF ty_linha,
           ty_t_linhas TYPE STANDARD TABLE OF ty_linha WITH EMPTY KEY.
    "! O estado da auditoria do HANA: o parametro global e as politicas; o erro, se o usuario nao pode ler
    CLASS-METHODS conferir
      RETURNING VALUE(rt_linhas) TYPE ty_t_linhas.
  PRIVATE SECTION.
    CLASS-METHODS ler
      IMPORTING iv_sql           TYPE string
                iv_rotulo        TYPE string
      CHANGING  ct_linhas        TYPE ty_t_linhas.
ENDCLASS.

CLASS zcl_rievo_raiox_hana IMPLEMENTATION.
  METHOD ler.
    DATA lo_res TYPE REF TO cl_sql_result_set.
    DATA lr_d   TYPE REF TO data.
    TYPES: BEGIN OF ty_par,
             a TYPE c LENGTH 256,
             b TYPE c LENGTH 256,
           END OF ty_par.
    DATA lt_par TYPE STANDARD TABLE OF ty_par WITH EMPTY KEY.
    TRY.
        lo_res = NEW cl_sql_statement( )->execute_query( iv_sql ).
        GET REFERENCE OF lt_par INTO lr_d.
        lo_res->set_param_table( lr_d ).
        lo_res->next_package( ).
        lo_res->close( ).
        IF lt_par IS INITIAL.
          APPEND VALUE ty_linha( chave = iv_rotulo valor = '(nenhuma linha)' ) TO ct_linhas.
        ENDIF.
        LOOP AT lt_par INTO DATA(ls_p).
          APPEND VALUE ty_linha( chave = |{ iv_rotulo }: { condense( ls_p-a ) }| valor = condense( ls_p-b ) ) TO ct_linhas.
        ENDLOOP.
      CATCH cx_sql_exception INTO DATA(lx).
        APPEND VALUE ty_linha( chave = iv_rotulo valor = |sem leitura: { lx->get_text( ) }| ) TO ct_linhas.
    ENDTRY.
  ENDMETHOD.

  METHOD conferir.
    ler( EXPORTING iv_sql = `SELECT KEY, VALUE FROM M_INIFILE_CONTENTS WHERE SECTION = 'auditing configuration'`
                   iv_rotulo = `parametro`
         CHANGING ct_linhas = rt_linhas ).
    ler( EXPORTING iv_sql = `SELECT AUDIT_POLICY_NAME, IS_AUDIT_POLICY_ACTIVE || ' ' || EVENT_ACTION || ' ' || IFNULL( OBJECT_NAME, '' ) FROM AUDIT_POLICIES`
                   iv_rotulo = `politica`
         CHANGING ct_linhas = rt_linhas ).
    ler( EXPORTING iv_sql = `SELECT TO_VARCHAR( COUNT(*) ), TO_VARCHAR( MAX( TIMESTAMP ) ) FROM AUDIT_LOG`
                   iv_rotulo = `trilha`
         CHANGING ct_linhas = rt_linhas ).
  ENDMETHOD.

  METHOD if_oo_adt_classrun~main.
    LOOP AT conferir( ) INTO DATA(ls_l).
      out->write( |{ ls_l-chave } = { ls_l-valor }| ).
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.
