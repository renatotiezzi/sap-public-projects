CLASS zcl_rievo_raiox_gerar_cds DEFINITION PUBLIC FINAL CREATE PUBLIC.
* Ferramenta de construcao (lixo no fim): cria as CDS do app do Raio-X em portugues,
* porque a criacao pelo ADT manda a descricao em ingles e o sistema e PT.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
  PRIVATE SECTION.
    METHODS salvar IMPORTING iv_nome TYPE ddlname iv_texto TYPE ddtext it_src TYPE string_table
                             io_out TYPE REF TO if_oo_adt_classrun_out.
ENDCLASS.

CLASS zcl_rievo_raiox_gerar_cds IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    DATA lt_src TYPE string_table.
    CLEAR lt_src.
    APPEND `@EndUserText.label: 'RIEVO Raio-X: dossie do suspeito (a lupa)'` TO lt_src.
    APPEND `@ObjectModel.query.implementedBy: 'ABAP:ZCL_RIEVO_RAIOX_QUERY'` TO lt_src.
    APPEND `@UI.headerInfo: { typeName: 'Linha do dossiê', typeNamePlural: 'Dossiê' }` TO lt_src.
    APPEND `define custom entity ZI_RIEVO_RAIOX_DOSSIE` TO lt_src.
    APPEND `{` TO lt_src.
    APPEND `      @UI.hidden: true` TO lt_src.
    APPEND `  key Dia     : abap.dats;` TO lt_src.
    APPEND `      @UI.hidden: true` TO lt_src.
    APPEND `  key HoraDe  : abap.tims;` TO lt_src.
    APPEND `      @UI.hidden: true` TO lt_src.
    APPEND `  key HoraAte : abap.tims;` TO lt_src.
    APPEND `      @UI.hidden: true` TO lt_src.
    APPEND `  key Usuario : abap.char(40);` TO lt_src.
    APPEND `      @UI.lineItem: [{ position: 10, label: '#' }]` TO lt_src.
    APPEND `  key Linha   : abap.int4;` TO lt_src.
    APPEND `      @UI.lineItem: [{ position: 20, label: 'Quando' }]` TO lt_src.
    APPEND `      Quando  : abap.char(19);` TO lt_src.
    APPEND `      @UI.lineItem: [{ position: 30, label: 'Fonte' }]` TO lt_src.
    APPEND `      Fonte   : abap.char(4);` TO lt_src.
    APPEND `      @UI.lineItem: [{ position: 40, label: 'IP' }]` TO lt_src.
    APPEND `      Ip      : abap.char(45);` TO lt_src.
    APPEND `      @UI.lineItem: [{ position: 50, label: 'O que fez' }]` TO lt_src.
    APPEND `      OQue    : abap.char(200);` TO lt_src.
    APPEND `}` TO lt_src.
    salvar( iv_nome = 'ZI_RIEVO_RAIOX_DOSSIE' iv_texto = 'RIEVO Raio-X: dossie do suspeito' it_src = lt_src io_out = out ).
    CLEAR lt_src.
    APPEND `@EndUserText.label: 'RIEVO Raio-X: achados'` TO lt_src.
    APPEND `@ObjectModel.query.implementedBy: 'ABAP:ZCL_RIEVO_RAIOX_QUERY'` TO lt_src.
    APPEND `@UI.headerInfo: { typeName: 'Achado', typeNamePlural: 'Achados do Raio-X',` TO lt_src.
    APPEND `                  title: { type: #STANDARD, value: 'Nome' }, description: { type: #STANDARD, value: 'Usuario' } }` TO lt_src.
    APPEND `define root custom entity ZI_RIEVO_RAIOX_ACHADO` TO lt_src.
    APPEND `{` TO lt_src.
    APPEND `      @UI.facet: [ { id: 'Achado', purpose: #STANDARD, type: #IDENTIFICATION_REFERENCE, label: 'O achado', position: 10 },` TO lt_src.
    APPEND `                   { id: 'Lupa', purpose: #STANDARD, type: #FIELDGROUP_REFERENCE, targetQualifier: 'Lupa', label: 'A lupa: o pedido ao Basis', position: 20 },` TO lt_src.
    APPEND `                   { id: 'Dossie', purpose: #STANDARD, type: #LINEITEM_REFERENCE, targetElement: '_Dossie', label: 'Dossiê: tudo o que o S/4 registrou do usuário na janela', position: 30 } ]` TO lt_src.
    APPEND `      @UI.selectionField: [{ position: 10 }]` TO lt_src.
    APPEND `      @EndUserText.label: 'Dia'` TO lt_src.
    APPEND `      @UI.identification: [{ position: 80, label: 'Dia' }]` TO lt_src.
    APPEND `  key Dia         : abap.dats;` TO lt_src.
    APPEND `      @UI.selectionField: [{ position: 20 }]` TO lt_src.
    APPEND `      @EndUserText.label: 'Hora de'` TO lt_src.
    APPEND `      @UI.identification: [{ position: 90, label: 'Hora de' }]` TO lt_src.
    APPEND `  key HoraDe      : abap.tims;` TO lt_src.
    APPEND `      @UI.selectionField: [{ position: 30 }]` TO lt_src.
    APPEND `      @EndUserText.label: 'Hora até'` TO lt_src.
    APPEND `      @UI.identification: [{ position: 100, label: 'Hora até' }]` TO lt_src.
    APPEND `  key HoraAte     : abap.tims;` TO lt_src.
    APPEND `      @UI.lineItem: [{ position: 10, label: 'Regra' }]` TO lt_src.
    APPEND `      @UI.identification: [{ position: 10, label: 'Regra' }]` TO lt_src.
    APPEND `      @UI.selectionField: [{ position: 50 }]` TO lt_src.
    APPEND `      @EndUserText.label: 'Regra'` TO lt_src.
    APPEND `  key Regra       : abap.char(3);` TO lt_src.
    APPEND `      @UI.lineItem: [{ position: 40, label: 'Usuário' }]` TO lt_src.
    APPEND `      @UI.identification: [{ position: 30, label: 'Usuário' }]` TO lt_src.
    APPEND `      @UI.selectionField: [{ position: 40 }]` TO lt_src.
    APPEND `      @EndUserText.label: 'Usuário'` TO lt_src.
    APPEND `  key Usuario     : abap.char(40);` TO lt_src.
    APPEND `      @UI.lineItem: [{ position: 50, label: 'IP' }]` TO lt_src.
    APPEND `      @UI.identification: [{ position: 40, label: 'IP' }]` TO lt_src.
    APPEND `      @EndUserText.label: 'IP'` TO lt_src.
    APPEND `  key Ip          : abap.char(45);` TO lt_src.
    APPEND `      @UI.lineItem: [{ position: 20, label: 'O que pegou' }]` TO lt_src.
    APPEND `      @UI.identification: [{ position: 20, label: 'O que pegou' }]` TO lt_src.
    APPEND `      @EndUserText.label: 'O que pegou'` TO lt_src.
    APPEND `      Nome        : abap.char(60);` TO lt_src.
    APPEND `      @UI.lineItem: [{ position: 30, label: 'Gravidade', criticality: 'Criticidade' }]` TO lt_src.
    APPEND `      @UI.identification: [{ position: 25, label: 'Gravidade', criticality: 'Criticidade' }]` TO lt_src.
    APPEND `      @UI.selectionField: [{ position: 60 }]` TO lt_src.
    APPEND `      @EndUserText.label: 'Gravidade'` TO lt_src.
    APPEND `      Gravidade   : abap.char(8);` TO lt_src.
    APPEND `      @UI.hidden: true` TO lt_src.
    APPEND `      Criticidade : abap.int1;` TO lt_src.
    APPEND `      @UI.lineItem: [{ position: 60, label: 'Vezes' }]` TO lt_src.
    APPEND `      @UI.identification: [{ position: 50, label: 'Vezes' }]` TO lt_src.
    APPEND `      @EndUserText.label: 'Vezes'` TO lt_src.
    APPEND `      Quantidade  : abap.int4;` TO lt_src.
    APPEND `      @UI.lineItem: [{ position: 70, label: 'Primeiro' }]` TO lt_src.
    APPEND `      @UI.identification: [{ position: 60, label: 'Primeiro' }]` TO lt_src.
    APPEND `      @EndUserText.label: 'Primeiro'` TO lt_src.
    APPEND `      Primeiro    : abap.char(19);` TO lt_src.
    APPEND `      @UI.lineItem: [{ position: 80, label: 'Último' }]` TO lt_src.
    APPEND `      @UI.identification: [{ position: 70, label: 'Último' }]` TO lt_src.
    APPEND `      @EndUserText.label: 'Último'` TO lt_src.
    APPEND `      Ultimo      : abap.char(19);` TO lt_src.
    APPEND `      @UI.lineItem: [{ position: 90, label: 'Detalhe' }]` TO lt_src.
    APPEND `      @UI.identification: [{ position: 75, label: 'Detalhe' }]` TO lt_src.
    APPEND `      @EndUserText.label: 'Detalhe'` TO lt_src.
    APPEND `      Detalhe     : abap.char(255);` TO lt_src.
    APPEND `      @UI.identification: [{ position: 76, label: 'Terminal' }]` TO lt_src.
    APPEND `      @EndUserText.label: 'Terminal'` TO lt_src.
    APPEND `      Terminal    : abap.char(40);` TO lt_src.
    APPEND `      @UI.identification: [{ position: 77, label: 'Eventos' }]` TO lt_src.
    APPEND `      @EndUserText.label: 'Eventos'` TO lt_src.
    APPEND `      Eventos     : abap.char(60);` TO lt_src.
    APPEND `      @UI.fieldGroup: [{ qualifier: 'Lupa', position: 10, label: 'Pedido do filtro do SAL (7 dias, só este usuário)' }]` TO lt_src.
    APPEND `      @EndUserText.label: 'Pedido da lupa'` TO lt_src.
    APPEND `      PedidoLupa  : abap.char(255);` TO lt_src.
    APPEND `      _Dossie     : association [0..*] to ZI_RIEVO_RAIOX_DOSSIE on  _Dossie.Usuario = $projection.Usuario` TO lt_src.
    APPEND `                                                                 and _Dossie.Dia     = $projection.Dia` TO lt_src.
    APPEND `                                                                 and _Dossie.HoraDe  = $projection.HoraDe` TO lt_src.
    APPEND `                                                                 and _Dossie.HoraAte = $projection.HoraAte;` TO lt_src.
    APPEND `}` TO lt_src.
    salvar( iv_nome = 'ZI_RIEVO_RAIOX_ACHADO' iv_texto = 'RIEVO Raio-X: achados' it_src = lt_src io_out = out ).
  ENDMETHOD.

  METHOD salvar.
    DATA ls_ddl TYPE ddddlsrcv.
    DATA(lo_h) = cl_dd_ddl_handler_factory=>create( ).
    ls_ddl-ddlname    = iv_nome.
    ls_ddl-ddlanguage = 'P'.
    ls_ddl-ddtext     = iv_texto.
    ls_ddl-source     = concat_lines_of( table = it_src sep = cl_abap_char_utilities=>newline ).
    TRY.
        CALL FUNCTION 'TR_TADIR_INTERFACE'
          EXPORTING
            wi_test_modus       = space
            wi_tadir_pgmid      = 'R3TR'
            wi_tadir_object     = 'DDLS'
            wi_tadir_obj_name   = CONV sobj_name( iv_nome )
            wi_tadir_devclass   = '$TMP'
            wi_tadir_masterlang = 'P'
            wi_set_genflag      = space
          EXCEPTIONS
            OTHERS              = 1.
        IF sy-subrc <> 0.
          io_out->write( |{ iv_nome }: TADIR ja existe ou falhou ({ sy-subrc })| ).
        ENDIF.
        lo_h->save( name = iv_nome put_state = 'N' ddddlsrcv_wa = ls_ddl ).
        lo_h->activate( name = iv_nome ).
        io_out->write( |{ iv_nome }: gravada e ativada| ).
      CATCH cx_root INTO DATA(lx).
        io_out->write( |{ iv_nome }: { lx->get_text( ) }| ).
    ENDTRY.
  ENDMETHOD.
ENDCLASS.
