CLASS zcl_aig_gr_porque DEFINITION PUBLIC FINAL CREATE PUBLIC.
* AI Governance, 25/11/2026 (Guardrails 3.0): o porque de cada regra, em linguagem de negocio.
* E daqui que o app tira, para cada tipo de regra, o risco que ela evita e o efeito na chamada; e os modelos
* do assistente, as areas (as categorias de dado), o que e sensivel (a categoria) e os modos do bloqueio. Um lugar so: o JS nao
* tem texto de regra chumbado.
  PUBLIC SECTION.
    TYPES: BEGIN OF ty_regra,
             tipo        TYPE string,   " ONDE, QUANDO, FERRAMENTA, TABELA, LINHAS, HORA, DIA, CAMPOS, CPF_M, CPF_B, NADA
             grupo       TYPE string,   " Onde, Quando, O quê, Quanto, Dados protegidos
             grupo_id    TYPE string,   " ONDE, QUANDO, QUEM, OQUE, QUANTO, PROTEGIDOS (o codigo, para a tela traduzir)
             icone       TYPE string,
             titulo      TYPE string,
             porque      TYPE string,
             efeito      TYPE string,
             efeito_tipo TYPE string,   " barra, esconde, corta, avisa
           END OF ty_regra,
           ty_t_regra TYPE STANDARD TABLE OF ty_regra WITH EMPTY KEY.
    TYPES: BEGIN OF ty_modelo,
             id            TYPE string,
             titulo        TYPE string,
             para_quem     TYPE string,
             recomendacao  TYPE string,
             icone         TYPE string,
             base_perfil   TYPE string,   " o perfil do produto que serve de ponto de partida
           END OF ty_modelo,
           ty_t_modelo TYPE STANDARD TABLE OF ty_modelo WITH EMPTY KEY.
    TYPES: BEGIN OF ty_area,
             area     TYPE string,
             icone    TYPE string,
             padroes  TYPE string_table,
           END OF ty_area,
           ty_t_area TYPE STANDARD TABLE OF ty_area WITH EMPTY KEY.
    TYPES: BEGIN OF ty_sensivel,
             padrao TYPE string,
             motivo TYPE string,
           END OF ty_sensivel,
           ty_t_sensivel TYPE STANDARD TABLE OF ty_sensivel WITH EMPTY KEY.
    TYPES: BEGIN OF ty_modo,
             modo      TYPE string,
             titulo    TYPE string,
             icone     TYPE string,
             explica   TYPE string,
             quando    TYPE string,
           END OF ty_modo,
           ty_t_modo TYPE STANDARD TABLE OF ty_modo WITH EMPTY KEY.
    TYPES: BEGIN OF ty_ajuda,
             passo  TYPE string,
             titulo TYPE string,
             texto  TYPE string,
           END OF ty_ajuda,
           ty_t_ajuda TYPE STANDARD TABLE OF ty_ajuda WITH EMPTY KEY.

    CLASS-METHODS regras    RETURNING VALUE(rt) TYPE ty_t_regra.
    CLASS-METHODS regra     IMPORTING iv_tipo TYPE clike RETURNING VALUE(rs) TYPE ty_regra.
    "! O tipo de regra que um codigo de recusa da porta quebrou
    CLASS-METHODS tipo_do_motivo IMPORTING iv_motivo TYPE clike RETURNING VALUE(rv) TYPE string.
    CLASS-METHODS modelos   RETURNING VALUE(rt) TYPE ty_t_modelo.
    CLASS-METHODS areas     RETURNING VALUE(rt) TYPE ty_t_area.
    CLASS-METHODS area_de   IMPORTING iv_tabela TYPE clike RETURNING VALUE(rv) TYPE string.
    CLASS-METHODS sensiveis RETURNING VALUE(rt) TYPE ty_t_sensivel.
    "! Por que a tabela e sensivel (vazio = nao e)
    CLASS-METHODS sensivel  IMPORTING iv_tabela TYPE clike RETURNING VALUE(rv) TYPE string.
    CLASS-METHODS modos     RETURNING VALUE(rt) TYPE ty_t_modo.
    CLASS-METHODS ajudas    RETURNING VALUE(rt) TYPE ty_t_ajuda.
    CLASS-METHODS ferramenta_porque IMPORTING iv_ferramenta TYPE clike RETURNING VALUE(rv) TYPE string.
  PRIVATE SECTION.
    CLASS-METHODS casa IMPORTING iv_nome TYPE clike iv_padrao TYPE clike RETURNING VALUE(rv) TYPE abap_bool.
