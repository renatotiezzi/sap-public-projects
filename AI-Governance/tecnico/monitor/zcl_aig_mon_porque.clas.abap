CLASS zcl_aig_mon_porque DEFINITION PUBLIC FINAL CREATE PUBLIC.
* Monitor MCP 3.0 (AI Governance), 25/11/2026: o porque de cada regra do Raio-X e de cada motivo de
* chamada barrada, em linguagem de negocio. Mora no backend (nao no JS) para o mesmo texto servir a tela,
* o aviso e o Investigador.
  PUBLIC SECTION.
    TYPES: BEGIN OF ty_regra,
             regra      TYPE string,
             nome       TYPE string,
             gravidade  TYPE string,
             icone      TYPE string,
             porque     TYPE string,
             o_que_ver  TYPE string,
           END OF ty_regra,
           ty_t_regra TYPE STANDARD TABLE OF ty_regra WITH EMPTY KEY.
    "! O nome, a gravidade, o porque e o que olhar de uma regra do log (L00 a L18; o ID antigo R0 a R18 tambem).
    "! Desde 25/11/2026 (catalogo unico) o nome e a gravidade sao os do catalogo (ZAIG_REGRA): o mesmo em toda tela.
    CLASS-METHODS regra IMPORTING iv_regra TYPE csequence RETURNING VALUE(rs) TYPE ty_regra.
    "! Todas as regras
    CLASS-METHODS regras RETURNING VALUE(rt) TYPE ty_t_regra.
    "! O motivo de uma chamada barrada pela porta, em frase
    CLASS-METHODS motivo IMPORTING iv_motivo TYPE csequence RETURNING VALUE(rv) TYPE string.
ENDCLASS.

