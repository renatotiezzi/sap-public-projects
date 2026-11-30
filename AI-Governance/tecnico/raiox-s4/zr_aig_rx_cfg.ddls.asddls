@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Raio-X: a configuracao (base)'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZR_AIG_RX_CFG
  as select from zaig_rx_cfg
{
  key id                as Id,
      aviso_modo        as AvisoModo,
      cast( case aviso_modo
        when 'S' then 'Simular (não envia)'
        when 'E' then 'Enviar'
        else 'Desligado'
      end as abap.char( 20 ) ) as ModoTexto,
      aviso_gravidade   as AvisoGravidade,
      cast( case aviso_gravidade
        when 'A' then 'Alta e crítica'
        else 'Só crítica'
      end as abap.char( 20 ) ) as GravidadeTexto,
      destinatarios     as Destinatarios,
      vigia_horas       as VigiaHoras,
      @Semantics.user.localInstanceLastChangedBy: true
      alterado_por      as AlteradoPor,
      @Semantics.systemDateTime.lastChangedAt: true
      alterado_em       as AlteradoEm,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      local_alterado_em as LocalAlteradoEm
}