ENDCLASS.

CLASS zcl_aig_gr_porque IMPLEMENTATION.
  METHOD regras.
    rt = VALUE #(
      ( tipo = `ONDE` grupo = `Onde` icone = `sap-icon://it-system` titulo = `Sistemas permitidos`
        porque = `Uma IA testando em produção lê e pode expor dado real de cliente, de fornecedor e de negócio. Prender a IA ao DEV e ao QAS mantém os experimentos longe do dado verdadeiro.`
        efeito = `Barra a chamada` efeito_tipo = `barra` )
      ( tipo = `QUANDO` grupo = `Quando` icone = `sap-icon://history` titulo = `Horário`
        porque = `Fora do expediente ninguém está olhando. Uso de madrugada ou no fim de semana é o padrão clássico de credencial roubada ou de robô esquecido rodando.`
        efeito = `Barra a chamada` efeito_tipo = `barra` )
      ( tipo = `FERRAMENTA` grupo = `O quê` icone = `sap-icon://wrench` titulo = `Ferramentas liberadas`
        porque = `Cada ferramenta é uma porta para um tipo de dado: ler tabela traz dado de negócio, ler código expõe a lógica da empresa. Liberar só o que o trabalho pede diminui o estrago se a IA errar ou for enganada por um texto malicioso.`
        efeito = `Barra a ferramenta que nenhuma função do acesso usa` efeito_tipo = `barra` )
      ( tipo = `TABELA` grupo = `O quê` icone = `sap-icon://activity-items` titulo = `As funções e as categorias de dado`
        porque = `A função é o perímetro: ela alcança só as categorias de dado que o SAP reconhece. ` &&
                 `Salário, pagamento e senha ficam fora enquanto nenhuma função do acesso os alcançar, mesmo que a IA peça com jeito ou que alguém tente enganá-la.`
        efeito = `Barra o dado de categoria que nenhuma função libera` efeito_tipo = `barra` )
      ( tipo = `LINHAS` grupo = `Quanto` icone = `sap-icon://number-sign` titulo = `Linhas por resposta`
        porque = `Ler um cliente é trabalho; ler o cadastro inteiro é cópia da base. O teto de linhas impede a extração em massa numa chamada só.`
        efeito = `Corta a resposta no limite` efeito_tipo = `corta` )
      ( tipo = `HORA` grupo = `Quanto` icone = `sap-icon://fob-watch` titulo = `Chamadas por hora`
        porque = `Um pico de chamadas é sinal de robô em laço ou de raspagem de dados. O teto por hora segura o estrago enquanto alguém olha.`
        efeito = `Barra a chamada ao passar do teto` efeito_tipo = `barra` )
      ( tipo = `DIA` grupo = `Quanto` icone = `sap-icon://calendar` titulo = `Chamadas por dia`
        porque = `O teto do dia limita o custo e o volume total que sai do SAP, mesmo quando a IA espalha as chamadas ao longo das horas.`
        efeito = `Barra a chamada ao passar do teto` efeito_tipo = `barra` )
      ( tipo = `CAMPOS` grupo = `Dados protegidos` icone = `sap-icon://hide` titulo = `Campos escondidos`
        porque = `CPF, telefone, endereço e conta bancária são dado pessoal pela LGPD. A IA faz o trabalho sem precisar vê-los, e o que ela não vê ela não vaza.`
        efeito = `Esconde o campo; barra se a IA pedir o campo de propósito` efeito_tipo = `esconde` )
      ( tipo = `CPF_M` grupo = `Dados protegidos` icone = `sap-icon://private` titulo = `CPF e CNPJ em qualquer campo`
        porque = `CPF e CNPJ aparecem onde ninguém espera: texto livre, observação, nome de arquivo. A varredura em todos os campos pega o que a lista de campos não previu.`
        efeito = `Esconde o número (***)` efeito_tipo = `esconde` )
      ( tipo = `CPF_B` grupo = `Dados protegidos` icone = `sap-icon://private` titulo = `CPF e CNPJ em qualquer campo`
        porque = `CPF e CNPJ aparecem onde ninguém espera: texto livre, observação, nome de arquivo. Aqui a regra é dura: se a resposta traz um documento, ela não sai do SAP.`
        efeito = `Barra a resposta inteira` efeito_tipo = `barra` )
      ( tipo = `NADA` grupo = `O quê` icone = `sap-icon://locked` titulo = `Nada liberado`
        porque = `Quarentena: o agente continua no cadastro, com dono e histórico, mas não entra no SAP até alguém decidir o que ele pode fazer.`
        efeito = `Barra tudo` efeito_tipo = `barra` )
      ( tipo = `AGENTE` grupo = `Quem` icone = `sap-icon://employee` titulo = `Agente cadastrado e válido`
        porque = `Só entra quem tem dono, acesso e validade. IA sem cadastro, suspensa ou vencida não tem a quem responder pelo que fizer.`
        efeito = `Barra a chamada` efeito_tipo = `barra` ) ).
    " O codigo do grupo, para a tela nao comparar o texto em portugues (item 7, 27/11/2026)
    LOOP AT rt ASSIGNING FIELD-SYMBOL(<r>).
      <r>-grupo_id = SWITCH #( <r>-tipo WHEN `ONDE` THEN `ONDE` WHEN `QUANDO` THEN `QUANDO` WHEN `AGENTE` THEN `QUEM`
                               WHEN `LINHAS` OR `HORA` OR `DIA` THEN `QUANTO`
                               WHEN `CAMPOS` OR `CPF_M` OR `CPF_B` THEN `PROTEGIDOS` ELSE `OQUE` ).
    ENDLOOP.
  ENDMETHOD.

  METHOD regra.
    DATA(lt) = regras( ).
    rs = VALUE #( lt[ tipo = iv_tipo ] OPTIONAL ).
  ENDMETHOD.

  METHOD tipo_do_motivo.
    rv = SWITCH #( iv_motivo
      WHEN `SISTEMA_NAO_PERMITIDO`     THEN `ONDE`
      WHEN `FORA_DO_HORARIO`           THEN `QUANDO`
      WHEN `FERRAMENTA_FORA_DO_PERFIL` THEN `FERRAMENTA`
      WHEN `ALVO_FORA_DA_LISTA` OR `CATEGORIA_FORA_DO_ACESSO` THEN `TABELA`
      WHEN `ORCAMENTO_ESTOURADO`       THEN `HORA`
      WHEN `LIMITE_DIA_ESTOURADO`      THEN `DIA`
      WHEN `CAMPO_MASCARADO`           THEN `CAMPOS`
      WHEN `CPF_CNPJ_NA_RESPOSTA`      THEN `CPF_B`
      WHEN `PERFIL_BLOQUEADO`          THEN `NADA`
      WHEN `AGENTE_SUSPENSO` OR `AGENTE_VENCIDO` OR `NAO_E_AGENTE` THEN `AGENTE`
      ELSE `` ).
  ENDMETHOD.

  METHOD modelos.
    rt = VALUE #(
      ( id = `CONSULTA` titulo = `Consulta` icone = `sap-icon://search` base_perfil = `CONSULTA`
        para_quem = `Um assistente que responde perguntas de negócio: "qual o cadastro deste cliente?", "quais plantas temos?".`
        recomendacao = `O ponto de partida mais seguro para IA de usuário de negócio: só lê cadastro mestre e configuração, esconde os campos pessoais e o CPF/CNPJ, e não entra em produção.` )
      ( id = `DESENVOLVEDOR` titulo = `Desenvolvedor` icone = `sap-icon://source-code` base_perfil = `DESENVOLVEDOR`
        para_quem = `Um copiloto de programação: lê o código Z e Y, busca objetos e lê o dicionário.`
        recomendacao = `Para IA de desenvolvimento: vê o código do cliente, mas nenhuma linha de dado. Fica no DEV e no QAS.` )
      ( id = `SO-DEV` titulo = `Só DEV` icone = `sap-icon://lab` base_perfil = `SO-DEV`
        para_quem = `Uma prova de conceito ou um teste de ferramenta nova.`
        recomendacao = `Para experimentar sem risco: um alvo só, poucas chamadas por dia, só no DEV, e qualquer CPF/CNPJ barra a resposta.` )
      ( id = `INVESTIGADOR` titulo = `Investigador` icone = `sap-icon://inspection` base_perfil = `INVESTIGADOR`
        para_quem = `Um agente de auditoria que lê registros de acesso e ordens de transporte.`
        recomendacao = `Para agentes de segurança e auditoria: lê o registro da porta e as ordens, com as senhas sempre escondidas.` )
      ( id = `BLOQUEADO` titulo = `Bloqueado` icone = `sap-icon://locked` base_perfil = `BLOQUEADO`
        para_quem = `Um agente em quarentena, ou cadastrado antes de decidir o que ele pode fazer.`
        recomendacao = `Não libera nada. Use quando a IA ainda não foi aprovada ou quando algo estranho aconteceu.` ) ).
  ENDMETHOD.

  METHOD areas.
    " 25/11/2026: a area e a categoria de dado (ZCL_AIG_CATEGORIA), achada pelo SAP; nao ha lista de tabelas
    LOOP AT zcl_aig_categoria=>categorias( ) INTO DATA(ls_c).
      APPEND VALUE #( area = ls_c-titulo icone = ls_c-icone ) TO rt.
    ENDLOOP.
  ENDMETHOD.

  METHOD area_de.
    DATA(lv) = to_upper( condense( CONV string( iv_tabela ) ) ).
    IF lv = `*`.
      rv = `Qualquer tabela`.
      RETURN.
    ENDIF.
    rv = zcl_aig_categoria=>de( lv )-titulo.
  ENDMETHOD.

  METHOD sensiveis.
    " As categorias sensiveis (RH, pagamento, contabil, credencial, dado pessoal), nao uma lista de tabelas
    LOOP AT zcl_aig_categoria=>categorias( ) INTO DATA(ls_c) WHERE sensivel = abap_true.
      APPEND VALUE #( padrao = ls_c-categoria_id motivo = ls_c-descricao ) TO rt.
    ENDLOOP.
  ENDMETHOD.

  METHOD sensivel.
    DATA(lv) = to_upper( condense( CONV string( iv_tabela ) ) ).
    IF lv = `*`.
      rv = `Libera qualquer tabela, inclusive as de senha, pagamento e RH.`.
      RETURN.
    ENDIF.
    IF lv IS INITIAL OR lv CA '*%'.
      RETURN.
    ENDIF.
    DATA(ls_cat) = zcl_aig_categoria=>de( lv ).
    SELECT SINGLE sensivel FROM zaig_categ WHERE categoria_id = @ls_cat-categoria INTO @DATA(lv_sens).
    IF lv_sens = abap_true.
      rv = |É { zcl_aig_categoria=>frase_cat( ls_cat-categoria ) } ({ ls_cat-texto }).|.
    ENDIF.
  ENDMETHOD.

  METHOD modos.
    rt = VALUE #(
      ( modo = `D` titulo = `Desligado` icone = `sap-icon://status-inactive`
        explica = `A porta registra quem entra por fora do caminho (o RFC, o ADT ou o OData direto), mas ninguém é avisado nem barrado.`
        quando = `No começo, para conhecer o uso antes de mexer em alguém.` )
      ( modo = `A` titulo = `Avisar` icone = `sap-icon://bell`
        explica = `Quem entra por fora é registrado e o responsável recebe o aviso. Nada é barrado.`
        quando = `Na transição: as pessoas aprendem o caminho certo sem quebrar o trabalho de ninguém.` )
      ( modo = `B` titulo = `Bloquear` icone = `sap-icon://locked`
        explica = `O usuário técnico de uma IA cadastrada que entrar por fora da porta é travado.`
        quando = `Quando todas as IAs já passam pela porta. Teste antes com a simulação ligada.` ) ).
  ENDMETHOD.

  METHOD ajudas.
    rt = VALUE #(
      ( passo = `proposito` titulo = `Por que começar pelo propósito`
        texto = `Um acesso bom nasce do trabalho que a IA vai fazer, não de nomes de tabela. Descrever o propósito em uma frase ajuda quem aprova a entender o que está liberando, e fica gravado no acesso.` )
      ( passo = `modelo` titulo = `Por que partir de um modelo`
        texto = `Os modelos já trazem limites testados. Partir de um deles evita esquecer um controle (o CPF, o teto por dia) e você só ajusta o que for diferente.` )
      ( passo = `onde` titulo = `O risco de liberar produção`
        texto = `Em produção a IA lê dado real de clientes, fornecedores e funcionários. Comece pelo DEV e pelo QAS; produção só com um dono que responda pelo agente.` )
      ( passo = `oque` titulo = `O risco de uma função a mais`
        texto = `Cada função a mais é uma categoria de dado a mais que pode sair do SAP. Ligue só o que o propósito pede. ` &&
                `As funções de dado sensível (RH, pagamento, contábil, credencial, pessoal) aparecem marcadas, e as regras de governança valem por cima delas.` )
      ( passo = `quanto` titulo = `Por que limitar o volume`
        texto = `Os limites separam o uso normal da cópia em massa. Os valores recomendados cobrem o trabalho de uma pessoa com folga; um robô que passe disso é barrado e aparece no Monitor.` )
      ( passo = `protegido` titulo = `Dado pessoal e a LGPD`
        texto = `Esconder CPF, CNPJ, telefone, endereço e conta bancária deixa a IA trabalhar sem ver o dado pessoal. Barrar é mais duro: a resposta inteira não sai se tiver um documento.` )
      ( passo = `revisao` titulo = `Teste antes de salvar`
        texto = `Leia o acesso em frases, como o auditor vai ler. Use o teste ao lado: peça um dado que deveria passar e um que deveria ser barrado: a resposta diz a categoria e a função que libera.` )
      ( passo = `salvar` titulo = `Ligar os agentes`
        texto = `O acesso vale a partir da próxima chamada de cada IA ligada a ele. Uma IA tem um acesso só.` ) ).
  ENDMETHOD.

  METHOD ferramenta_porque.
    rv = SWITCH #( iv_ferramenta
      WHEN `sap_ler_tabela`       THEN `Traz linhas de dado de negócio: é a ferramenta de maior risco de vazamento.`
      WHEN `sap_descrever_tabela` THEN `Mostra só a estrutura da tabela (os campos), sem nenhum dado.`
      WHEN `sap_ler_fonte`        THEN `Mostra o código ABAP: expõe a lógica e as regras da empresa.`
      WHEN `sap_buscar_objeto`    THEN `Lista nomes de objetos do repositório, sem conteúdo.`
      ELSE `` ).
  ENDMETHOD.

  METHOD casa.
    DATA(lv_p) = to_upper( condense( CONV string( iv_padrao ) ) ).
    IF lv_p CA `*`.
      rv = xsdbool( iv_nome CP lv_p ).
    ELSE.
      rv = xsdbool( to_upper( condense( CONV string( iv_nome ) ) ) = lv_p ).
    ENDIF.
  ENDMETHOD.
ENDCLASS.
