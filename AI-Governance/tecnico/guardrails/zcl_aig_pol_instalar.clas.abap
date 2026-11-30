CLASS zcl_aig_pol_instalar DEFINITION PUBLIC FINAL CREATE PUBLIC.
* AI Governance, 25/11/2026: as regras gerais das politicas que vem com o produto (os 4 perfis viram
* politicas: o limite por dia, os sistemas, o CPF/CNPJ). Roda de novo sem estragar: so preenche.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.

CLASS zcl_aig_pol_instalar IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    UPDATE zaig_perfil SET limite_dia = 500, sistemas = 'DEV,QAS', cpf_cnpj = 'M',
      descricao = 'Só leitura de uma lista curta de tabelas de cadastro, com os campos pessoais escondidos.'
      WHERE perfil_id = 'CONSULTA'.
    UPDATE zaig_perfil SET limite_dia = 1000, sistemas = 'DEV,QAS',
      descricao = 'Ler código ABAP do cliente (Z e Y), buscar objeto e ler o dicionário. Nenhuma leitura de dado.'
      WHERE perfil_id = 'DESENVOLVEDOR'.
    UPDATE zaig_perfil SET limite_dia = 2000, cpf_cnpj = 'M',
      descricao = 'O agente Investigador do produto: lê o registro da porta, os achados e as ordens de transporte.'
      WHERE perfil_id = 'INVESTIGADOR'.
    UPDATE zaig_perfil SET descricao = 'Não libera nada: o agente fica no cadastro, mas não entra.'
      WHERE perfil_id = 'BLOQUEADO'.
    COMMIT WORK.
    SELECT perfil_id FROM zaig_perfil ORDER BY perfil_id INTO TABLE @DATA(lt_perfil).
    LOOP AT lt_perfil INTO DATA(ls_perfil).
      out->write( |{ ls_perfil-perfil_id }:| ).
      LOOP AT zcl_aig_politica=>frases( ls_perfil-perfil_id ) INTO DATA(lv_frase).
        out->write( |  { lv_frase }| ).
      ENDLOOP.
    ENDLOOP.
    out->write( |Este sistema: { zcl_aig_politica=>sistema_atual( ) }| ).
  ENDMETHOD.
ENDCLASS.
