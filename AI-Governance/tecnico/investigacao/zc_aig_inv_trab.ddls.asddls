@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Investigacao: o trabalho identificado'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZC_AIG_INV_TRAB
  as select from zaig_inv_trab
{
  key id            as Id,
      sujeito_tipo  as SujeitoTipo,
      sujeito       as Sujeito,
      usuario       as Usuario,
      agente_id     as AgenteId,
      de            as De,
      ate           as Ate,
      seq           as Seq,
      tipo_tema     as TipoTema,
      tema          as Tema,
      chave         as Chave,
      confianca     as Confianca,
      risco         as Risco,
      risco_num     as RiscoNum,
      resumo        as Resumo,
      porque_risco  as PorqueRisco,
      ticket        as Ticket,
      ticket_achado as TicketAchado,
      objetos       as Objetos,
      ordens        as Ordens,
      tabelas       as Tabelas,
      chamadas      as Chamadas,
      origem        as Origem,
      criado        as Criado
}
