@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Raio-X: achados com o ID do catalogo unico'
// Desde 25/11/2026 (catalogo unico): o achado gravado com o ID antigo do Raio-X (R0 a R18) sai com o ID de hoje
// (L00 a L18), pelo de/para (ZAIG_RG_DEPARA, origem L). Nada da ZAIG_RX_ACHADO e regravado.
define view entity ZAIG_RX_I_ACHN
  as select from    zaig_rx_achado as a
    left outer to one join zaig_rg_depara as d on  d.origem    = 'L'
                                                and d.id_antigo = a.regra
{
  key a.dia,
  key a.hora,
  key cast( coalesce( d.regra_id, cast( a.regra as abap.char( 6 ) ) ) as abap.char( 6 ) ) as regra,
  key a.usuario,
  key a.ip,
      a.regra        as regra_gravada,
      a.nome,
      a.gravidade,
      a.qtd,
      a.primeiro,
      a.ultimo,
      a.terminal,
      a.eventos,
      a.detalhe,
      a.coletado_em,
      a.coletado_por
}
