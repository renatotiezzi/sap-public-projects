CLASS zcl_aig_papel_menu DEFINITION PUBLIC FINAL CREATE PUBLIC.
* O menu do papel do launchpad pelo caminho standard (AI Governance), 25/11/2026 (item 7 da
* docs/AUDITORIA_DE_PRODUTO.md): o espaco, o grupo e o catalogo entram no menu do papel ZAIG_GOVERNANCA pela
* PRGN_SAVE_ROLE_MENU, a funcao com que a propria PFCG grava o menu (com o bloqueio do papel, a conferencia de
* autorizacao, o documento de alteracao e a ordem de transporte), e nao por INSERT na AGR_HIER, AGR_BUFFI e
* AGR_HIERT. O papel nasce pela PRGN_RFC_CREATE_ACTIVITY_GROUP (ZCL_AIG_PAPEL_GOVERNANCA) e vai ao usuario pela
* BAPI_USER_ACTGROUPS_ASSIGN. So menu: nenhum objeto de autorizacao de dado.
  PUBLIC SECTION.
    CONSTANTS c_papel TYPE agr_name VALUE 'ZAIG_GOVERNANCA'.
    TYPES: BEGIN OF ty_no,
             report TYPE agr_hier-report,     " SPACE_PROVIDER, CAT_PROVIDER, GROUP_PROVIDER
             url    TYPE agr_buffi-url,
             ordem  TYPE agr_hier-sort_order,
           END OF ty_no,
           ty_t_no TYPE STANDARD TABLE OF ty_no WITH EMPTY KEY.
    "! Poe no menu os nos que faltam (pela URL) e troca a URL antiga pela nova; devolve o que fez
    CLASS-METHODS garantir
      IMPORTING iv_papel    TYPE agr_name DEFAULT c_papel
                it_nos      TYPE ty_t_no OPTIONAL
                iv_de_url   TYPE agr_buffi-url OPTIONAL
                iv_para_url TYPE agr_buffi-url OPTIONAL
                iv_ordem    TYPE trkorr
      RETURNING VALUE(rt)   TYPE string_table.
ENDCLASS.

CLASS zcl_aig_papel_menu IMPLEMENTATION.
  METHOD garantir.
    DATA lt_nos    TYPE STANDARD TABLE OF agr_hier.
    DATA lt_textos TYPE STANDARD TABLE OF agr_hiert.
    DATA lt_urls   TYPE STANDARD TABLE OF agr_buffi.
    DATA lt_tcodes TYPE STANDARD TABLE OF agr_tcodes.
    DATA lt_ret    TYPE STANDARD TABLE OF bapiret2.
    DATA lv_erro   TYPE char01.
    DATA lv_nova   TYPE trkorr.

    " O menu de hoje, inteiro: a PRGN_SAVE_ROLE_MENU grava o menu todo de uma vez, como a PFCG
    SELECT * FROM agr_hier   WHERE agr_name = @iv_papel INTO TABLE @lt_nos.
    SELECT * FROM agr_hiert  WHERE agr_name = @iv_papel INTO TABLE @lt_textos.
    SELECT * FROM agr_buffi  WHERE agr_name = @iv_papel INTO TABLE @lt_urls.
    SELECT * FROM agr_tcodes WHERE agr_name = @iv_papel INTO TABLE @lt_tcodes.
    DATA(lv_mudou) = abap_false.

    IF iv_de_url IS NOT INITIAL.
      LOOP AT lt_urls ASSIGNING FIELD-SYMBOL(<u>) WHERE url = iv_de_url.
        <u>-url = iv_para_url.
        lv_mudou = abap_true.
        APPEND |{ iv_papel }: { iv_de_url } trocada por { iv_para_url }| TO rt.
      ENDLOOP.
    ENDIF.

    LOOP AT it_nos INTO DATA(ls_no).
      IF line_exists( lt_urls[ url = ls_no-url ] ).
        APPEND |{ iv_papel }: { ls_no-url } ja esta no menu| TO rt.
        CONTINUE.
      ENDIF.
      " A raiz do menu (no 1) nao tem linha: os nos ficam com parent_id 1 e numero 2 em diante, como nos standard
      DATA(lv_max) = REDUCE agr_hier-object_id( INIT m = CONV agr_hier-object_id( 1 ) FOR n IN lt_nos
                                                NEXT m = nmax( val1 = m val2 = n-object_id ) ).
      DATA(lv_id) = CONV agr_hier-object_id( lv_max + 1 ).
      APPEND VALUE #( mandt = sy-mandt agr_name = iv_papel object_id = lv_id parent_id = 1
                      folder = COND #( WHEN ls_no-report = 'CAT_PROVIDER' THEN 'X' )
                      sort_order = ls_no-ordem reporttype = 'OT' report = ls_no-report menu_level = 1
                      attributes = 'X' ) TO lt_nos.
      APPEND VALUE #( mandt = sy-mandt agr_name = iv_papel object_id = lv_id link_type = 'W' url = ls_no-url ) TO lt_urls.
      APPEND VALUE #( mandt = sy-mandt agr_name = iv_papel spras = 'P' object_id = lv_id text = 'Governança de IA' ) TO lt_textos.
      APPEND VALUE #( mandt = sy-mandt agr_name = iv_papel spras = 'E' object_id = lv_id text = 'AI Governance' ) TO lt_textos.
      lv_mudou = abap_true.
      APPEND |{ iv_papel }: { ls_no-report } { ls_no-url } entra no menu (no { lv_id })| TO rt.
    ENDLOOP.

    IF lv_mudou = abap_false.
      RETURN.
    ENDIF.
    CALL FUNCTION 'PRGN_SAVE_ROLE_MENU'
      EXPORTING
        activity_group          = iv_papel
        authority_check         = 'X'
        enqueue                 = 'X'
        request                 = iv_ordem
      IMPORTING
        error_flag              = lv_erro
        new_request             = lv_nova
      TABLES
        nodes                   = lt_nos
        texts                   = lt_textos
        urls                    = lt_urls
        tcodes                  = lt_tcodes
        return                  = lt_ret
      EXCEPTIONS
        not_authorized          = 1
        activity_group_enqueued = 2
        no_auth_for_tcodes      = 3
        OTHERS                  = 4.
    DATA(lv_subrc) = sy-subrc.
    LOOP AT lt_ret INTO DATA(ls_r) WHERE type CA 'EAW'.
      APPEND |  { ls_r-type } { ls_r-message }| TO rt.
    ENDLOOP.
    IF lv_subrc <> 0 OR lv_erro IS NOT INITIAL.
      ROLLBACK WORK.
      APPEND |{ iv_papel }: o menu NAO foi gravado (sy-subrc { lv_subrc }, erro "{ lv_erro }")| TO rt.
      RETURN.
    ENDIF.
    COMMIT WORK AND WAIT.
    APPEND |{ iv_papel }: menu gravado pela PRGN_SAVE_ROLE_MENU{ COND string( WHEN lv_nova IS NOT INITIAL THEN |, ordem { lv_nova }| ) }| TO rt.
    /ui2/cl_cache_manager=>invalidate_cache( iv_all_users = abap_true iv_log = abap_false ).
  ENDMETHOD.
ENDCLASS.
