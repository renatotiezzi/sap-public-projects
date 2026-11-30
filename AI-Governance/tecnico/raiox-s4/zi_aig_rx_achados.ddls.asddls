@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Monitor MCP: achados gravados'
@Metadata.ignorePropagatedAnnotations: true
// O tipo do usuario (decisao de 18/11/2026): pessoa (dialogo), tecnico (sistema, comunicacao, servico, referencia),
// usuario entregue pela SAP e achado sem usuario (rede ou varios usuarios).
// A situacao (23/11/2026): 'Aceito' quando uma excecao valida cobre a regra e o usuario; senao 'Aberto'.
// Desde 25/11/2026 (catalogo unico): a Regra e o ID de hoje (L00 a L18), tambem no achado gravado antes, e o
// Nome e o do catalogo (ZAIG_REGRA); a variante que o motor gravou fica em Detalhe.
define root view entity ZI_AIG_RX_ACHADOS
  as select from    ZAIG_RX_I_ACHN as a
    left outer to one join zaig_regra as r on r.regra_id = a.regra
    left outer to one join usr02 as u on u.bname = a.usuario
    left outer to one join ZAIG_RX_I_EXCV as e1 on  e1.Regra   = a.regra
                                                and e1.Usuario = a.usuario
    left outer to one join ZAIG_RX_I_EXCV as e2 on  e2.Regra   = '*'
                                                and e2.Usuario = a.usuario
{
  key a.dia          as Dia,
  key a.hora         as Hora,
  key a.regra        as Regra,
  key a.usuario      as Usuario,
  key a.ip           as Ip,
      cast( case
        when a.usuario = '' or a.usuario like '(%' then 'Sem usuário'
        when a.usuario like 'SAP%' or a.usuario = 'DDIC' or a.usuario = 'TMSADM'
          or a.usuario = 'EARLYWATCH' or a.usuario = 'BGRRFDEST' then 'Usuário da SAP'
        when u.ustyp = 'A' then 'Pessoa'
        when u.ustyp is null then 'Sem cadastro'
        else 'Técnico'
      end as abap.char( 20 ) ) as TipoUsuario,
      cast( case when e1.Regra is not null or e2.Regra is not null then 'Aceito' else 'Aberto' end as abap.char( 6 ) ) as Situacao,
      cast( coalesce( r.titulo, cast( a.nome as abap.char( 120 ) ) ) as abap.char( 120 ) ) as Nome,
      a.gravidade    as Gravidade,
      cast( case a.gravidade when 'CRITICA' then 1 when 'ALTA' then 1 when 'MEDIA' then 2 else 0 end as abap.int1 ) as Criticidade,
      cast( case a.gravidade when 'CRITICA' then 3 when 'ALTA' then 2 when 'MEDIA' then 1 else 0 end as abap.int1 ) as GravidadeNum,
      a.qtd          as Quantidade,
      cast( 1 as abap.int4 ) as Achados,
      a.primeiro     as Primeiro,
      a.ultimo       as Ultimo,
      a.terminal     as Terminal,
      a.eventos      as Eventos,
      a.detalhe      as Detalhe,
      a.coletado_em  as ColetadoEm
}
where a.regra <> 'OK'
