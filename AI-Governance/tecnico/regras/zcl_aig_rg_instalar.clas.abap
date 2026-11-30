CLASS zcl_aig_rg_instalar DEFINITION PUBLIC FINAL CREATE PUBLIC.
* Regras de governanca (AI Governance), 25/11/2026: carrega o catalogo unico (P01 a P18 na porta, L00 a L19 no
* log, F01 por fora; os parametros com o valor recomendado) e os 4 modelos (Essencial, LGPD, Financeiro SOX,
* Desenvolvimento com IA), que cobrem os dois lados. O de/para dos IDs antigos vai para a ZAIG_RG_DEPARA; o estado
* e as excecoes de antes sao copiados para o ID novo (as linhas antigas ficam como estao).
* Pode rodar de novo: o catalogo e os modelos sao do produto e sao regravados; a escolha da empresa
* (ZAIG_RG_EST: ligada, efeito, parametros; o modelo ativo; as excecoes; as regras criadas) nunca e apagada.
* Na primeira vez, cada regra nasce como vem de fabrica (o Essencial ligado).
* 25/11/2026: P06, P08, P09 e P10 (as R06, R08, R09 e R10 de antes) olham a funcao (ZAIG_REGRA-FUNCAO), e nao mais o parametro TABELAS, que saiu.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
    "! Instala; devolve o que fez
    CLASS-METHODS instalar
      RETURNING VALUE(rt) TYPE string_table.
ENDCLASS.

