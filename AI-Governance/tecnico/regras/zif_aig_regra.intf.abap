INTERFACE zif_aig_regra PUBLIC.
* Uma regra de governanca (AI Governance), 25/11/2026 (funcional/EF_MOTOR_DE_REGRAS.md 1.3): a interface de regra.
* Toda regra da porta e uma classe Z que implementa esta interface. O produto entrega as P (ZCL_AIG_REGRA_P01...);
* o cliente escreve a classe dele, no namespace dele, e a regra:
*   aparece sozinha na tela Regras (pelo DESCREVER), desligada ate alguem ligar;
*   e avaliada pela porta em toda chamada (pelo AVALIAR), com o efeito que a empresa escolher na tela.
* Sem BAdI nem enhancement (decisao de 25/11): o motor (ZCL_AIG_REGRAS) acha as classes pelo dicionario do SAP.
* A classe nao decide o efeito: ela diz o que achou (IO_CONTEXTO->ACHOU); barrar, alertar, esconder, suspender ou
* observar e o estado da regra na empresa (ZAIG_RG_EST), e a excecao de cada IA (ZAIG_RG_EXC) vale tambem para ela.
  "! Funcional/EF_MOTOR_DE_REGRAS.md: o DESCREVER traz a versao e as normas (RF03); o AVALIAR e puro, so le pelo
  "! contexto e nunca grava (RF04); a regra do cliente que da erro nao derruba a porta nem barra (RF08).
  "! A regra se descreve: ID, versao, normas, titulo, o porque, os parametros, os efeitos aceitos e o momento (antes da
  "! ferramenta, depois dela, sobre a resposta, ou no registro). Acrescenta uma linha por regra em CT_REGRAS.
  METHODS descrever
    CHANGING ct_regras TYPE zif_aig_rg_contexto=>ty_t_descricao.
  "! A regra olha a chamada: o agente, a ferramenta, os objetos tocados com a categoria, o sistema, a hora,
  "! as linhas, o historico e, no momento DEPOIS, o texto da resposta. Se achar, chama IO_CONTEXTO->ACHOU.
  METHODS avaliar
    IMPORTING io_contexto TYPE REF TO zif_aig_rg_contexto.
ENDINTERFACE.
