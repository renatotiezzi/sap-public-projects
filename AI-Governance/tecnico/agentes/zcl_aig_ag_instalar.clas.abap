CLASS zcl_aig_ag_instalar DEFINITION PUBLIC FINAL CREATE PUBLIC.
* Agentes do produto (AI Governance), 24/11/2026: a instalacao dos agentes (roda de novo sem estragar).
* 1) o cadastro dos seis agentes (so o Investigador ligado; os outros entram quando a classe existir);
* 2) o perfil INVESTIGADOR na Central: so leitura, das tabelas que o parecer precisa, com a senha mascarada;
* 3) o Investigador cadastrado como agente na Central, com o usuario que roda o motor;
* 4) o job ZAIG_AG_MOTOR de 5 em 5 minutos.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
    CONSTANTS c_modelo TYPE zaig_ag_cad-modelo VALUE 'claude-sonnet-5-5'.
  PRIVATE SECTION.
    METHODS agendar
      IMPORTING out TYPE REF TO if_oo_adt_classrun_out.
ENDCLASS.

CLASS zcl_aig_ag_instalar IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    DATA lv_agora TYPE timestampl.
    GET TIME STAMP FIELD lv_agora.

    " 1. Os seis agentes
    DATA lt_cad TYPE STANDARD TABLE OF zaig_ag_cad WITH EMPTY KEY.
    lt_cad = VALUE #( adaptador = zcl_aig_ia_anthropic=>c_adaptador modelo = c_modelo
                      max_passos = 12 max_tokens_dia = 2000000 alterado_por = sy-uname alterado_em = lv_agora
      ( agente_id = 'INVESTIGADOR' nome = 'Investigador' classe = 'ZCL_AIG_AG_INVESTIGADOR' ligado = 'X' gatilho = 'X'
        descricao = 'Dá o parecer sobre o caso do Raio-X: IA ou pessoa, normal ou estranho, por quê, o que fazer.' )
      ( agente_id = 'ATACANTE' nome = 'Atacante de prova' agenda = 'SEMANAL'
        descricao = 'Tenta dar a volta nos controles no DEV e no QAS e mostra o que foi pego e o que passou.' )
      ( agente_id = 'REV_ACESSOS' nome = 'Revisor de acessos' gatilho = 'X' agenda = 'TRIMESTRAL'
        descricao = 'Acha qual papel tirar e qual papel menor cobre o trabalho, com o pedido pronto.' )
      ( agente_id = 'REV_MUDANCA' nome = 'Revisor de mudança' gatilho = 'X'
        descricao = 'Compara o chamado com a ordem: faz o que foi pedido? o que mais toca? o risco.' )
      ( agente_id = 'REV_CODIGO' nome = 'Revisor de código' gatilho = 'X' agenda = 'SEMANAL'
        descricao = 'Segue o dado pelo código: o achado é explorável? e escreve a correção.' )
      ( agente_id = 'MAPEADOR' nome = 'Mapeador de dado pessoal' gatilho = 'X' agenda = 'MENSAL'
        descricao = 'Acha CPF, telefone e outros dados pessoais nas tabelas Z e no texto livre.' ) ).
    LOOP AT lt_cad INTO DATA(ls_cad).
      SELECT SINGLE ligado, classe FROM zaig_ag_cad WHERE agente_id = @ls_cad-agente_id INTO @DATA(ls_old).
      IF sy-subrc = 0 AND ls_cad-agente_id <> 'INVESTIGADOR'.
        " O que o cliente ja mexeu nao volta ao padrao
        ls_cad-ligado = ls_old-ligado.
        ls_cad-classe = ls_old-classe.
      ENDIF.
      MODIFY zaig_ag_cad FROM @ls_cad.
    ENDLOOP.
    out->write( |1. Agentes: { lines( lt_cad ) } no cadastro; ligado: INVESTIGADOR| ).

    " 2. O perfil INVESTIGADOR (so leitura)
    MODIFY zaig_perfil FROM @( VALUE #( perfil_id = 'INVESTIGADOR' nome = 'Investigador (agente do produto)'
      descricao = 'Só leitura do que o parecer de um caso do Raio-X precisa: achados, linha de base, registro da porta, agentes, exceções, usuários e transportes.'
      predefinido = 'X' criado_por = sy-uname criado_em = lv_agora alterado_por = sy-uname alterado_em = lv_agora
      local_alterado_em = lv_agora ) ).
    DATA(lv_masc)  = CONV zaig_permis-mascarados( 'BCODE, PASSCODE, PWDSALTEDHASH, CODVN, CODVC, PWDHISTORY, SECURITY_POLICY' ).
    MODIFY zaig_permis FROM TABLE @( VALUE #(
      mascarados = lv_masc chamadas_hora = 300 local_alterado_em = lv_agora
      ( perfil_id = 'INVESTIGADOR' ferramenta = 'sap_ler_tabela'       max_linhas = 200 )
      ( perfil_id = 'INVESTIGADOR' ferramenta = 'sap_descrever_tabela' max_linhas = 500 ) ) ).
    " O acesso por funcao (25/11, sem lista de tabelas): os registros do produto e os transportes, e o usuario
    " (a USR02 e credencial: a R06 vale por cima, e a senha sai mascarada)
    zcl_aig_funcao=>gravar_acesso( iv_perfil = 'INVESTIGADOR' it_funcoes = VALUE #( ( `LER_TECNICO` ) ( `LER_CREDENCIAL` ) ) ).
    out->write( |2. Perfil INVESTIGADOR: { zcl_aig_funcao=>frase_acesso( 'INVESTIGADOR' ) }, senha mascarada| ).

    " 3. O Investigador como agente na Central (o usuario que roda o motor)
    SELECT SINGLE @abap_true FROM zaig_agente WHERE agente_id = 'INVESTIGADOR' INTO @DATA(lv_tem).
    IF lv_tem = abap_false.
      INSERT zaig_agente FROM @( VALUE #( agente_id = 'INVESTIGADOR' nome = 'Investigador (agente do produto)'
        dono = 'AI Governance' usuario = sy-uname perfil_id = 'INVESTIGADOR' estado = 'A'
        valido_ate = CONV d( sy-datum + 365 ) criado_por = sy-uname criado_em = lv_agora
        alterado_por = sy-uname alterado_em = lv_agora local_alterado_em = lv_agora ) ).
    ENDIF.
    out->write( |3. Agente INVESTIGADOR na Central, com o usuário { sy-uname }| ).
    COMMIT WORK.

    " 4. O job
    agendar( out ).
  ENDMETHOD.

  METHOD agendar.
    CONSTANTS lc_job TYPE btcjob VALUE 'ZAIG_AG_MOTOR'.
    SELECT SINGLE @abap_true FROM tbtco
      WHERE jobname = @lc_job AND status IN ( 'S', 'R', 'Z', 'P' ) INTO @DATA(lv_ja).
    IF lv_ja = abap_true.
      out->write( `4. Job ZAIG_AG_MOTOR: já agendado` ).
      RETURN.
    ENDIF.
    DATA lv_num TYPE btcjobcnt.
    CALL FUNCTION 'JOB_OPEN'
      EXPORTING jobname = lc_job
      IMPORTING jobcount = lv_num
      EXCEPTIONS OTHERS = 1.
    IF sy-subrc <> 0.
      out->write( `4. Job ZAIG_AG_MOTOR: JOB_OPEN falhou` ).
      RETURN.
    ENDIF.
    SUBMIT zaig_ag_motor VIA JOB lc_job NUMBER lv_num AND RETURN.
    DATA(lv_ini) = CONV t( sy-uzeit + 120 ).
    CALL FUNCTION 'JOB_CLOSE'
      EXPORTING jobcount = lv_num jobname = lc_job
                sdlstrtdt = sy-datum sdlstrttm = lv_ini prdmins = 5
      EXCEPTIONS OTHERS = 1.
    out->write( COND #( WHEN sy-subrc = 0 THEN |4. Job ZAIG_AG_MOTOR { lv_num }: de 5 em 5 minutos, a partir de { lv_ini TIME = ISO }|
                        ELSE `4. Job ZAIG_AG_MOTOR: JOB_CLOSE falhou` ) ).
  ENDMETHOD.
ENDCLASS.

