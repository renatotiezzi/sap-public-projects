CLASS zcl_aig_papel_governanca DEFINITION PUBLIC FINAL CREATE PUBLIC.
* AI Governance, 25/11/2026 (plano da nota 9, F0): o papel do produto com o nome do produto.
* O papel ZAIG_GOVERNANCA ("Governanca de IA") tem no menu o espaco ZAIG_GOVERNANCA e o catalogo ZAIG_GOVERNANCA,
* como o papel ZRIEVO_RAIOX_FLP do primeiro Raio-X (RIEVO e so o ambiente de teste). So menu, sem autorizacao de dado.
* Depois: o papel novo entra no usuario e o antigo sai, sem tocar nos outros papeis dele. Pode rodar de novo.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
    CONSTANTS c_papel   TYPE agr_name VALUE zcl_aig_papel_menu=>c_papel.
    CONSTANTS c_antigo  TYPE agr_name VALUE 'ZRIEVO_RAIOX_FLP'.
    CONSTANTS c_usuario TYPE xubname VALUE 'RXTIEZZI'.
ENDCLASS.

CLASS zcl_aig_papel_governanca IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    DATA lt_ret TYPE STANDARD TABLE OF bapiret2.

    " 1. O papel
    SELECT SINGLE agr_name FROM agr_define WHERE agr_name = @c_papel INTO @DATA(lv_tem).
    IF sy-subrc <> 0.
      CALL FUNCTION 'PRGN_RFC_CREATE_ACTIVITY_GROUP'
        EXPORTING activity_group = c_papel activity_group_text = 'Governança de IA'
                  comment_text_line_1 = 'AI Governance: o espaço Governança de IA no launchpad (só menu)'
                  no_dialog = 'X'
        TABLES    return = lt_ret
        EXCEPTIONS OTHERS = 1.
      out->write( |Papel { c_papel }: criado (subrc { sy-subrc })| ).
      LOOP AT lt_ret INTO DATA(ls_r) WHERE type CA 'EAW'.
        out->write( |  { ls_r-type } { ls_r-message }| ).
      ENDLOOP.
      COMMIT WORK AND WAIT.
    ELSE.
      out->write( |Papel { c_papel }: ja existe| ).
    ENDIF.

    " 2. O menu: o espaco e o catalogo (os nos de um papel de launchpad), pela PRGN_SAVE_ROLE_MENU, a funcao da
    "    PFCG (ZCL_AIG_PAPEL_MENU), e nao por INSERT na AGR_* (item 7 da auditoria v2, 25/11/2026)
    LOOP AT zcl_aig_papel_menu=>garantir( iv_papel = c_papel iv_ordem = 'S4HK914348' it_nos = VALUE #(
              ( report = 'SPACE_PROVIDER' url = 'ZAIG_GOVERNANCA' ordem = 10 )
              ( report = 'CAT_PROVIDER' url = 'X-SAP-UI2-CATALOGPAGE:ZAIG_GOVERNANCA?AUTH_DEFAULTS=X&DEST_FES=' ordem = 20 ) ) )
         INTO DATA(lv_log).
      out->write( lv_log ).
    ENDLOOP.

    " 3. O usuario: entra o papel novo, sai o antigo, os outros ficam com as datas que tem
    DATA lt_papeis TYPE STANDARD TABLE OF bapiagr.
    CLEAR lt_ret.
    CALL FUNCTION 'BAPI_USER_GET_DETAIL'
      EXPORTING username = c_usuario
      TABLES    activitygroups = lt_papeis return = lt_ret.
    DELETE lt_papeis WHERE agr_name = c_antigo.
    IF NOT line_exists( lt_papeis[ agr_name = c_papel ] ).
      APPEND VALUE #( agr_name = c_papel from_dat = sy-datum to_dat = '99991231' ) TO lt_papeis.
    ENDIF.
    CLEAR lt_ret.
    CALL FUNCTION 'BAPI_USER_ACTGROUPS_ASSIGN'
      EXPORTING username = c_usuario
      TABLES    activitygroups = lt_papeis return = lt_ret.
    CALL FUNCTION 'BAPI_TRANSACTION_COMMIT' EXPORTING wait = 'X'.
    LOOP AT lt_ret INTO DATA(ls_r2).
      out->write( |Usuario { c_usuario }: { ls_r2-type } { ls_r2-message }| ).
    ENDLOOP.
    out->write( |Papeis do { c_usuario }: { REDUCE string( INIT s = `` FOR p IN lt_papeis NEXT s = s && p-agr_name && ` ` ) }| ).

    /ui2/cl_cache_manager=>invalidate_cache( iv_all_users = abap_true iv_log = abap_false ).
    out->write( `Caches do launchpad invalidados.` ).
  ENDMETHOD.
ENDCLASS.