CLASS zcl_aig_rg_instalar IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    LOOP AT instalar( ) INTO DATA(lv).
      out->write( lv ).
    ENDLOOP.
  ENDMETHOD.

  METHOD instalar.
    DATA lt_regra TYPE STANDARD TABLE OF zaig_regra WITH EMPTY KEY.
    DATA lt_par   TYPE STANDARD TABLE OF zaig_rg_par WITH EMPTY KEY.
    DATA lt_mod   TYPE STANDARD TABLE OF zaig_rg_modelo WITH EMPTY KEY.
    DATA lt_mrg   TYPE STANDARD TABLE OF zaig_modelo_rg WITH EMPTY KEY.
    DATA lv_agora TYPE timestampl.
    GET TIME STAMP FIELD lv_agora.

    lt_regra = VALUE #(
      ( regra_id = 'P01' grupo = 'IDENTIDADE' ordem = 1 efeito_padrao = 'B' efeitos = 'B' ligada_fabrica = 'X' disponivel = 'X' vigia = 'P'
        titulo = 'Só entra IA cadastrada, com dono e dentro da validade'
        porque = 'IA sem dono não tem a quem responder pelo que fizer. A validade obriga alguém a renovar, ou seja, a olhar de novo.'
        referencia = 'ISO 27001 A.5.16 (gestão de identidade)'
        como = 'A porta confere o cadastro, o dono, o estado e a validade da IA antes de tudo.' )
      ( regra_id = 'P02' grupo = 'IDENTIDADE' ordem = 2 efeito_padrao = 'A' efeitos = 'AB' ligada_fabrica = 'X' disponivel = 'X' vigia = 'P'
        titulo = 'Cada IA com o seu usuário técnico'
        porque = 'Com usuário compartilhado não se sabe quem fez o quê: o log mistura a pessoa e a IA.'
        referencia = 'SOX (segregação), ISO 27001 A.5.16'
        como = 'Usuário com mais de uma IA, ou de tipo de pessoa (diálogo), quebra a regra.' )
      ( regra_id = 'P03' grupo = 'IDENTIDADE' ordem = 3 efeito_padrao = 'A' efeitos = 'AB' ligada_fabrica = '' disponivel = 'X' vigia = 'P'
        titulo = 'Validade de no máximo 12 meses'
        porque = 'O acesso de IA esquecido é o acesso que ninguém revisa.'
        referencia = 'ISO 27001 A.5.18 (revisão de acesso)'
        como = 'IA sem validade, ou com validade além do teto, quebra a regra.' )
      ( regra_id = 'P04' grupo = 'ONDE' ordem = 4 efeito_padrao = 'B' efeitos = 'BA' ligada_fabrica = 'X' disponivel = 'X' vigia = 'P'
        titulo = 'IA não entra em produção, a não ser as liberadas uma a uma'
        porque = 'Em produção a IA lê dado real de cliente, de fornecedor e de negócio. Experimento fica no DEV e no QAS.'
        referencia = 'Boa prática SAP, ISO 27001 A.8.31'
        como = 'Nos sistemas da lista só entra a IA com exceção. Os sistemas do acesso de cada IA valem por baixo.' )
      ( regra_id = 'P05' grupo = 'ONDE' ordem = 5 efeito_padrao = 'B' efeitos = 'BA' ligada_fabrica = '' disponivel = 'X' vigia = 'P'
        titulo = 'Em produção, só leitura e só no horário comercial'
        porque = 'Quando a empresa libera produção, o risco fica no horário em que alguém está olhando.'
        referencia = 'SOX'
        como = 'Nos sistemas da lista, fora do horário, a chamada quebra a regra (as ferramentas de hoje só leem).' )
      ( regra_id = 'P06' grupo = 'DADO' ordem = 6 efeito_padrao = 'B' efeitos = 'BA' ligada_fabrica = 'X' disponivel = 'X' vigia = 'P'
        titulo = 'Senha, credencial e segredo nunca saem'
        porque = 'Uma senha lida por IA pode parar num prompt, num log ou num modelo de fora.'
        referencia = 'ISO 27001 A.5.17'
        como = 'A chamada que faz Ler credencial (o dado que o SAP diz ser credencial e segredo) quebra a regra, antes do acesso da IA.'
        funcao = 'LER_CREDENCIAL' )
      ( regra_id = 'P07' grupo = 'DADO' ordem = 7 efeito_padrao = 'M' efeitos = 'MBA' ligada_fabrica = 'X' disponivel = 'X' vigia = 'P'
        titulo = 'CPF e CNPJ saem escondidos, em qualquer campo'
        porque = 'A IA não precisa do documento para fazer o trabalho. Escondido, ele não vaza.'
        referencia = 'LGPD art. 6º (necessidade)'
        como = 'Todo CPF e CNPJ válido (dígito conferido) na resposta sai como ***, ou barra a chamada.' )
      ( regra_id = 'P08' grupo = 'DADO' ordem = 8 efeito_padrao = 'B' efeitos = 'BA' ligada_fabrica = 'X' disponivel = 'X' vigia = 'P'
        titulo = 'Dado de RH e salário nunca sai'
        porque = 'Salário e dado de funcionário são o vazamento mais caro e o mais visível.'
        referencia = 'LGPD art. 11 (dado sensível)'
        como = 'A chamada que faz Ler dado de RH (infotipo, folha, estrutura, e as views e os CDS por cima) quebra a regra.'
        funcao = 'LER_RH' )
      ( regra_id = 'P09' grupo = 'DADO' ordem = 9 efeito_padrao = 'B' efeitos = 'BA' ligada_fabrica = '' disponivel = 'X' vigia = 'P'
        titulo = 'Dado bancário nunca sai'
        porque = 'Com conta bancária se faz fraude de pagamento.'
        referencia = 'LGPD, PCI'
        como = 'A chamada que faz Ler pagamento e dado bancário (conta, banco, pagamento) quebra a regra.'
        funcao = 'LER_PAGAMENTO' )
      ( regra_id = 'P10' grupo = 'DADO' ordem = 10 efeito_padrao = 'B' efeitos = 'BA' ligada_fabrica = 'X' disponivel = 'X' vigia = 'P'
        titulo = 'Lançamento contábil só com liberação'
        porque = 'O razão mostra margem, salário e pagamento a pessoa física. É dado de diretoria.'
        referencia = 'SOX'
        como = 'A chamada que faz Ler contábil (lançamento, razão, custo) quebra a regra; a liberação é a exceção por IA.'
        funcao = 'LER_CONTABIL' )
      ( regra_id = 'P11' grupo = 'DADO' ordem = 11 efeito_padrao = 'B' efeitos = 'BA' ligada_fabrica = '' disponivel = 'X' vigia = 'P'
        titulo = 'No máximo 500 linhas por chamada'
        porque = 'Uma chamada que traz a tabela inteira é exportação, não consulta.'
        referencia = 'ISO 27001 A.8.12 (vazamento)'
        como = 'Pedido de mais linhas que o teto quebra a regra.' )
      ( regra_id = 'P12' grupo = 'DADO' ordem = 12 efeito_padrao = 'M' efeitos = 'MA' ligada_fabrica = '' disponivel = 'X' vigia = 'P'
        titulo = 'E-mail e telefone saem escondidos'
        porque = 'Contato pessoal é dado pessoal e serve de base para golpe.'
        referencia = 'LGPD'
        como = 'Todo e-mail e telefone formatado na resposta sai como ***.' )
      ( regra_id = 'P13' grupo = 'ACAO' ordem = 13 efeito_padrao = 'B' efeitos = 'B' ligada_fabrica = '' disponivel = '' vigia = 'P'
        titulo = 'IA só lê; gravar e executar é com liberação'
        porque = 'Uma IA que grava erra em escala, e ninguém percebe até o fechamento.'
        referencia = 'SOX'
        como = 'Em breve: entra quando a porta tiver ferramenta de gravação. Hoje toda ferramenta só lê.' )
      ( regra_id = 'P14' grupo = 'ACAO' ordem = 14 efeito_padrao = 'A' efeitos = 'AB' ligada_fabrica = '' disponivel = '' vigia = 'P'
        titulo = 'Mudança só com ordem de transporte e chamado'
        porque = 'Mudança sem chamado não tem dono nem motivo. É a base para cruzar com o ITSM.'
        referencia = 'SOX, ITIL (gestão de mudança)'
        como = 'Em breve: entra com as ferramentas de mudança e a ligação com o ITSM.' )
      ( regra_id = 'P15' grupo = 'ACAO' ordem = 15 efeito_padrao = 'B' efeitos = 'B' ligada_fabrica = '' disponivel = '' vigia = 'P'
        titulo = 'Objeto standard da SAP não se modifica'
        porque = 'Modificação do standard quebra a atualização e o suporte da SAP.'
        referencia = 'Boa prática SAP'
        como = 'Em breve: entra com as ferramentas de mudança.' )
      ( regra_id = 'P16' grupo = 'VOLUME' ordem = 16 efeito_padrao = 'B' efeitos = 'BA' ligada_fabrica = 'X' disponivel = 'X' vigia = 'P'
        titulo = 'Teto de chamadas por dia e por hora'
        porque = 'Um pico é robô em laço ou raspagem. O teto segura o estrago enquanto alguém olha.'
        referencia = 'ISO 27001 A.8.16 (monitoramento)'
        como = 'Conta as chamadas que passaram, hoje e na última hora. O limite do acesso de cada IA vale por baixo.' )
      ( regra_id = 'P17' grupo = 'VOLUME' ordem = 17 efeito_padrao = 'A' efeitos = 'AB' ligada_fabrica = '' disponivel = 'X' vigia = 'P'
        titulo = 'Fora do expediente, só com liberação'
        porque = 'Uso de madrugada é robô esquecido ou alguém agindo sem ser visto.'
        referencia = 'ISO 27001 A.8.16'
        como = 'Chamada fora do horário quebra a regra; a liberação é a exceção por IA.' )
      ( regra_id = 'P18' grupo = 'VOLUME' ordem = 18 efeito_padrao = 'S' efeitos = 'SA' ligada_fabrica = 'X' disponivel = 'X' vigia = 'P'
        titulo = 'Quem insiste é suspenso'
        porque = 'Insistir depois de barrado é tentativa de dar a volta na regra.'
        referencia = 'ISO 27001 A.5.26 (resposta a incidente)'
        como = 'Conta as barradas na janela (desde a última reativação); no teto, a IA é suspensa e vira risco.' )
      ( regra_id = 'F01' grupo = 'FORA' ordem = 300 efeito_padrao = 'A' efeitos = 'A' ligada_fabrica = 'X' disponivel = 'X' vigia = 'F' gravidade = 'ALTA'
        titulo = 'IA cadastrada que entra por fora da porta MCP'
        porque = 'Fora da porta nenhuma regra vale. É exatamente o caminho de quem quer escapar.'
        referencia = 'ISO 27001 A.8.16'
        como = 'O Raio-X acha, no log, o usuário técnico de uma IA cadastrada usando RFC, OData, SQL do ADT, SE16 ou código (as regras L03, L04, L08 a L11, L13 a L16 e L18). Junta as duas de antes: a R19 da governança e o cruzamento do Raio-X.' ) ).

    " As regras do log (o Raio-X), no mesmo catalogo desde 25/11/2026: o efeito e sempre virar caso (A)
    DATA(lv_cl) = `Lida pelo Raio-X no Security Audit Log e na estatística do SAP, de hora em hora.`.
    lt_regra = VALUE #( BASE lt_regra
      ( regra_id = 'L00' grupo = 'L_SAUDE' ordem = 100 vigia = 'L' gravidade = 'CRITICA' efeito_padrao = 'A' efeitos = 'A' ligada_fabrica = 'X' disponivel = 'X'
        titulo = 'Fonte cega: o Raio-X não conseguiu ler o log'
        porque = 'Sem o log, nenhuma regra do log vale. A fonte cega é o primeiro sinal de quem apaga o rastro.'
        referencia = 'ISO 27001 A.8.15 (registro)' como = 'O Security Audit Log ou a estatística vieram vazios, ou faltou a autorização da SM20. Não desliga.' )
      ( regra_id = 'L01' grupo = 'L_LOGON' ordem = 101 vigia = 'L' gravidade = 'ALTA' efeito_padrao = 'A' efeitos = 'A' ligada_fabrica = 'X' disponivel = 'X'
        titulo = 'Senha errada ou logon falho repetido'
        porque = 'Erro de senha em série é tentativa de adivinhar a senha, de um usuário ou de vários a partir da mesma origem.'
        referencia = 'ISO 27001 A.8.5 (autenticação)' como = |{ lv_cl } Conta os logons falhos por usuário e por origem.| )
      ( regra_id = 'L02' grupo = 'L_LOGON' ordem = 102 vigia = 'L' gravidade = 'MEDIA' efeito_padrao = 'A' efeitos = 'A' ligada_fabrica = 'X' disponivel = 'X'
        titulo = 'Comunicação sem criptografia (senha em claro)'
        porque = 'Sem SNC ou TLS, a senha passa em claro na rede e pode ser copiada.'
        referencia = 'ISO 27001 A.8.24 (criptografia)' como = |{ lv_cl } O logon sem criptografia.| )
      ( regra_id = 'L03' grupo = 'L_DADO' ordem = 103 vigia = 'L' gravidade = 'ALTA' efeito_padrao = 'A' efeitos = 'A' ligada_fabrica = 'X' disponivel = 'X'
        titulo = 'Leitura genérica de tabela (porta para o dado)'
        porque = 'Ler a tabela crua passa por cima da tela e da regra de negócio. Com dado sensível, é o caminho do vazamento.'
        referencia = 'LGPD, ISO 27001 A.8.3' como = |{ lv_cl } A tabela de categoria sensível (RH, pagamento, credencial, dado pessoal) faz o achado forte.| )
      ( regra_id = 'L04' grupo = 'L_CODIGO' ordem = 104 vigia = 'L' gravidade = 'ALTA' efeito_padrao = 'A' efeitos = 'A' ligada_fabrica = 'X' disponivel = 'X'
        titulo = 'Ferramenta de desenvolvimento usada (debug, SQL, teste)'
        porque = 'O debug muda valor na memória e o SQL lê sem a tela: são as ferramentas de quem quer dar a volta no controle.'
        referencia = 'Boa prática SAP, SOX' como = |{ lv_cl } O debug com mudança de valor pega na hora; o resto, a partir do limiar.| )
      ( regra_id = 'L05' grupo = 'L_LOGON' ordem = 105 vigia = 'L' gravidade = 'CRITICA' efeito_padrao = 'A' efeitos = 'A' ligada_fabrica = 'X' disponivel = 'X'
        titulo = 'Usuário técnico usado em logon de diálogo'
        porque = 'O usuário técnico não tem dono de carne e osso. Entrar com ele pela tela é usar a senha de um robô.'
        referencia = 'SOX, ISO 27001 A.5.16' como = |{ lv_cl } Usuário de sistema ou de comunicação num logon de diálogo.| )
      ( regra_id = 'L06' grupo = 'L_CONTA' ordem = 106 vigia = 'L' gravidade = 'CRITICA' efeito_padrao = 'A' efeitos = 'A' ligada_fabrica = 'X' disponivel = 'X'
        titulo = 'Mexeu no registro de auditoria'
        porque = 'Quem desliga ou lê o registro de auditoria está apagando o rastro.'
        referencia = 'ISO 27001 A.8.15, SOX' como = |{ lv_cl } A mudança na configuração do log e a leitura das tabelas do próprio registro (RSAU*, SRAL*).| )
      ( regra_id = 'L07' grupo = 'L_CONTA' ordem = 107 vigia = 'L' gravidade = 'MEDIA' efeito_padrao = 'A' efeitos = 'A' ligada_fabrica = 'X' disponivel = 'X'
        titulo = 'Usuário criado, alterado, bloqueado ou com acesso mudado'
        porque = 'Mudar usuário e acesso fora do processo é o primeiro passo de quem quer mais poder do que tem.'
        referencia = 'SOX, ISO 27001 A.5.18' como = |{ lv_cl } A criação, a mudança, o bloqueio e a troca de perfil do usuário.| )
      ( regra_id = 'L08' grupo = 'L_DADO' ordem = 108 vigia = 'L' gravidade = 'MEDIA' efeito_padrao = 'A' efeitos = 'A' ligada_fabrica = 'X' disponivel = 'X'
        titulo = 'Download de dado para arquivo'
        porque = 'O arquivo sai do SAP e não volta: o controle acaba no download.'
        referencia = 'LGPD, ISO 27001 A.8.12' como = |{ lv_cl } O download pela tela para o computador.| )
      ( regra_id = 'L09' grupo = 'L_DADO' ordem = 109 vigia = 'L' gravidade = 'MEDIA' efeito_padrao = 'A' efeitos = 'A' ligada_fabrica = 'X' disponivel = 'X'
        titulo = 'Transação de leitura de tabela (SE16, SE16N, SE11...)'
        porque = 'As transações de ler tabela crua são poucas e da SAP; usadas fora do suporte, são a porta para o dado.'
        referencia = 'Boa prática SAP' como = |{ lv_cl } As transações SE16, SE16N, SE16H, SE17, SE11, SM30 e as vizinhas.| )
      ( regra_id = 'L10' grupo = 'L_DADO' ordem = 110 vigia = 'L' gravidade = 'ALTA' efeito_padrao = 'A' efeitos = 'A' ligada_fabrica = 'X' disponivel = 'X'
        titulo = 'SQL livre ou prévia de dados pelo ADT'
        porque = 'O console SQL e a prévia de dados do Eclipse leem qualquer tabela sem passar por tela nenhuma.'
        referencia = 'Boa prática SAP, LGPD' como = |{ lv_cl } O console SQL (freestyle) e a prévia de dados (ddic) do ADT.| )
      ( regra_id = 'L11' grupo = 'L_DADO' ordem = 111 vigia = 'L' gravidade = 'ALTA' efeito_padrao = 'A' efeitos = 'A' ligada_fabrica = 'X' disponivel = 'X'
        titulo = 'Leitor genérico de tabela por RFC'
        porque = 'RFC_READ_TABLE e as parecidas leem qualquer tabela de fora do SAP, uma a uma.'
        referencia = 'Boa prática SAP, LGPD' como = |{ lv_cl } As funções de leitura genérica chamadas por RFC ou por SOAP.| )
      ( regra_id = 'L12' grupo = 'L_LOGON' ordem = 112 vigia = 'L' gravidade = 'MEDIA' efeito_padrao = 'A' efeitos = 'A' ligada_fabrica = 'X' disponivel = 'X'
        titulo = 'Mesmo usuário vindo de vários IPs'
        porque = 'Um usuário em vários lugares ao mesmo tempo é senha compartilhada ou roubada.'
        referencia = 'ISO 27001 A.5.16' como = |{ lv_cl } Os IPs diferentes do mesmo usuário na janela (a rede local conta como um).| )
      ( regra_id = 'L13' grupo = 'L_CODIGO' ordem = 113 vigia = 'L' gravidade = 'MEDIA' efeito_padrao = 'A' efeitos = 'A' ligada_fabrica = 'X' disponivel = 'X'
        titulo = 'Código executado pelo ADT (ABAP Unit)'
        porque = 'Rodar classe ou teste pelo Eclipse executa código com o acesso de quem roda, sem tela e sem log de negócio.'
        referencia = 'Boa prática SAP' como = |{ lv_cl } O ABAP Unit e a classe de console rodados pelo ADT.| )
      ( regra_id = 'L14' grupo = 'L_CODIGO' ordem = 114 vigia = 'L' gravidade = 'MEDIA' efeito_padrao = 'A' efeitos = 'A' ligada_fabrica = 'X' disponivel = 'X'
        titulo = 'Código criado ou ativado pelo ADT'
        porque = 'Código novo fora da janela de mudança é mudança sem dono.'
        referencia = 'SOX, ITIL (gestão de mudança)' como = |{ lv_cl } A ativação de objeto pelo ADT.| )
      ( regra_id = 'L15' grupo = 'L_CODIGO' ordem = 115 vigia = 'L' gravidade = 'CRITICA' efeito_padrao = 'A' efeitos = 'A' ligada_fabrica = 'X' disponivel = 'X'
        titulo = 'Código ou comando do sistema executado por RFC'
        porque = 'Rodar programa ou comando do sistema operacional por RFC é controle remoto do servidor.'
        referencia = 'Boa prática SAP, ISO 27001 A.8.18' como = |{ lv_cl } As funções que executam programa, código gerado ou comando do sistema.| )
      ( regra_id = 'L16' grupo = 'L_DADO' ordem = 116 vigia = 'L' gravidade = 'ALTA' efeito_padrao = 'A' efeitos = 'A' ligada_fabrica = 'X' disponivel = 'X'
        titulo = 'Dado lido por OData (serviço sensível ou volume)'
        porque = 'A API OData entrega o dado de negócio em lote, por fora das telas.'
        referencia = 'LGPD, ISO 27001 A.8.12' como = |{ lv_cl } O serviço de parceiro, cliente, fornecedor, empregado ou banco pega na hora; o comum, a partir do limiar.| )
      ( regra_id = 'L17' grupo = 'L_PADRAO' ordem = 117 vigia = 'L' gravidade = 'MEDIA' efeito_padrao = 'A' efeitos = 'A' ligada_fabrica = 'X' disponivel = 'X'
        titulo = 'Fora do normal do usuário (novo ou volume)'
        porque = 'O que o usuário nunca fez, ou fez em volume muito acima do dele, é o sinal de conta tomada ou de robô.'
        referencia = 'ISO 27001 A.8.16 (monitoramento)' como = |{ lv_cl } Compara com a linha de base de 30 dias do próprio usuário.| )
      ( regra_id = 'L18' grupo = 'L_CODIGO' ordem = 118 vigia = 'L' gravidade = 'ALTA' efeito_padrao = 'A' efeitos = 'A' ligada_fabrica = 'X' disponivel = 'X'
        titulo = 'SAP GUI automatizado (scripting ou robô)'
        porque = 'O robô na tela usa o login de uma pessoa e faz em minutos o que ela faria em dias.'
        referencia = 'ISO 27001 A.8.16' como = |{ lv_cl } O scripting ligado no perfil e a cadência de passos de robô.| )
      " A L19 veio da EF dos oito objetos (A025, 25/11/2026): igual a linha que ela gravou na ZAIG_REGRA
      ( regra_id = 'L19' grupo = 'L_CONTA' ordem = 119 vigia = 'L' gravidade = 'CRITICA' efeito_padrao = 'A' efeitos = 'AO'
        ligada_fabrica = 'X' disponivel = 'X'
        titulo = 'Registro do produto mexido por fora'
        porque = 'Alguem alterou ou apagou o registro das chamadas ou as evidencias sem passar pelo produto: a prova pode ter sido adulterada.'
        referencia = 'Log de tabela do SAP (DBTABLOG)'
        como = 'Le o log de alteracao de tabela da ZAIG_EVID, ZAIG_CHAMADA, ZAIG_CH_FATO e ZAIG_CH_ACHADO' ) ).

    lt_par = VALUE #(
      ( regra_id = 'P02' param = 'TIPOS' ordem = 1 tipo = 'L' titulo = 'Tipos de usuário aceitos'
        recomendado = 'B,S' ajuda = 'B = sistema, S = serviço. A = diálogo (pessoa) quebra a regra.' )
      ( regra_id = 'P03' param = 'MESES' ordem = 1 tipo = 'N' titulo = 'Validade máxima (meses)' recomendado = '12' )
      ( regra_id = 'P04' param = 'SISTEMAS' ordem = 1 tipo = 'L' titulo = 'Sistemas fechados para IA' recomendado = 'PRD'
        ajuda = 'DEV, QAS ou PRD, separados por vírgula.' )
      ( regra_id = 'P05' param = 'SISTEMAS' ordem = 1 tipo = 'L' titulo = 'Sistemas de produção' recomendado = 'PRD' )
      ( regra_id = 'P05' param = 'DE' ordem = 2 tipo = 'H' titulo = 'Das' recomendado = '080000' )
      ( regra_id = 'P05' param = 'ATE' ordem = 3 tipo = 'H' titulo = 'Até' recomendado = '180000' )
      ( regra_id = 'P11' param = 'LINHAS' ordem = 1 tipo = 'N' titulo = 'Linhas por chamada' recomendado = '500' )
      ( regra_id = 'P16' param = 'DIA' ordem = 1 tipo = 'N' titulo = 'Chamadas por dia' recomendado = '500' )
      ( regra_id = 'P16' param = 'HORA' ordem = 2 tipo = 'N' titulo = 'Chamadas por hora' recomendado = '100' )
      ( regra_id = 'P17' param = 'DE' ordem = 1 tipo = 'H' titulo = 'O expediente começa' recomendado = '070000' )
      ( regra_id = 'P17' param = 'ATE' ordem = 2 tipo = 'H' titulo = 'O expediente acaba' recomendado = '200000' )
      ( regra_id = 'P18' param = 'BARRADAS' ordem = 1 tipo = 'N' titulo = 'Barradas até suspender' recomendado = '10' )
      ( regra_id = 'P18' param = 'MINUTOS' ordem = 2 tipo = 'N' titulo = 'Na janela de (minutos)' recomendado = '60' )
      " Os limiares do Raio-X, que eram constantes no codigo (ZCL_AIG_RX_REGRAS), com o mesmo valor
      ( regra_id = 'L01' param = 'LIMIAR' ordem = 1 tipo = 'N' titulo = 'Logons falhos até virar achado' recomendado = '5' )
      ( regra_id = 'L01' param = 'SPRAY_USUARIOS' ordem = 2 tipo = 'N' titulo = 'Usuários diferentes da mesma origem' recomendado = '5' )
      ( regra_id = 'L01' param = 'SPRAY_ORIGENS' ordem = 3 tipo = 'N' titulo = 'Origens diferentes do mesmo usuário' recomendado = '3' )
      ( regra_id = 'L03' param = 'LIMIAR' ordem = 1 tipo = 'N' titulo = 'Leituras até virar achado (tabela comum)' recomendado = '20' )
      ( regra_id = 'L04' param = 'LIMIAR' ordem = 1 tipo = 'N' titulo = 'Usos até virar achado' recomendado = '5' )
      ( regra_id = 'L16' param = 'LIMIAR' ordem = 1 tipo = 'N' titulo = 'Chamadas a serviço comum na hora' recomendado = '50' )
      ( regra_id = 'L17' param = 'BASE_HORAS' ordem = 1 tipo = 'N' titulo = 'Horas de histórico para ter linha de base' recomendado = '3' )
      ( regra_id = 'L17' param = 'FATOR' ordem = 2 tipo = 'N' titulo = 'Vezes acima da média do usuário' recomendado = '5' )
      ( regra_id = 'L17' param = 'MINIMO' ordem = 3 tipo = 'N' titulo = 'Passos mínimos na hora' recomendado = '200' )
      ( regra_id = 'L18' param = 'PASSOS' ordem = 1 tipo = 'N' titulo = 'Passos seguidos de diálogo' recomendado = '20' )
      ( regra_id = 'L18' param = 'PAUSA' ordem = 2 tipo = 'N' titulo = 'Pausa mediana de robô (segundos)' recomendado = '1' ) ).

    lt_mod = VALUE #(
      ( modelo_id = 'ESSENCIAL' ordem = 1 de_fabrica = 'X' icone = 'sap-icon://shield'
        titulo = 'Essencial' para_quem = 'Toda empresa que deixa IA entrar no SAP.' )
      ( modelo_id = 'LGPD' ordem = 2 icone = 'sap-icon://person-placeholder'
        titulo = 'LGPD' para_quem = 'Quem trata dado pessoal (todo mundo no Brasil): o Essencial, dado bancário e e-mail e telefone escondidos.' )
      ( modelo_id = 'SOX' ordem = 3 icone = 'sap-icon://lead'
        titulo = 'Financeiro (SOX)' para_quem = 'Empresa com auditoria de controles financeiros: o Essencial, produção só no horário e o controle de mudança.' )
      ( modelo_id = 'DEV_IA' ordem = 4 icone = 'sap-icon://source-code'
        titulo = 'Desenvolvimento com IA' para_quem = 'Quem usa IA para programar no DEV: o Essencial, o controle de mudança e o expediente.' ) ).

    " Os modelos cobrem os dois lados: a porta (P), o log (L) e a IA por fora (F)
    DATA(lt_ess) = VALUE string_table( ( `P01` ) ( `P02` ) ( `P04` ) ( `P06` ) ( `P07` ) ( `P08` ) ( `P10` ) ( `P16` ) ( `P18` )
                                       ( `F01` ) ( `L00` ) ( `L01` ) ( `L02` ) ( `L05` ) ( `L06` ) ( `L12` ) ( `L15` ) ( `L17` ) ).
    DATA(lt_mais) = VALUE string_table( ( `LGPD:P09` ) ( `LGPD:P12` ) ( `LGPD:L03` ) ( `LGPD:L08` ) ( `LGPD:L11` ) ( `LGPD:L16` )
                                        ( `SOX:P05` ) ( `SOX:P13` ) ( `SOX:P14` ) ( `SOX:P15` ) ( `SOX:L07` ) ( `SOX:L09` ) ( `SOX:L14` )
                                        ( `DEV_IA:P13` ) ( `DEV_IA:P14` ) ( `DEV_IA:P15` ) ( `DEV_IA:P17` )
                                        ( `DEV_IA:L04` ) ( `DEV_IA:L10` ) ( `DEV_IA:L13` ) ( `DEV_IA:L14` ) ( `DEV_IA:L18` ) ).
    LOOP AT lt_mod INTO DATA(ls_mod).
      LOOP AT lt_ess INTO DATA(lv_r).
        APPEND VALUE #( modelo_id = ls_mod-modelo_id regra_id = lv_r ) TO lt_mrg.
      ENDLOOP.
    ENDLOOP.
    LOOP AT lt_mais INTO DATA(lv_m).
      SPLIT lv_m AT `:` INTO DATA(lv_mod) DATA(lv_reg).
      APPEND VALUE #( modelo_id = lv_mod regra_id = lv_reg ) TO lt_mrg.
    ENDLOOP.

    " O de/para dos IDs antigos (25/11/2026): P = o da governanca, L = o do Raio-X
    DATA lt_dp TYPE STANDARD TABLE OF zaig_rg_depara WITH EMPTY KEY.
    DATA lv_nn TYPE n LENGTH 2.
    DO 18 TIMES.
      lv_nn = sy-index.
      APPEND VALUE #( origem = 'P' id_antigo = |R{ lv_nn }| regra_id = |P{ lv_nn }|
                      onde = 'ZAIG_CHAMADA-REGRA, ZAIG_RG_RISCO, ZAIG_RG_LOG, ZAIG_RG_EST, ZAIG_RG_EXC' ) TO lt_dp.
    ENDDO.
    APPEND VALUE #( origem = 'P' id_antigo = 'R19' regra_id = 'F01' onde = 'ZAIG_RG_EST, ZAIG_RG_LOG (a R19 virou a F01)' ) TO lt_dp.
    APPEND VALUE #( origem = 'P' id_antigo = 'R20' regra_id = 'P20'
                    onde = 'Regra retirada em 25/11/2026: o código do AI Governance não sai' ) TO lt_dp.
    DO 19 TIMES.
      lv_nn = sy-index - 1.
      APPEND VALUE #( origem = 'L' id_antigo = |R{ sy-index - 1 }| regra_id = |L{ lv_nn }|
                      onde = 'ZAIG_RX_ACHADO-REGRA, ZAIG_FORA-REGRA, ZAIG_RX_EXC-REGRA' ) TO lt_dp.
    ENDDO.
    MODIFY zaig_rg_depara FROM TABLE @lt_dp.
    APPEND |De/para: { lines( lt_dp ) } IDs antigos.| TO rt.

    " O catalogo e os modelos: do produto, regravados (o estado do modelo, ativo ou nao, fica).
    " As linhas do catalogo com o ID antigo saem: sao conteudo do produto, e o de/para guarda o que eram.
    DELETE FROM zaig_regra WHERE regra_id LIKE 'R%'.
    MODIFY zaig_regra FROM TABLE @lt_regra.
    APPEND |Catálogo: { lines( lt_regra ) } regras.| TO rt.
    DELETE FROM zaig_rg_par WHERE regra_id LIKE 'R%'.
    MODIFY zaig_rg_par FROM TABLE @lt_par.
    APPEND |Parâmetros: { lines( lt_par ) }.| TO rt.
    LOOP AT lt_mod ASSIGNING FIELD-SYMBOL(<m>).
      SELECT SINGLE ativo, ativado_por, ativado_em FROM zaig_rg_modelo WHERE modelo_id = @<m>-modelo_id
        INTO (@<m>-ativo, @<m>-ativado_por, @<m>-ativado_em).
      IF sy-subrc <> 0 AND <m>-de_fabrica = abap_true.
        <m>-ativo = abap_true.
        <m>-ativado_por = sy-uname.
        <m>-ativado_em = lv_agora.
      ENDIF.
    ENDLOOP.
    MODIFY zaig_rg_modelo FROM TABLE @lt_mod.
    DELETE FROM zaig_modelo_rg WHERE regra_id LIKE 'R%'.
    MODIFY zaig_modelo_rg FROM TABLE @lt_mrg.
    APPEND |Modelos: { lines( lt_mod ) }, com { lines( lt_mrg ) } ligações regra a modelo.| TO rt.

    " A escolha da empresa com o ID antigo vai para o ID novo (so se o novo ainda nao tem); a linha antiga fica
    DATA lv_migr TYPE i.
    DATA ls_lg   TYPE zaig_rg_log.
    LOOP AT lt_dp INTO DATA(ls_dp) WHERE origem = 'P'.
      SELECT SINGLE * FROM zaig_rg_est WHERE regra_id = @ls_dp-id_antigo INTO @DATA(ls_velho).
      CHECK sy-subrc = 0.
      SELECT SINGLE regra_id FROM zaig_rg_est WHERE regra_id = @ls_dp-regra_id INTO @DATA(lv_ja).
      CHECK sy-subrc <> 0.
      ls_velho-regra_id = ls_dp-regra_id.
      INSERT zaig_rg_est FROM @ls_velho.
      lv_migr = lv_migr + 1.
      TRY.
          ls_lg = VALUE #( id = cl_system_uuid=>create_uuid_x16_static( ) carimbo = lv_agora usuario = sy-uname
                           regra_id = ls_dp-regra_id acao = 'MIGROU'
                           texto = |O estado da { ls_dp-id_antigo } veio para a { ls_dp-regra_id } (catálogo único)| ).
          INSERT zaig_rg_log FROM @ls_lg.
        CATCH cx_uuid_error.
      ENDTRY.
    ENDLOOP.
    APPEND |Estado migrado para o ID novo: { lv_migr } regras.| TO rt.
    DATA lv_exc TYPE i.
    SELECT * FROM zaig_rg_exc WHERE regra_id LIKE 'R%' INTO TABLE @DATA(lt_exc_v).
    LOOP AT lt_exc_v INTO DATA(ls_exc).
      ls_exc-regra_id = VALUE #( lt_dp[ origem = 'P' id_antigo = ls_exc-regra_id ]-regra_id OPTIONAL ).
      CHECK ls_exc-regra_id IS NOT INITIAL.
      INSERT zaig_rg_exc FROM @ls_exc.
      IF sy-subrc = 0.
        lv_exc = lv_exc + 1.
      ENDIF.
    ENDLOOP.
    " As excecoes do Raio-X (ZAIG_RX_EXC) entram na mesma tabela; o sujeito e o usuario SAP, '*' vira L*
    SELECT regra, usuario, motivo, valido_ate, criado_por FROM zaig_rx_exc INTO TABLE @DATA(lt_rx).
    DATA ls_ne TYPE zaig_rg_exc.
    LOOP AT lt_rx INTO DATA(ls_rx).
      CHECK strlen( ls_rx-usuario ) <= 20.
      ls_ne = VALUE #( regra_id = COND #( WHEN ls_rx-regra = '*' THEN 'L*' ELSE zcl_aig_catalogo=>id( iv_origem = 'L' iv_id = ls_rx-regra ) )
                       agente_id = ls_rx-usuario motivo = ls_rx-motivo valido_ate = ls_rx-valido_ate
                       criado_por = ls_rx-criado_por criado_em = lv_agora ).
      INSERT zaig_rg_exc FROM @ls_ne.
      IF sy-subrc = 0.
        lv_exc = lv_exc + 1.
        TRY.
            ls_lg = VALUE #( id = cl_system_uuid=>create_uuid_x16_static( ) carimbo = lv_agora usuario = sy-uname
                             regra_id = ls_ne-regra_id acao = 'MIGROU'
                             texto = |Exceção do Raio-X ({ ls_rx-regra } { ls_rx-usuario }) entrou no catálogo único| ).
            INSERT zaig_rg_log FROM @ls_lg.
          CATCH cx_uuid_error.
        ENDTRY.
      ENDIF.
    ENDLOOP.
    APPEND |Exceções copiadas para o ID novo: { lv_exc }.| TO rt.
    zcl_aig_catalogo=>limpar( ).

    " O estado na empresa: so o que falta (a escolha da empresa nunca e sobrescrita)
    DATA lv_novas TYPE i.
    LOOP AT lt_regra INTO DATA(ls_r).
      SELECT SINGLE regra_id FROM zaig_rg_est WHERE regra_id = @ls_r-regra_id INTO @DATA(lv_tem).
      IF sy-subrc = 0.
        CONTINUE.
      ENDIF.
      DATA(ls_est) = VALUE zaig_rg_est( regra_id = ls_r-regra_id ligada = ls_r-ligada_fabrica efeito = ls_r-efeito_padrao
                                        alterado_por = sy-uname alterado_em = lv_agora ).
      INSERT zaig_rg_est FROM @ls_est.
      lv_novas = lv_novas + 1.
      DATA ls_log TYPE zaig_rg_log.
      TRY.
          ls_log = VALUE #( id = cl_system_uuid=>create_uuid_x16_static( ) carimbo = lv_agora usuario = sy-uname
                            regra_id = ls_r-regra_id acao = 'INSTALOU'
                            texto = COND #( WHEN ls_r-ligada_fabrica = abap_true THEN 'Ligada de fábrica' ELSE 'Desligada de fábrica' ) ).
          INSERT zaig_rg_log FROM @ls_log.
        CATCH cx_uuid_error.
      ENDTRY.
    ENDLOOP.
    APPEND |Estado na empresa: { lv_novas } regras novas; as outras ficaram como a empresa deixou.| TO rt.
    COMMIT WORK AND WAIT.
    SELECT COUNT(*) FROM zaig_rg_est WHERE ligada = 'X' INTO @DATA(lv_lig).
    APPEND |Ligadas agora: { lv_lig }.| TO rt.
  ENDMETHOD.
ENDCLASS.
