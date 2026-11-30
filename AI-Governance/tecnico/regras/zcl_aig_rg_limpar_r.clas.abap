CLASS zcl_aig_rg_limpar_r DEFINITION PUBLIC FINAL CREATE PUBLIC.
* AI Governance, 25/11/2026 (item 1 da docs/AUDITORIA_DE_PRODUTO.md, com o OK do Renato: "pode apagar as linhas R01
* a R19"): tira da ZAIG_RG_EST as 19 linhas R01 a R19, o estado antigo das regras da porta antes do catalogo unico.
* Elas eram copias das P01 a P18 e da F01, e o de/para (ZAIG_RG_DEPARA) guarda o historico do ID antigo.
* So apaga a lista exata abaixo; nao toca em nenhuma outra linha. Pode rodar de novo: o que ja saiu nao volta.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.

CLASS zcl_aig_rg_limpar_r IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    DATA lt_r TYPE RANGE OF zaig_rg_est-regra_id.
    lt_r = VALUE #( sign = 'I' option = 'EQ'
      ( low = 'R01' ) ( low = 'R02' ) ( low = 'R03' ) ( low = 'R04' ) ( low = 'R05' ) ( low = 'R06' ) ( low = 'R07' )
      ( low = 'R08' ) ( low = 'R09' ) ( low = 'R10' ) ( low = 'R11' ) ( low = 'R12' ) ( low = 'R13' ) ( low = 'R14' )
      ( low = 'R15' ) ( low = 'R16' ) ( low = 'R17' ) ( low = 'R18' ) ( low = 'R19' ) ).
    SELECT COUNT(*) FROM zaig_rg_depara WHERE origem = 'P' AND id_antigo IN @lt_r INTO @DATA(lv_dp).
    IF lv_dp < 19.
      out->write( |O de/para tem so { lv_dp } das 19: nada foi apagado.| ).
      RETURN.
    ENDIF.
    SELECT COUNT(*) FROM zaig_rg_est WHERE regra_id IN @lt_r INTO @DATA(lv_antes).
    DELETE FROM zaig_rg_est WHERE regra_id IN @lt_r.
    DATA(lv_apagadas) = sy-dbcnt.
    COMMIT WORK AND WAIT.
    SELECT COUNT(*) FROM zaig_rg_est WHERE regra_id IN @lt_r INTO @DATA(lv_depois).
    SELECT COUNT(*) FROM zaig_rg_est INTO @DATA(lv_total).
    out->write( |ZAIG_RG_EST: { lv_antes } linhas R antes, { lv_apagadas } apagadas, { lv_depois } depois; { lv_total } linhas ficaram.| ).
  ENDMETHOD.
ENDCLASS.