CLASS zcl_aig_mon_porque IMPLEMENTATION.
  METHOD regras.
    rt = VALUE #(
      ( regra = `L00` nome = `O Raio-X ficou cego` gravidade = `CRITICA` icone = `sap-icon://hide`
        porque = `Uma fonte de auditoria parou de responder. Enquanto estiver cega, qualquer coisa pode acontecer sem deixar rastro: é o primeiro passo de quem quer agir sem ser visto.`
        o_que_ver = `Confira a coleta e o log de auditoria (SM19/RSAU_CONFIG) e por que a fonte parou.` )
      ( regra = `L01` nome = `Senha errada repetida` gravidade = `ALTA` icone = `sap-icon://locked`
        porque = `Muitas tentativas de senha seguidas são o sinal clássico de alguém tentando adivinhar o acesso de outra pessoa, ou de um robô com senha velha travando o usuário.`
        o_que_ver = `Veja se a origem é conhecida e se o dono do usuário reconhece as tentativas.` )
      ( regra = `L02` nome = `Senha trafegando sem criptografia` gravidade = `MEDIA` icone = `sap-icon://unlocked`
        porque = `Conexão sem criptografia deixa a senha e o dado passarem abertos pela rede: qualquer um no caminho pode copiar.`
        o_que_ver = `Peça ao Basis ligar o SNC/HTTPS para essa conexão.` )
      ( regra = `L03` nome = `Leitura genérica de tabela` gravidade = `ALTA` icone = `sap-icon://table-view`
        porque = `Ler tabela "crua" pula as regras de negócio e as autorizações das transações: é a porta mais curta para tirar dado do SAP em massa.`
        o_que_ver = `Que tabela foi lida e se o usuário precisava dela para o trabalho.` )
      ( regra = `L04` nome = `Ferramenta de desenvolvimento usada` gravidade = `ALTA` icone = `sap-icon://wrench`
        porque = `Debug e SQL direto permitem mudar valores em memória e ler qualquer dado, sem rastro de negócio. Em produção, é uso de alto risco.`
        o_que_ver = `Se havia chamado aberto que justifique o debug ou o SQL.` )
      ( regra = `L05` nome = `Usuário técnico usado por gente` gravidade = `CRITICA` icone = `sap-icon://person-placeholder`
        porque = `Usuário técnico (de integração ou de robô) não é de ninguém. Quando alguém entra com ele na tela, ninguém responde pelo que foi feito.`
        o_que_ver = `Quem tem a senha desse usuário e de onde veio o logon.` )
      ( regra = `L06` nome = `Mexeu no registro de auditoria` gravidade = `CRITICA` icone = `sap-icon://delete`
        porque = `Desligar ou apagar a auditoria é apagar as pegadas. Quase nunca é rotina: é o que se faz antes ou depois de algo que não pode aparecer.`
        o_que_ver = `Quem mudou, o que mudou e se havia mudança aprovada.` )
      ( regra = `L07` nome = `Usuário ou acesso alterado` gravidade = `MEDIA` icone = `sap-icon://key-user-settings`
        porque = `Criar usuário ou dar acesso fora do fluxo de aprovação é como alguém ganha poder que não deveria ter, ou cria uma porta dos fundos.`
        o_que_ver = `Se a mudança tem chamado e aprovação.` )
      ( regra = `L08` nome = `Download de dado para arquivo` gravidade = `MEDIA` icone = `sap-icon://download`
        porque = `Arquivo baixado sai do controle do SAP: pode ir para e-mail, pendrive ou nuvem pessoal.`
        o_que_ver = `Que dado foi baixado e para quê.` )
      ( regra = `L09` nome = `Transação de leitura de tabela` gravidade = `MEDIA` icone = `sap-icon://inspection`
        porque = `SE16 e afins mostram tabela inteira, sem filtro de negócio. Úteis para suporte, mas o caminho preferido para olhar dado que não é seu.`
        o_que_ver = `Que tabela foi aberta e se combina com o trabalho da pessoa.` )
      ( regra = `L10` nome = `SQL livre pelo Eclipse` gravidade = `ALTA` icone = `sap-icon://syntax`
        porque = `O SQL do Eclipse (ADT) lê qualquer tabela sem passar pela tela de negócio. É o equivalente a abrir o banco direto.`
        o_que_ver = `Que consulta foi feita e em que sistema.` )
      ( regra = `L11` nome = `Leitor genérico por RFC` gravidade = `ALTA` icone = `sap-icon://connected`
        porque = `Funções como RFC_READ_TABLE deixam um programa de fora tirar tabela inteira do SAP, sem tela e sem ninguém ver.`
        o_que_ver = `Que programa chamou, de que IP e que tabela levou.` )
      ( regra = `L12` nome = `O mesmo usuário de vários lugares` gravidade = `MEDIA` icone = `sap-icon://world`
        porque = `Uma pessoa não está em dois lugares ao mesmo tempo. O mesmo usuário vindo de vários IPs é senha compartilhada ou roubada.`
        o_que_ver = `Quais IPs e se o dono reconhece cada um.` )
      ( regra = `L13` nome = `Código executado pelo Eclipse` gravidade = `MEDIA` icone = `sap-icon://play`
        porque = `Rodar código pelo Eclipse (teste, console) executa qualquer coisa com o acesso do usuário, fora do fluxo de transporte.`
        o_que_ver = `Que classe rodou e em que sistema.` )
      ( regra = `L14` nome = `Código criado ou ativado` gravidade = `MEDIA` icone = `sap-icon://create`
        porque = `Código novo muda o comportamento do sistema. Fora do DEV, ou sem ordem de transporte, é mudança sem controle.`
        o_que_ver = `Qual objeto, em que ordem e com que chamado.` )
      ( regra = `L15` nome = `Comando do sistema por RFC` gravidade = `CRITICA` icone = `sap-icon://alert`
        porque = `Executar comando ou código no servidor por RFC é o controle total da máquina, de fora para dentro.`
        o_que_ver = `Quem chamou, de onde e que comando foi.` )
      ( regra = `L16` nome = `Dado lido por OData` gravidade = `ALTA` icone = `sap-icon://cloud`
        porque = `Serviço OData com dado de pessoa ou volume alto é o caminho mais fácil para um app ou uma IA tirar cadastro em massa.`
        o_que_ver = `Que serviço, quantas chamadas e quem é o app ou a IA.` )
      ( regra = `L17` nome = `Fora do normal do usuário` gravidade = `MEDIA` icone = `sap-icon://trend-up`
        porque = `Um usuário que de repente faz muito mais do que costuma, ou aparece pela primeira vez, pode estar com a senha roubada ou rodando um robô.`
        o_que_ver = `Compare com o dia a dia dele e veja o que mudou.` )
      ( regra = `L18` nome = `SAP GUI automatizado` gravidade = `ALTA` icone = `sap-icon://robot`
        porque = `Script ou robô no SAP GUI repete ações sem ninguém olhar, com o acesso de uma pessoa: erro e abuso em escala.`
        o_que_ver = `Se o robô é homologado e quem responde por ele.` )
      ( regra = `F01` nome = `IA por fora da porta` gravidade = `ALTA` icone = `sap-icon://journey-depart`
        porque = `A IA cadastrada que usa o SAP por outro caminho (RFC, SQL do Eclipse, OData, SE16) escapa de todas as regras da porta.`
        o_que_ver = `Por qual regra do log ela apareceu, e quem deu esse caminho ao usuário dela.` ) ).
    " O nome e a gravidade de cada uma: os do catalogo unico
    LOOP AT rt ASSIGNING FIELD-SYMBOL(<r>).
      DATA(ls_cat) = zcl_aig_catalogo=>uma( <r>-regra ).
      IF ls_cat-titulo IS NOT INITIAL.
        <r>-nome = ls_cat-titulo.
        IF ls_cat-gravidade IS NOT INITIAL.
          <r>-gravidade = ls_cat-gravidade.
        ENDIF.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD regra.
    DATA(lt) = regras( ).
    DATA(lv_id) = CONV string( zcl_aig_catalogo=>id( iv_origem = zcl_aig_catalogo=>c_log iv_id = iv_regra ) ).
    rs = VALUE #( lt[ regra = lv_id ] OPTIONAL ).
    IF rs IS INITIAL.
      rs = VALUE #( regra = iv_regra nome = |Regra { iv_regra }| gravidade = `MEDIA` icone = `sap-icon://warning`
                    porque = `Regra do log sem descrição cadastrada.` ).
      rs-nome = COND #( WHEN zcl_aig_catalogo=>titulo( lv_id ) IS NOT INITIAL THEN zcl_aig_catalogo=>titulo( lv_id ) ELSE rs-nome ).
    ENDIF.
  ENDMETHOD.

  METHOD motivo.
    rv = SWITCH #( iv_motivo
      WHEN `SISTEMA_NAO_PERMITIDO`     THEN `A política não libera este sistema.`
      WHEN `FORA_DO_HORARIO`           THEN `Fora do horário que a política permite.`
      WHEN `FERRAMENTA_FORA_DO_PERFIL` THEN `Pediu uma ferramenta que a política não libera.`
      WHEN `ALVO_FORA_DA_LISTA`        THEN `Pediu uma tabela ou objeto fora da lista da política.`
      WHEN `CATEGORIA_FORA_DO_ACESSO`  THEN `Pediu um dado de categoria que nenhuma função do acesso libera.`
      WHEN `ORCAMENTO_ESTOURADO`       THEN `Passou do limite de chamadas por hora.`
      WHEN `LIMITE_DIA_ESTOURADO`      THEN `Passou do limite de chamadas por dia.`
      WHEN `CAMPO_MASCARADO`           THEN `Pediu um campo que a política esconde.`
      WHEN `CPF_CNPJ_NA_RESPOSTA`      THEN `A resposta tinha CPF ou CNPJ.`
      WHEN `PERFIL_BLOQUEADO`          THEN `A política dele é Bloqueado.`
      WHEN `AGENTE_SUSPENSO`           THEN `O agente está suspenso.`
      WHEN `AGENTE_VENCIDO`            THEN `O cadastro do agente venceu.`
      WHEN `NAO_E_AGENTE`              THEN `O usuário não é um agente cadastrado.`
      WHEN `METODO_DESCONHECIDO`       THEN `Pediu um método que a porta não conhece.`
      WHEN `SEM_LICENCA`               THEN `O produto estava sem licença válida (não é culpa do agente).`
      WHEN `REGRA_DE_GOVERNANCA`       THEN `Barrada por uma regra do catálogo, por cima do acesso da IA.`
      WHEN ``                          THEN ``
      ELSE iv_motivo ).
  ENDMETHOD.
ENDCLASS.
