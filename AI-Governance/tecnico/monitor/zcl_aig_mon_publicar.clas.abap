CLASS zcl_aig_mon_publicar DEFINITION PUBLIC FINAL CREATE PUBLIC.
* Monitor MCP (AI Governance), 25/11/2026: publica o servico OData V4 do app neste sistema (o ZUI_AIG_MONITOR, que substitui o servico do primeiro Raio-X).
* Faz por ABAP o que as telas /IWBEP/V4_ADMIN e /IWFND/V4_ADMIN fazem, pelas fachadas da propria SAP:
*   1. o grupo de servico no backend (cria se faltar);
*   2. o servico (a service definition, repositorio SRVD) atribuido ao grupo;
*   3. o grupo publicado no Gateway, no system alias LOCAL.
* Pode rodar de novo: cada passo so age se faltar.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
    CONSTANTS: c_grupo       TYPE /iwbep/v4_med_group_id VALUE 'ZUI_AIG_MONITOR_O4',
               c_servico     TYPE /iwbep/v4_med_service_id VALUE 'ZUI_AIG_MONITOR',
               c_versao      TYPE /iwbep/v4_med_service_version VALUE '0001',
               c_repositorio TYPE /iwbep/v4_med_repository_id VALUE 'SRVD',
               c_pacote      TYPE devclass VALUE 'ZAIG',
               c_ordem       TYPE trkorr VALUE 'S4HK914348'.
ENDCLASS.

CLASS zcl_aig_mon_publicar IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    DATA lv_pacote TYPE devclass.
    DATA lv_ordem  TYPE trkorr.
    DATA lv_grupo  TYPE /iwfnd/v4_med_group_id.
    DATA lx_erro   TYPE REF TO cx_root.
    lv_grupo = c_grupo.
    TRY.
        " 1. O grupo no backend
        IF /iwbep/cl_v4_cof_facade=>does_group_exist( c_grupo ) = abap_true.
          out->write( |1. grupo { c_grupo } ja existe no backend| ).
        ELSE.
          lv_pacote = c_pacote.
          lv_ordem  = c_ordem.
          /iwbep/cl_v4_cof_facade=>create_group(
            EXPORTING iv_group_id = c_grupo iv_description = 'Monitor MCP'
            CHANGING  cv_package = lv_pacote cv_transport = lv_ordem ).
          out->write( |1. grupo { c_grupo } criado no backend| ).
        ENDIF.

        " 2. O servico atribuido ao grupo
        out->write( |2. servico { c_servico } { c_versao } ({ c_repositorio }) existe no registro: "|
          && /iwbep/cl_v4_cof_facade=>does_service_exist( iv_service_id = c_servico iv_service_version = c_versao
                                                          iv_repository_id = c_repositorio ) && |"| ).
        IF /iwbep/cl_v4_cof_facade=>is_service_assigned_to_group( iv_group_id = c_grupo iv_service_id = c_servico
                                                                  iv_repository_id = c_repositorio ) = abap_true.
          out->write( |   ja atribuido ao grupo| ).
        ELSE.
          lv_ordem = c_ordem.
          /iwbep/cl_v4_cof_facade=>assign_service_to_group(
            EXPORTING iv_group_id = c_grupo iv_service_id = c_servico iv_repository_id = c_repositorio
            CHANGING  cv_transport = lv_ordem ).
          out->write( |   atribuido ao grupo agora| ).
        ENDIF.
        COMMIT WORK AND WAIT.

        " 3. O grupo publicado no Gateway (alias LOCAL)
        IF /iwfnd/cl_v4_cof_facade=>is_group_published( lv_grupo ) = abap_true.
          out->write( |3. grupo ja publicado no Gateway| ).
        ELSE.
          /iwfnd/cl_v4_cof_facade=>publish_group(
            iv_group_id         = lv_grupo
            iv_system_alias     = 'LOCAL'
            iv_do_not_transport = abap_true
            iv_suppress_dialog  = abap_true ).
          COMMIT WORK AND WAIT.
          out->write( |3. grupo publicado no Gateway, alias LOCAL: "{ /iwfnd/cl_v4_cof_facade=>is_group_published( lv_grupo ) }"| ).
        ENDIF.
      CATCH cx_root INTO lx_erro.
        ROLLBACK WORK.
        WHILE lx_erro IS BOUND.
          out->write( |ERRO: { lx_erro->get_text( ) }| ).
          lx_erro = lx_erro->previous.
        ENDWHILE.
    ENDTRY.
  ENDMETHOD.
ENDCLASS.
