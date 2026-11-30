INTERFACE zif_aig_rg_contexto PUBLIC.
* O contexto de uma regra (AI Governance), 25/11/2026 (funcional/EF_MOTOR_DE_REGRAS.md, RF04, RF05 e RF09).
* E tudo o que a regra pode ler no AVALIAR, e o unico caminho: a regra e pura (nao grava, nao muda o SAP, nao le
* o banco por fora daqui), entao o mesmo contexto da sempre o mesmo achado. Por ser interface, cada regra tem
* ABAP Unit com um contexto falso. A implementacao do produto e a ZCL_AIG_RG_CONTEXTO.
*   O que a regra le: a IA, o acesso (perfil), a ferramenta, os objetos tocados com a categoria, o sistema, o dia
*   e a hora, as linhas, as funcoes que a chamada exerce, o historico e, no momento DEPOIS, o texto da resposta;
*   no momento REGISTRO, o registro da chamada (ZAIG_CHAMADA).
*   Onde ela diz o que achou: ACHOU. Quem decide o efeito e o estado da regra na empresa (ZAIG_RG_EST) e a
*   excecao (ZAIG_RG_EXC), nunca a classe: o ACHOU de uma regra desligada, ou de uma IA com excecao, nao conta.
  CONSTANTS: c_antes    TYPE c LENGTH 1 VALUE 'A',
             c_depois   TYPE c LENGTH 1 VALUE 'D',
             c_registro TYPE c LENGTH 1 VALUE 'R'.
  CONSTANTS: c_barrar    TYPE c LENGTH 1 VALUE 'B',
             c_alertar   TYPE c LENGTH 1 VALUE 'A',
             c_esconder  TYPE c LENGTH 1 VALUE 'M',
             c_suspender TYPE c LENGTH 1 VALUE 'S',
             c_observar  TYPE c LENGTH 1 VALUE 'O'.
  TYPES: BEGIN OF ty_par,
           nome  TYPE string,
           valor TYPE string,
         END OF ty_par,
         ty_t_par TYPE SORTED TABLE OF ty_par WITH UNIQUE KEY nome,
         "! O estado de uma regra na empresa, com os parametros ja resolvidos (o recomendado onde a empresa nao mudou)
         BEGIN OF ty_estado,
           id      TYPE zaig_regra-regra_id,
           titulo  TYPE string,
           efeito  TYPE c LENGTH 1,
           params  TYPE ty_t_par,
           funcao  TYPE string,
           empresa TYPE zaig_rg_emp,
         END OF ty_estado,
         ty_t_estado TYPE SORTED TABLE OF ty_estado WITH UNIQUE KEY id,
         "! Um trecho da resposta a esconder: onde comeca, o tamanho e o que entra no lugar
         BEGIN OF ty_trecho,
           offset  TYPE i,
           length  TYPE i,
           mascara TYPE string,
         END OF ty_trecho,
         ty_t_trecho TYPE STANDARD TABLE OF ty_trecho WITH EMPTY KEY,
         "! O achado (RF09): a regra, a versao dela, o efeito aplicado, o texto, a quantidade e os objetos que causaram
         BEGIN OF ty_achado,
           regra   TYPE zaig_regra-regra_id,
           versao  TYPE i,
           efeito  TYPE c LENGTH 1,
           texto   TYPE string,
           qtd     TYPE i,
           objetos TYPE string_table,
           trechos TYPE ty_t_trecho,
           erro    TYPE abap_bool,
         END OF ty_achado,
         ty_t_achado TYPE STANDARD TABLE OF ty_achado WITH EMPTY KEY,
         BEGIN OF ty_objeto,
           nome      TYPE string,
           categoria TYPE string,
           frase     TYPE string,
         END OF ty_objeto,
         ty_t_objeto TYPE STANDARD TABLE OF ty_objeto WITH EMPTY KEY,
         BEGIN OF ty_parametro,
           nome        TYPE string,
           titulo      TYPE string,
           tipo        TYPE c LENGTH 1,
           recomendado TYPE string,
           ajuda       TYPE string,
         END OF ty_parametro,
         ty_t_parametro TYPE STANDARD TABLE OF ty_parametro WITH EMPTY KEY,
         "! O DESCREVER de uma regra (RF03): o que a tela Regras mostra e o que o motor precisa saber
         BEGIN OF ty_descricao,
           id            TYPE zaig_regra-regra_id,
           versao        TYPE i,              " a classe sobe quando muda o que a regra pega
           normas        TYPE string_table,   " os controles e normas que ela atende (LGPD art. 46, ISO 27001 A.8.16...)
           grupo         TYPE string,
           titulo        TYPE string,
           porque        TYPE string,
           como          TYPE string,
           gravidade     TYPE string,
           efeitos       TYPE string,         " os efeitos que a regra aceita: B A M S O
           efeito_padrao TYPE c LENGTH 1,
           momento       TYPE c LENGTH 1,     " A antes da ferramenta, D depois (a resposta), R no registro
           parametros    TYPE ty_t_parametro,
           classe        TYPE string,         " a classe que implementa (o motor preenche)
           produto       TYPE abap_bool,      " X = do AI Governance; vazio = do cliente
         END OF ty_descricao,
         ty_t_descricao TYPE STANDARD TABLE OF ty_descricao WITH EMPTY KEY.

  DATA momento    TYPE c LENGTH 1 READ-ONLY.
  DATA agente     TYPE zaig_agente READ-ONLY.
  DATA perfil     TYPE zaig_perfil READ-ONLY.
  DATA ferramenta TYPE string READ-ONLY.
  DATA alvo       TYPE string READ-ONLY.
  "! Os objetos tocados, cada um com a categoria de dado (ZCL_AIG_CATEGORIA)
  DATA objetos    TYPE ty_t_objeto READ-ONLY.
  "! A categoria e a frase do alvo ("PA0008 e dado de RH (grupo de autorizacao PA)")
  DATA categoria  TYPE string READ-ONLY.
  DATA frase      TYPE string READ-ONLY.
  "! As funcoes de IA que a chamada exerce (ZCL_AIG_FUNCAO)
  DATA funcoes    TYPE string_table READ-ONLY.
  DATA sistema    TYPE string READ-ONLY.
  DATA dia        TYPE d READ-ONLY.
  DATA hora       TYPE t READ-ONLY.
  DATA linhas     TYPE i READ-ONLY.
  "! Depois da ferramenta: o texto da resposta, como saiu da ferramenta
  DATA resposta   TYPE string READ-ONLY.
  "! No registro: a chamada como foi gravada
  DATA registro   TYPE zaig_chamada READ-ONLY.
  DATA achados    TYPE ty_t_achado READ-ONLY.

  "! A regra vale nesta chamada? (ligada na empresa e a IA sem excecao valida)
  METHODS vale
    IMPORTING iv_regra  TYPE clike
    RETURNING VALUE(rv) TYPE abap_bool.
  "! O estado da regra (o efeito e os parametros)
  METHODS regra
    IMPORTING iv_regra  TYPE clike
    RETURNING VALUE(rs) TYPE ty_estado.
  "! Um parametro da regra (o da empresa, senao o recomendado)
  METHODS par
    IMPORTING iv_regra  TYPE clike
              iv_nome   TYPE clike
    RETURNING VALUE(rv) TYPE string.
  "! As regras que valem agora (para a regra que olha outras, como a da empresa)
  METHODS regras
    RETURNING VALUE(rt) TYPE ty_t_estado.
  "! A chamada exerce a funcao?
  METHODS exerce
    IMPORTING iv_funcao TYPE clike
    RETURNING VALUE(rv) TYPE abap_bool.
  "! O historico: as chamadas que passaram (0 = hoje; senao, nos ultimos N segundos)
  METHODS chamadas
    IMPORTING iv_segundos TYPE i
    RETURNING VALUE(rv)   TYPE i.
  "! O historico: as chamadas barradas desde um momento
  METHODS barradas
    IMPORTING iv_desde  TYPE timestampl
    RETURNING VALUE(rv) TYPE i.
  "! O historico: a IA ja exerceu a funcao hoje?
  METHODS usou_hoje
    IMPORTING iv_funcao TYPE clike
    RETURNING VALUE(rv) TYPE abap_bool.
  "! Quantas IAs usam o mesmo usuario SAP desta
  METHODS ias_do_usuario
    RETURNING VALUE(rv) TYPE i.
  "! O tipo do usuario SAP da IA (USR02-USTYP: A dialogo, B sistema, C comunicacao, S servico)
  METHODS tipo_do_usuario
    RETURNING VALUE(rv) TYPE string.
  "! O nome de negocio de uma funcao de IA ("Ler dado de RH")
  METHODS titulo_da_funcao
    IMPORTING iv_funcao TYPE clike
    RETURNING VALUE(rv) TYPE string.
  "! Os trechos de um padrao PCRE na resposta, cada um escondido (letras e numeros viram *)
  METHODS trechos
    IMPORTING iv_pcre   TYPE string
    RETURNING VALUE(rt) TYPE ty_t_trecho.
  "! A regra achou: o motor aplica o efeito que a empresa escolheu. Sem titulo: o texto vai inteiro.
  "! Os objetos: os que causaram o achado (vazio = o alvo da chamada)
  METHODS achou
    IMPORTING iv_regra   TYPE clike
              iv_texto   TYPE string
              iv_versao  TYPE i OPTIONAL
              iv_qtd     TYPE i DEFAULT 1
              it_objetos TYPE string_table OPTIONAL
              it_trechos TYPE ty_t_trecho OPTIONAL
              iv_inteiro TYPE abap_bool DEFAULT abap_false.
ENDINTERFACE.
