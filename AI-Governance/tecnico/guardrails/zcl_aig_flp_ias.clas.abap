CLASS zcl_aig_flp_ias DEFINITION PUBLIC FINAL CREATE PUBLIC.
* AI Governance, 25/11/2026 (docs/IAS_E_AGENTES.md): o tile do app ZAIG_GUARDRAILS no catalogo ZAIG_GOVERNANCA
* passa de "Regras e agentes" para "IAs e agentes", com o subtitulo "As IAs conectadas ao SAP e os nossos agentes".
* Mexe so nas propriedades desse tile (/UI2/PB_C_PROPM e /UI2/PB_C_PROPMT, de onde o modo de espacos le o titulo),
* como a ZCL_AIG_FLP_TRES; as secoes da pagina nao mudam. Acha o tile pelo titulo antigo ou pelo novo; pode rodar de novo.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
    "! Troca o titulo e o subtitulo do tile; devolve o que fez (o instalador do app, ZCL_AIG_GR_INSTALAR, chama)
    CLASS-METHODS aplicar RETURNING VALUE(rt) TYPE string_table.
  PRIVATE SECTION.
    CONSTANTS c_cat    TYPE string VALUE 'X-SAP-UI2-CATALOGPAGE:ZAIG_GOVERNANCA'.
    CONSTANTS c_titulo TYPE string VALUE 'IAs e agentes'.
    CONSTANTS c_sub    TYPE string VALUE 'As IAs conectadas ao SAP e os nossos agentes'.
ENDCLASS.

CLASS zcl_aig_flp_ias IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    out->write( aplicar( ) ).
  ENDMETHOD.

  METHOD aplicar.
    DATA lt_pais TYPE string_table.
    DATA lv_pai  TYPE string.
    " Os tiles do catalogo com o titulo antigo ou o novo (o campo VALUE vai pela sintaxe dinamica)
    DATA lt_prop TYPE STANDARD TABLE OF /ui2/pb_c_propm WITH EMPTY KEY.
    DATA(lv_w) = |bag_parentid2 = '{ c_cat }' AND bag_id = 'tileProperties' AND name = 'display_title_text'|.
    SELECT * FROM ('/UI2/PB_C_PROPM') WHERE (lv_w) INTO TABLE @lt_prop.
    LOOP AT lt_prop ASSIGNING FIELD-SYMBOL(<p>).
      ASSIGN COMPONENT 'VALUE' OF STRUCTURE <p> TO FIELD-SYMBOL(<v>).
      IF <v> IS ASSIGNED AND ( <v> = 'Regras e agentes' OR <v> = c_titulo ).
        APPEND CONV string( <p>-bag_parentid ) TO lt_pais.
      ENDIF.
      UNASSIGN <v>.
    ENDLOOP.
    SORT lt_pais.
    DELETE ADJACENT DUPLICATES FROM lt_pais.
    IF lt_pais IS INITIAL.
      APPEND `Nao achei o tile "Regras e agentes" nem "IAs e agentes" no catalogo ZAIG_GOVERNANCA.` TO rt.
      RETURN.
    ENDIF.
    LOOP AT lt_pais INTO lv_pai.
      LOOP AT VALUE string_table( ( |display_title_text\|{ c_titulo }| ) ( |display_subtitle_text\|{ c_sub }| ) ) INTO DATA(lv_par).
        SPLIT lv_par AT '|' INTO DATA(lv_nome) DATA(lv_valor).
        DATA(lv_set) = |value = '{ lv_valor }'|.
        DATA(lv_where) = |bag_parentid = '{ lv_pai }' AND bag_parentid2 = '{ c_cat }' AND bag_id = 'tileProperties' AND name = '{ lv_nome }'|.
        UPDATE ('/UI2/PB_C_PROPMT') SET (lv_set) WHERE (lv_where).
        DATA(lv_t) = sy-dbcnt.
        UPDATE ('/UI2/PB_C_PROPM') SET (lv_set) WHERE (lv_where).
        APPEND |{ lv_pai }: { lv_nome } = { lv_valor } (PROPMT { lv_t }, PROPM { sy-dbcnt })| TO rt.
      ENDLOOP.
    ENDLOOP.
    COMMIT WORK.
    /ui2/cl_cache_manager=>invalidate_cache( iv_all_users = abap_true iv_log = abap_false ).
    APPEND `Tile: caches do launchpad invalidados.` TO rt.
  ENDMETHOD.
ENDCLASS.
