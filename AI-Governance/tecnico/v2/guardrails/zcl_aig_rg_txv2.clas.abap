CLASS zcl_aig_rg_txv2 DEFINITION PUBLIC FINAL CREATE PUBLIC.
* AI Governance, 26/11/2026: grava o texto das 39 regras para o Guardrails V2 (a D4), tirado de
* funcional/TEXTO_DAS_REGRAS.md versao 1.0. Grava so na ZAIG_RG_TXV2, que so a V2 le: a ZAIG_REGRA (o texto da V1) nao muda.
* Gerada do .md; rodar de novo regrava os mesmos textos.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.

CLASS zcl_aig_rg_txv2 IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    DATA lt TYPE STANDARD TABLE OF zaig_rg_txv2 WITH EMPTY KEY.
    lt = VALUE #(
      ( regra_id = 'P01' versao = '1.0'
        titulo = `Só entra IA cadastrada, com dono e dentro da validade`
        porque = `IA sem dono não tem quem responda pelo que ela fizer.`
        como   = `A porta confere o cadastro, o dono, o estado e a validade da IA antes de qualquer outra regra.` )
      ( regra_id = 'P02' versao = '1.0'
        titulo = `Cada IA com o seu usuário técnico`
        porque = `Com usuário compartilhado não se sabe se quem agiu foi a pessoa ou a IA.`
        como   = `Quebra quando o usuário serve a mais de uma IA ou é de pessoa (diálogo). No caso, soma pontos uma vez por IA por dia.` )
      ( regra_id = 'P03' versao = '1.0'
        titulo = `Validade de no máximo 12 meses`
        porque = `Acesso de IA esquecido é acesso que ninguém revisa.`
        como   = `Quebra quando a IA não tem validade, ou tem validade além do teto (12 meses, ajustável).` )
      ( regra_id = 'P04' versao = '1.0'
        titulo = `IA não entra em produção, só as liberadas uma a uma`
        porque = `Em produção a IA lê dado real de cliente, fornecedor e negócio; experimento fica fora dela.`
        como   = `Nos sistemas marcados como produção só entra a IA com exceção. Os sistemas do acesso de cada IA valem por baixo.` )
      ( regra_id = 'P05' versao = '1.0'
        titulo = `Em produção, só leitura e só no horário comercial`
        porque = `Se a produção for liberada, que seja na hora em que alguém está olhando.`
        como   = `Nos sistemas de produção, a chamada fora do horário quebra a regra. As ferramentas de hoje só leem.` )
      ( regra_id = 'P06' versao = '1.0'
        titulo = `Senha, credencial e segredo nunca saem`
        porque = `Uma senha lida por IA pode parar num prompt, num registro ou num modelo de fora.`
        como   = `Quebra quando a chamada usa a função Ler credencial (o dado que o SAP marca como credencial e segredo). Vale antes do acesso da IA.` )
      ( regra_id = 'P07' versao = '1.0'
        titulo = `CPF e CNPJ saem escondidos, em qualquer campo`
        porque = `A IA não precisa do documento para trabalhar; escondido, ele não vaza.`
        como   = `Todo CPF e CNPJ válido (com o dígito conferido) na resposta sai como ***, ou a chamada é barrada.` )
      ( regra_id = 'P08' versao = '1.0'
        titulo = `Dado de RH e salário nunca sai`
        porque = `Salário e dado de funcionário são o vazamento mais caro e mais visível.`
        como   = `Quebra quando a chamada usa a função Ler dado de RH (infotipos, folha, estrutura e as visões e CDS por cima).` )
      ( regra_id = 'P09' versao = '1.0'
        titulo = `Dado bancário nunca sai`
        porque = `Com conta bancária se faz fraude de pagamento.`
        como   = `Quebra quando a chamada usa a função Ler pagamento e dado bancário (conta, banco, pagamento).` )
      ( regra_id = 'P10' versao = '1.0'
        titulo = `Lançamento contábil só com liberação`
        porque = `O razão mostra margem, salário e pagamento a pessoa física: é dado de diretoria.`
        como   = `Quebra quando a chamada usa a função Ler contábil (lançamento, razão, custo). A liberação é a exceção por IA.` )
      ( regra_id = 'P11' versao = '1.0'
        titulo = `No máximo 500 linhas por chamada`
        porque = `Chamada que traz a tabela inteira é exportação, não consulta.`
        como   = `O pedido acima do teto de linhas (500, ajustável) quebra a regra.` )
      ( regra_id = 'P12' versao = '1.0'
        titulo = `E-mail e telefone saem escondidos`
        porque = `Contato pessoal é dado pessoal e serve de base para golpe.`
        como   = `Todo e-mail e telefone formatado na resposta sai como ***.` )
      ( regra_id = 'P13' versao = '1.0'
        titulo = `IA só lê; gravar e executar só com liberação`
        porque = `IA que grava erra em escala, e ninguém percebe até o fechamento.`
        como   = `Em breve: entra quando a porta tiver ferramenta de gravação. Hoje toda ferramenta só lê.` )
      ( regra_id = 'P14' versao = '1.0'
        titulo = `Mudança só com ordem de transporte e chamado`
        porque = `Mudança sem chamado não tem dono nem motivo.`
        como   = `Em breve: entra com as ferramentas de mudança e a ligação com o sistema de chamados (ITSM).` )
      ( regra_id = 'P15' versao = '1.0'
        titulo = `Objeto standard da SAP não se modifica`
        porque = `Mexer no standard quebra a atualização e o suporte da SAP.`
        como   = `Em breve: entra com as ferramentas de mudança.` )
      ( regra_id = 'P16' versao = '1.0'
        titulo = `Teto de chamadas por dia e por hora`
        porque = `Pico de chamadas é robô em laço ou raspagem; o teto segura o estrago.`
        como   = `Conta as chamadas que passaram hoje e na última hora. O limite do acesso de cada IA vale por baixo.` )
      ( regra_id = 'P17' versao = '1.0'
        titulo = `Fora do expediente, só com liberação`
        porque = `Uso de madrugada é robô esquecido ou alguém agindo sem ser visto.`
        como   = `A chamada fora do horário quebra a regra. A liberação é a exceção por IA.` )
      ( regra_id = 'P18' versao = '1.0'
        titulo = `Quem insiste é suspenso`
        porque = `Insistir depois de barrado é tentar dar a volta na regra.`
        como   = `Conta as barradas desde a última reativação. No teto, a IA é suspensa e vira risco.` )
      ( regra_id = 'F01' versao = '1.0'
        titulo = `IA cadastrada entrando por fora da porta`
        porque = `Por fora da porta nenhuma regra vale: é o caminho de quem quer escapar.`
        como   = `O Raio-X acha, no log do SAP, o usuário técnico de uma IA cadastrada entrando por RFC, OData, SQL do ADT, SE16 ou código (os achados L03, L04, L08 a L11, L13 a L16 e L18). Junta a antiga R19 e o cruzamento do Raio-X.` )
      ( regra_id = 'L00' versao = '1.0'
        titulo = `O Raio-X não conseguiu ler o registro`
        porque = `Sem o registro nenhuma regra do log vale, e o registro cego é o primeiro sinal de quem apaga o rastro.`
        como   = `O Security Audit Log ou a estatística do SAP vieram vazios, ou faltou a autorização da SM20. Não se desliga.` )
      ( regra_id = 'L01' versao = '1.0'
        titulo = `Senha errada repetida`
        porque = `Erro de senha em série é alguém tentando adivinhar a senha.`
        como   = `Conta os logons falhos por usuário e por origem, acima do limiar.` )
      ( regra_id = 'L02' versao = '1.0'
        titulo = `Entrada sem criptografia`
        porque = `Sem criptografia, a senha passa aberta na rede e pode ser copiada.`
        como   = `O logon feito sem SNC nem TLS.` )
      ( regra_id = 'L03' versao = '1.0'
        titulo = `Leitura direta de tabela`
        porque = `Ler a tabela direto passa por cima da tela e da regra de negócio; com dado sensível, é vazamento.`
        como   = `A leitura genérica de tabela. Tabela de categoria sensível (RH, pagamento, credencial, dado pessoal) faz o achado forte.` )
      ( regra_id = 'L04' versao = '1.0'
        titulo = `Ferramenta de desenvolvimento usada`
        porque = `Depurar muda valor na memória e a consulta direta lê sem a tela: é como se dá a volta no controle.`
        como   = `O debug com mudança de valor pega na hora. O SQL e o teste pegam a partir do limiar.` )
      ( regra_id = 'L05' versao = '1.0'
        titulo = `Usuário técnico usado para entrar pela tela`
        porque = `Usuário técnico não tem dono de carne e osso; entrar com ele pela tela é usar a senha de um robô.`
        como   = `Usuário de sistema ou de comunicação num logon de diálogo.` )
      ( regra_id = 'L06' versao = '1.0'
        titulo = `Mexeram no registro de auditoria`
        porque = `Quem desliga ou lê o registro de auditoria está apagando o rastro.`
        como   = `A mudança na configuração do Security Audit Log e a leitura das tabelas do próprio registro (RSAU*, SRAL*).` )
      ( regra_id = 'L07' versao = '1.0'
        titulo = `Usuário criado, alterado, bloqueado ou com acesso mudado`
        porque = `Mudar usuário e acesso fora do processo é o primeiro passo de quem quer mais poder.`
        como   = `A criação, a mudança, o bloqueio e a troca de perfil do usuário.` )
      ( regra_id = 'L08' versao = '1.0'
        titulo = `Dado baixado para arquivo`
        porque = `O arquivo sai do SAP e não volta: o controle acaba no download.`
        como   = `O download pela tela para o computador.` )
      ( regra_id = 'L09' versao = '1.0'
        titulo = `Transação de ler tabela usada fora do suporte`
        porque = `Poucas transações leem a tabela crua; usadas fora do suporte, são a porta para o dado.`
        como   = `As transações SE16, SE16N, SE16H, SE17, SE11, SM30 e as vizinhas.` )
      ( regra_id = 'L10' versao = '1.0'
        titulo = `Consulta livre pelo ambiente de desenvolvimento`
        porque = `O console de consulta do Eclipse lê qualquer tabela sem passar por tela nenhuma.`
        como   = `O console SQL (freestyle) e a prévia de dados (ddic) do ADT.` )
      ( regra_id = 'L11' versao = '1.0'
        titulo = `Leitura de tabela feita de fora do SAP`
        porque = `Há funções que leem qualquer tabela de fora do SAP, uma a uma.`
        como   = `RFC_READ_TABLE e as funções de leitura genérica parecidas, chamadas por RFC ou SOAP.` )
      ( regra_id = 'L12' versao = '1.0'
        titulo = `O mesmo usuário vindo de vários lugares`
        porque = `Um usuário em vários lugares ao mesmo tempo é senha compartilhada ou roubada.`
        como   = `Os IPs diferentes do mesmo usuário na janela. A rede local conta como um.` )
      ( regra_id = 'L13' versao = '1.0'
        titulo = `Código rodado pelo ambiente de desenvolvimento`
        porque = `Rodar código pelo Eclipse usa o acesso de quem roda, sem tela e sem registro de negócio.`
        como   = `O ABAP Unit e a classe de console rodados pelo ADT.` )
      ( regra_id = 'L14' versao = '1.0'
        titulo = `Código criado ou ativado fora da janela de mudança`
        porque = `Código novo fora da janela de mudança é mudança sem dono.`
        como   = `A ativação de objeto pelo ADT.` )
      ( regra_id = 'L15' versao = '1.0'
        titulo = `Programa ou comando do servidor rodado de fora`
        porque = `Rodar programa ou comando do servidor de fora é controle remoto do SAP.`
        como   = `As funções chamadas por RFC que executam programa, código gerado ou comando do sistema operacional.` )
      ( regra_id = 'L16' versao = '1.0'
        titulo = `Dado de negócio lido em lote por serviço`
        porque = `O serviço de dados entrega cliente, fornecedor e empregado em lote, por fora das telas.`
        como   = `O serviço OData de parceiro, cliente, fornecedor, empregado ou banco pega na hora. O comum pega a partir do limiar.` )
      ( regra_id = 'L17' versao = '1.0'
        titulo = `Fora do normal do usuário`
        porque = `O que o usuário nunca fez, ou fez muito acima do normal dele, é conta tomada ou robô.`
        como   = `Compara com a linha de base de 30 dias do próprio usuário: o que é novo e o volume muito acima.` )
      ( regra_id = 'L18' versao = '1.0'
        titulo = `Tela do SAP operada por robô`
        porque = `O robô usa o login de uma pessoa e faz em minutos o que ela faria em dias.`
        como   = `O scripting do SAP GUI ligado no perfil e a cadência de passos de robô.` )
      ( regra_id = 'L19' versao = '1.0'
        titulo = `Registro do produto alterado por fora`
        porque = `Alguém alterou ou apagou o registro das chamadas ou as evidências sem passar pelo produto: a prova pode ter sido adulterada.`
        como   = `Lê o log de alteração de tabela (DBTABLOG) da ZAIG_EVID, ZAIG_CHAMADA, ZAIG_CH_FATO e ZAIG_CH_ACHADO.` ) ).
    MODIFY zaig_rg_txv2 FROM TABLE @lt.
    COMMIT WORK.
    SELECT COUNT(*) FROM zaig_rg_txv2 INTO @DATA(lv_n).
    out->write( |Gravadas { lines( lt ) } regras; a ZAIG_RG_TXV2 tem { lv_n }.| ).
  ENDMETHOD.
ENDCLASS.
