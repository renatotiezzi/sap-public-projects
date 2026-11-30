@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Os oito objetos: a regra'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_AIG_REGRA
  as select from zaig_regra as r
    left outer join zaig_rg_est as e on e.regra_id = r.regra_id
{
  key r.regra_id  as RegraId,
      r.titulo    as Titulo,
      r.vigia     as Vigia,
      r.gravidade as Gravidade,
      e.efeito    as Efeito,
      cast( case
        when e.ligada is null or e.ligada = '' then 'Desligada'
        when e.efeito = 'O' then 'Observando'
        when e.efeito = 'A' then 'Alertando'
        when e.efeito = 'M' then 'Escondendo'
        when e.efeito = 'B' or e.efeito = 'S' then 'Barrando'
        else 'Desligada' end as abap.char( 12 ) ) as Estado
}
