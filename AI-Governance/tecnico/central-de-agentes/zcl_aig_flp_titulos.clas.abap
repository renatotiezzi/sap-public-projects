CLASS zcl_aig_flp_titulos DEFINITION PUBLIC FINAL CREATE PUBLIC.
* AI Governance, 25/11/2026: os titulos dos tiles do catalogo ZAIG_GOVERNANCA, num lugar so.
* O titulo mora em dois lugares, e os dois precisam dizer o mesmo:
*   - nas propriedades do tile (bag tileProperties, /UI2/PB_C_PROPMT, todas as linguas), de onde o modo de
*     espacos le;
*   - na configuracao do chip (/UI2/PB_C_CHIPM), de onde as classes que recopiam o catalogo tiram o texto.
* Antes, so as propriedades eram trocadas, e uma recopia do catalogo devolvia os nomes antigos.
* O tile e achado pelo objeto semantico do app. Pode rodar de novo.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
  PRIVATE SECTION.
    CONSTANTS c_cat TYPE string VALUE 'X-SAP-UI2-CATALOGPAGE:ZAIG_GOVERNANCA'.
ENDCLASS.

CLASS zcl_aig_flp_titulos IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    TYPES: BEGIN OF ty_t,
             so     TYPE string,
             titulo TYPE string,
             sub    TYPE string,
           END OF ty_t,
           ty_tt TYPE STANDARD TABLE OF ty_t WITH EMPTY KEY.
    DATA(lt_t) = VALUE ty_tt(
      ( so = `AigVisao`          titulo = `Painel`           sub = `Está tudo bem? Números, gráficos e o que aconteceu` )
      ( so = `AigRegras`         titulo = `Regras`           sub = `O que vale para toda IA no SAP` )
      ( so = `AigGuardrails`     titulo = `IAs e agentes`    sub = `As IAs conectadas ao SAP e os nossos agentes` )
      ( so = `AigInvestigacao`   titulo = `Investigação`     sub = `O que cada IA está fazendo e construindo` ) ).

    SELECT domainid, configuration FROM /ui2/pb_c_chipm
           WHERE parentid = @c_cat AND basechipid LIKE '%STATIC_APPLAUNCHER%'
           INTO TABLE @DATA(lt_chips).

    LOOP AT lt_t INTO DATA(ls_t).
      LOOP AT lt_chips INTO DATA(ls_c) WHERE configuration CS |semantic_object\\":\\"{ ls_t-so }\\"|.
        " 1. A configuracao do chip (o JSON vem escapado dentro de outro JSON)
        DATA(lv_conf) = CONV string( ls_c-configuration ).
        REPLACE REGEX `(display_title_text\\":\\")[^\\]*` IN lv_conf WITH |$1{ ls_t-titulo }|.
        REPLACE REGEX `(display_subtitle_text\\":\\")[^\\]*` IN lv_conf WITH |$1{ ls_t-sub }|.
        UPDATE /ui2/pb_c_chipm SET configuration = @lv_conf WHERE parentid = @c_cat AND domainid = @ls_c-domainid.
        DATA(lv_chip) = sy-dbcnt.
        " 2. As propriedades do tile, em todas as linguas (dinamico: VALUE e palavra da sintaxe)
        DATA(lv_parent) = |X-SAP-UI2-PAGE:{ c_cat }:{ ls_c-domainid }|.
        LOOP AT VALUE string_table( ( |display_title_text\|{ ls_t-titulo }| ) ( |display_subtitle_text\|{ ls_t-sub }| ) ) INTO DATA(lv_par).
          SPLIT lv_par AT '|' INTO DATA(lv_nome) DATA(lv_valor).
          DATA(lv_set) = |value = '{ replace( val = lv_valor sub = `'` with = `''` occ = 0 ) }'|.
          DATA(lv_where) = |bag_parentid = '{ lv_parent }' AND bag_parentid2 = '{ c_cat }' AND bag_id = 'tileProperties' AND name = '{ lv_nome }'|.
          UPDATE ('/UI2/PB_C_PROPMT') SET (lv_set) WHERE (lv_where).
        ENDLOOP.
        out->write( |{ ls_t-so }: "{ ls_t-titulo }" (tile { ls_c-domainid }; configuracao { lv_chip }, propriedades { sy-dbcnt } por nome)| ).
      ENDLOOP.
    ENDLOOP.
    COMMIT WORK.
    /ui2/cl_cache_manager=>invalidate_cache( iv_all_users = abap_true iv_log = abap_false ).
    out->write( `Caches do launchpad invalidados.` ).
  ENDMETHOD.
ENDCLASS.
