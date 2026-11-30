CLASS zcl_aig_rx_prova_vigia DEFINITION PUBLIC FINAL CREATE PUBLIC.
* Raio-X (AI Governance), 23/11/2026: a prova da vigia, do aviso em simulacao, do registro do dossie
* e da configuracao. Nao envia e-mail e deixa a configuracao como estava (tudo desligado).
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
  PRIVATE SECTION.
    CONSTANTS c_base TYPE string VALUE '/sap/opu/odata4/sap/zui_aig_monitor_o4/srvd/sap/zui_aig_monitor/0001/'.
    METHODS pedir
      IMPORTING io_out     TYPE REF TO if_oo_adt_classrun_out
                iv_o_que   TYPE string
                iv_caminho TYPE string
                iv_mostrar TYPE i DEFAULT 300.
    METHODS configurar
      IMPORTING io_out   TYPE REF TO if_oo_adt_classrun_out
                iv_modo  TYPE zaig_rx_cfg-aviso_modo
                iv_grav  TYPE zaig_rx_cfg-aviso_gravidade
                iv_para  TYPE zaig_rx_cfg-destinatarios
                iv_horas TYPE i.
ENDCLASS.

CLASS zcl_aig_rx_prova_vigia IMPLEMENTATION.
  METHOD pedir.
    DATA lo_http TYPE REF TO if_http_client.
    DATA lv_code TYPE i.
    cl_http_client=>create_internal( IMPORTING client = lo_http EXCEPTIONS OTHERS = 1 ).
    IF sy-subrc <> 0.
      io_out->write( |{ iv_o_que }: nao criou o cliente HTTP| ).
      RETURN.
    ENDIF.
    cl_http_utility=>set_request_uri( request = lo_http->request uri = c_base && iv_caminho ).
    lo_http->request->set_method( 'GET' ).
    lo_http->request->set_header_field( name = 'Accept' value = 'application/json' ).
    lo_http->send( EXCEPTIONS OTHERS = 1 ).
    lo_http->receive( EXCEPTIONS OTHERS = 1 ).
    lo_http->response->get_status( IMPORTING code = lv_code ).
    DATA(lv_corpo) = lo_http->response->get_cdata( ).
    lo_http->close( ).
    io_out->write( |{ iv_o_que }: HTTP { lv_code }, { strlen( lv_corpo ) } letras| ).
    IF iv_mostrar > 0.
      io_out->write( substring( val = lv_corpo len = nmin( val1 = iv_mostrar val2 = strlen( lv_corpo ) ) ) ).
    ENDIF.
  ENDMETHOD.

  METHOD configurar.
    MODIFY ENTITIES OF zr_aig_rx_cfg
      ENTITY Configuracao
      UPDATE FIELDS ( AvisoModo AvisoGravidade Destinatarios VigiaHoras )
      WITH VALUE #( ( Id = zcl_aig_rx_vigia=>c_id %is_draft = if_abap_behv=>mk-off
                      AvisoModo = iv_modo AvisoGravidade = iv_grav Destinatarios = iv_para VigiaHoras = iv_horas ) )
      FAILED DATA(ls_failed) REPORTED DATA(ls_reported).
    COMMIT ENTITIES RESPONSE OF zr_aig_rx_cfg FAILED DATA(ls_cfailed) REPORTED DATA(ls_creported).
    DATA(lv_msg) = ``.
    LOOP AT ls_creported-configuracao INTO DATA(ls_r) WHERE %msg IS BOUND.
      lv_msg = ls_r-%msg->if_message~get_text( ).
    ENDLOOP.
    DATA(lv_o_que) = |configuracao modo { iv_modo }, gravidade { iv_grav }, para "{ iv_para }", { iv_horas } h|.
    IF ls_failed-configuracao IS INITIAL AND ls_cfailed-configuracao IS INITIAL.
      io_out->write( |{ lv_o_que }: gravada| ).
    ELSE.
      ROLLBACK ENTITIES.
      io_out->write( |{ lv_o_que }: RECUSADA - { lv_msg }| ).
    ENDIF.
  ENDMETHOD.

  METHOD if_oo_adt_classrun~main.
    out->write( `--- 1. o aviso em simulacao (nada e enviado) ---` ).
    DATA(lt_msg) = zcl_aig_rx_vigia=>avisar( iv_simular = abap_true ).
    LOOP AT lt_msg INTO DATA(lv_m).
      IF sy-tabix <= 8 OR sy-tabix = lines( lt_msg ).
        out->write( lv_m ).
      ENDIF.
    ENDLOOP.
    out->write( |({ lines( lt_msg ) } linha(s) no aviso)| ).
    lt_msg = zcl_aig_rx_vigia=>avisar( iv_simular = abap_true ).
    out->write( |de novo, em seguida: { lt_msg[ 1 ] }| ).
    SELECT COUNT(*) FROM zaig_rx_aviso INTO @DATA(lv_avisos).
    out->write( |avisos no registro: { lv_avisos }| ).

    out->write( `--- 2. a configuracao: quatro recusas e duas gravacoes ---` ).
    configurar( io_out = out iv_modo = 'X' iv_grav = 'C' iv_para = '' iv_horas = 3 ).
    configurar( io_out = out iv_modo = 'E' iv_grav = 'C' iv_para = '' iv_horas = 3 ).
    configurar( io_out = out iv_modo = 'S' iv_grav = 'C' iv_para = 'sem-arroba' iv_horas = 3 ).
    configurar( io_out = out iv_modo = 'S' iv_grav = 'C' iv_para = '' iv_horas = 99 ).
    configurar( io_out = out iv_modo = 'S' iv_grav = 'A' iv_para = 'seguranca@exemplo.com.br; basis@exemplo.com.br' iv_horas = 4 ).
    configurar( io_out = out iv_modo = 'D' iv_grav = 'C' iv_para = '' iv_horas = 3 ).

    out->write( `--- 3. o dossie: a abertura fica registrada ---` ).
    SELECT Usuario FROM zaig_rx_i_caso WITH PRIVILEGED ACCESS
           WHERE Dia = @sy-datum AND Usuario <> ''
           ORDER BY GravidadeNum DESCENDING, Regras DESCENDING
           INTO @DATA(lv_user) UP TO 1 ROWS.
    ENDSELECT.
    SELECT COUNT(*) FROM zaig_rx_acesso INTO @DATA(lv_antes).
    DATA(lv_dia) = |{ sy-datum(4) }-{ sy-datum+4(2) }-{ sy-datum+6(2) }|.
    pedir( io_out = out iv_o_que = |dossie de { lv_user }|
           iv_caminho = |Casos(Dia={ lv_dia },Usuario='{ lv_user }')/_Dossie?$count=true&$top=2&$select=Quando,Fonte,OQue| iv_mostrar = 420 ).
    SELECT COUNT(*) FROM zaig_rx_acesso INTO @DATA(lv_depois).
    out->write( |aberturas registradas: antes { lv_antes }, depois { lv_depois }| ).
    SELECT quem, usuario_visto, linhas FROM zaig_rx_acesso ORDER BY quando DESCENDING INTO @DATA(ls_ac) UP TO 1 ROWS.
    ENDSELECT.
    out->write( |a ultima: { ls_ac-quem } abriu o dossie de { ls_ac-usuario_visto } ({ ls_ac-linhas } linha(s))| ).

    out->write( `--- 4. as telas novas respondem ---` ).
    pedir( io_out = out iv_o_que = `saude` iv_caminho = `Saude?$count=true&$select=Item,Situacao` iv_mostrar = 420 ).
    pedir( io_out = out iv_o_que = `registro` iv_caminho = `Registro?$count=true&$top=2&$orderby=Quando%20desc&$select=Tipo,Quem,Sobre,Detalhe` iv_mostrar = 420 ).
    pedir( io_out = out iv_o_que = `configuracao` iv_caminho = `Configuracao?$select=AvisoModo,ModoTexto,AvisoGravidade,VigiaHoras&$filter=IsActiveEntity%20eq%20true` iv_mostrar = 420 ).

    out->write( `--- 5. o programa do job roda inteiro (coleta a ultima hora fechada e chama o aviso) ---` ).
    DATA lt_lista TYPE STANDARD TABLE OF abaplist WITH EMPTY KEY.
    DATA lt_txt   TYPE STANDARD TABLE OF char255 WITH EMPTY KEY.
    SUBMIT zaig_rx_coleta WITH p_horas = 1 EXPORTING LIST TO MEMORY AND RETURN.
    CALL FUNCTION 'LIST_FROM_MEMORY'
      TABLES
        listobject = lt_lista
      EXCEPTIONS
        OTHERS     = 1.
    CALL FUNCTION 'LIST_TO_ASCI'
      TABLES
        listasci   = lt_txt
        listobject = lt_lista
      EXCEPTIONS
        OTHERS     = 1.
    LOOP AT lt_txt INTO DATA(lv_linha).
      out->write( lv_linha ).
    ENDLOOP.
    out->write( |({ lines( lt_txt ) } linha(s) na saida do programa)| ).
  ENDMETHOD.
ENDCLASS.

