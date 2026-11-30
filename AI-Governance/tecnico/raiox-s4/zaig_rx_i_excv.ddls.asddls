@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Raio-X: excecoes validas hoje'
@Metadata.ignorePropagatedAnnotations: true
// Um par (regra, usuario) por linha, so das excecoes que ainda valem. Regra '*' vale para todas as regras do usuario.
// Desde 25/11/2026 (catalogo unico): a excecao do log mora na ZAIG_RG_EXC (o sujeito e o usuario SAP; L* = todas);
// as da ZAIG_RX_EXC antiga continuam valendo, com o ID traduzido pelo de/para.
define view entity ZAIG_RX_I_EXCV
  as select distinct from zaig_rx_exc as x
    left outer to one join zaig_rg_depara as d on  d.origem    = 'L'
                                                and d.id_antigo = x.regra
{
  key cast( coalesce( d.regra_id, cast( x.regra as abap.char( 6 ) ) ) as abap.char( 6 ) ) as Regra,
  key x.usuario as Usuario
}
where x.valido_ate >= $session.system_date
union
  select distinct from zaig_rg_exc as g
{
  key cast( case g.regra_id when 'L*' then '*' else g.regra_id end as abap.char( 6 ) ) as Regra,
  key cast( g.agente_id as abap.char( 40 ) ) as Usuario
}
where g.regra_id like 'L%'
  and ( g.valido_ate >= $session.system_date or g.valido_ate = '00000000' )
