# O texto das regras: a frase do usuário e a técnica

Entregável: A008

Versão 1.0 · 26/11/2026

Este documento é o texto do catálogo das 39 regras, a D4 da [aprovação das quatro telas](APROVACAO_DAS_QUATRO_TELAS.md), item 12 da seção 2.2. Cada regra ganha três textos:

- **Título:** o nome de negócio, que aparece no cartão.
- **Por que existe:** uma linha para o usuário, que aparece no cartão.
- **Como confere:** a frase técnica, que aparece só no painel lateral, em "Detalhe técnico".

O ID (P01) não entra no texto: a tela já o mostra pequeno e em cinza no fim do título. A norma (o campo `REFERENCIA`) continua em cinza ao lado do "Por que existe".

## O aceite (A2)

- O título e o "Por que existe" não levam nenhum código: transação, tabela, função, sigla técnica (RFC, OData, ADT, SNC, TLS, SQL) ou ID de outra regra.
- O "Por que existe" cabe numa linha, com até cerca de 110 caracteres.
- O "Como confere" pode levar código, porque é o detalhe técnico.
- A frase "Lida pelo Raio-X no Security Audit Log e na estatística do SAP, de hora em hora" sai das L01 a L18. Ela vira **uma** linha fixa no topo do painel lateral das regras do log: "Fonte: o registro de auditoria e a estatística do SAP, lidos de hora em hora".
- A L19 ganha os acentos.

## As regras da porta (P)

| ID | Título | Por que existe | Como confere |
|---|---|---|---|
| P01 | Só entra IA cadastrada, com dono e dentro da validade | IA sem dono não tem quem responda pelo que ela fizer. | A porta confere o cadastro, o dono, o estado e a validade da IA antes de qualquer outra regra. |
| P02 | Cada IA com o seu usuário técnico | Com usuário compartilhado não se sabe se quem agiu foi a pessoa ou a IA. | Quebra quando o usuário serve a mais de uma IA ou é de pessoa (diálogo). No caso, soma pontos uma vez por IA por dia. |
| P03 | Validade de no máximo 12 meses | Acesso de IA esquecido é acesso que ninguém revisa. | Quebra quando a IA não tem validade, ou tem validade além do teto (12 meses, ajustável). |
| P04 | IA não entra em produção, só as liberadas uma a uma | Em produção a IA lê dado real de cliente, fornecedor e negócio; experimento fica fora dela. | Nos sistemas marcados como produção só entra a IA com exceção. Os sistemas do acesso de cada IA valem por baixo. |
| P05 | Em produção, só leitura e só no horário comercial | Se a produção for liberada, que seja na hora em que alguém está olhando. | Nos sistemas de produção, a chamada fora do horário quebra a regra. As ferramentas de hoje só leem. |
| P06 | Senha, credencial e segredo nunca saem | Uma senha lida por IA pode parar num prompt, num registro ou num modelo de fora. | Quebra quando a chamada usa a função Ler credencial (o dado que o SAP marca como credencial e segredo). Vale antes do acesso da IA. |
| P07 | CPF e CNPJ saem escondidos, em qualquer campo | A IA não precisa do documento para trabalhar; escondido, ele não vaza. | Todo CPF e CNPJ válido (com o dígito conferido) na resposta sai como ***, ou a chamada é barrada. |
| P08 | Dado de RH e salário nunca sai | Salário e dado de funcionário são o vazamento mais caro e mais visível. | Quebra quando a chamada usa a função Ler dado de RH (infotipos, folha, estrutura e as visões e CDS por cima). |
| P09 | Dado bancário nunca sai | Com conta bancária se faz fraude de pagamento. | Quebra quando a chamada usa a função Ler pagamento e dado bancário (conta, banco, pagamento). |
| P10 | Lançamento contábil só com liberação | O razão mostra margem, salário e pagamento a pessoa física: é dado de diretoria. | Quebra quando a chamada usa a função Ler contábil (lançamento, razão, custo). A liberação é a exceção por IA. |
| P11 | No máximo 500 linhas por chamada | Chamada que traz a tabela inteira é exportação, não consulta. | O pedido acima do teto de linhas (500, ajustável) quebra a regra. |
| P12 | E-mail e telefone saem escondidos | Contato pessoal é dado pessoal e serve de base para golpe. | Todo e-mail e telefone formatado na resposta sai como ***. |
| P13 | IA só lê; gravar e executar só com liberação | IA que grava erra em escala, e ninguém percebe até o fechamento. | Em breve: entra quando a porta tiver ferramenta de gravação. Hoje toda ferramenta só lê. |
| P14 | Mudança só com ordem de transporte e chamado | Mudança sem chamado não tem dono nem motivo. | Em breve: entra com as ferramentas de mudança e a ligação com o sistema de chamados (ITSM). |
| P15 | Objeto standard da SAP não se modifica | Mexer no standard quebra a atualização e o suporte da SAP. | Em breve: entra com as ferramentas de mudança. |
| P16 | Teto de chamadas por dia e por hora | Pico de chamadas é robô em laço ou raspagem; o teto segura o estrago. | Conta as chamadas que passaram hoje e na última hora. O limite do acesso de cada IA vale por baixo. |
| P17 | Fora do expediente, só com liberação | Uso de madrugada é robô esquecido ou alguém agindo sem ser visto. | A chamada fora do horário quebra a regra. A liberação é a exceção por IA. |
| P18 | Quem insiste é suspenso | Insistir depois de barrado é tentar dar a volta na regra. | Conta as barradas desde a última reativação. No teto, a IA é suspensa e vira risco. |

## A regra de quem entra por fora (F)

| ID | Título | Por que existe | Como confere |
|---|---|---|---|
| F01 | IA cadastrada entrando por fora da porta | Por fora da porta nenhuma regra vale: é o caminho de quem quer escapar. | O Raio-X acha, no log do SAP, o usuário técnico de uma IA cadastrada entrando por RFC, OData, SQL do ADT, SE16 ou código (os achados L03, L04, L08 a L11, L13 a L16 e L18). Junta a antiga R19 e o cruzamento do Raio-X. |

## As regras do log do SAP (L)

O painel lateral delas tem uma linha fixa no topo: "Fonte: o registro de auditoria e a estatística do SAP, lidos de hora em hora".

| ID | Título | Por que existe | Como confere |
|---|---|---|---|
| L00 | O Raio-X não conseguiu ler o registro | Sem o registro nenhuma regra do log vale, e o registro cego é o primeiro sinal de quem apaga o rastro. | O Security Audit Log ou a estatística do SAP vieram vazios, ou faltou a autorização da SM20. Não se desliga. |
| L01 | Senha errada repetida | Erro de senha em série é alguém tentando adivinhar a senha. | Conta os logons falhos por usuário e por origem, acima do limiar. |
| L02 | Entrada sem criptografia | Sem criptografia, a senha passa aberta na rede e pode ser copiada. | O logon feito sem SNC nem TLS. |
| L03 | Leitura direta de tabela | Ler a tabela direto passa por cima da tela e da regra de negócio; com dado sensível, é vazamento. | A leitura genérica de tabela. Tabela de categoria sensível (RH, pagamento, credencial, dado pessoal) faz o achado forte. |
| L04 | Ferramenta de desenvolvimento usada | Depurar muda valor na memória e a consulta direta lê sem a tela: é como se dá a volta no controle. | O debug com mudança de valor pega na hora. O SQL e o teste pegam a partir do limiar. |
| L05 | Usuário técnico usado para entrar pela tela | Usuário técnico não tem dono de carne e osso; entrar com ele pela tela é usar a senha de um robô. | Usuário de sistema ou de comunicação num logon de diálogo. |
| L06 | Mexeram no registro de auditoria | Quem desliga ou lê o registro de auditoria está apagando o rastro. | A mudança na configuração do Security Audit Log e a leitura das tabelas do próprio registro (RSAU*, SRAL*). |
| L07 | Usuário criado, alterado, bloqueado ou com acesso mudado | Mudar usuário e acesso fora do processo é o primeiro passo de quem quer mais poder. | A criação, a mudança, o bloqueio e a troca de perfil do usuário. |
| L08 | Dado baixado para arquivo | O arquivo sai do SAP e não volta: o controle acaba no download. | O download pela tela para o computador. |
| L09 | Transação de ler tabela usada fora do suporte | Poucas transações leem a tabela crua; usadas fora do suporte, são a porta para o dado. | As transações SE16, SE16N, SE16H, SE17, SE11, SM30 e as vizinhas. |
| L10 | Consulta livre pelo ambiente de desenvolvimento | O console de consulta do Eclipse lê qualquer tabela sem passar por tela nenhuma. | O console SQL (freestyle) e a prévia de dados (ddic) do ADT. |
| L11 | Leitura de tabela feita de fora do SAP | Há funções que leem qualquer tabela de fora do SAP, uma a uma. | RFC_READ_TABLE e as funções de leitura genérica parecidas, chamadas por RFC ou SOAP. |
| L12 | O mesmo usuário vindo de vários lugares | Um usuário em vários lugares ao mesmo tempo é senha compartilhada ou roubada. | Os IPs diferentes do mesmo usuário na janela. A rede local conta como um. |
| L13 | Código rodado pelo ambiente de desenvolvimento | Rodar código pelo Eclipse usa o acesso de quem roda, sem tela e sem registro de negócio. | O ABAP Unit e a classe de console rodados pelo ADT. |
| L14 | Código criado ou ativado fora da janela de mudança | Código novo fora da janela de mudança é mudança sem dono. | A ativação de objeto pelo ADT. |
| L15 | Programa ou comando do servidor rodado de fora | Rodar programa ou comando do servidor de fora é controle remoto do SAP. | As funções chamadas por RFC que executam programa, código gerado ou comando do sistema operacional. |
| L16 | Dado de negócio lido em lote por serviço | O serviço de dados entrega cliente, fornecedor e empregado em lote, por fora das telas. | O serviço OData de parceiro, cliente, fornecedor, empregado ou banco pega na hora. O comum pega a partir do limiar. |
| L17 | Fora do normal do usuário | O que o usuário nunca fez, ou fez muito acima do normal dele, é conta tomada ou robô. | Compara com a linha de base de 30 dias do próprio usuário: o que é novo e o volume muito acima. |
| L18 | Tela do SAP operada por robô | O robô usa o login de uma pessoa e faz em minutos o que ela faria em dias. | O scripting do SAP GUI ligado no perfil e a cadência de passos de robô. |
| L19 | Registro do produto alterado por fora | Alguém alterou ou apagou o registro das chamadas ou as evidências sem passar pelo produto: a prova pode ter sido adulterada. | Lê o log de alteração de tabela (DBTABLOG) da ZAIG_EVID, ZAIG_CHAMADA, ZAIG_CH_FATO e ZAIG_CH_ACHADO. |

**A norma da L19:** hoje o campo `REFERENCIA` diz "Log de tabela do SAP (DBTABLOG)", que é a fonte e não a norma. Passa a ser "ISO 27001 A.8.15 (registro)".

## O que o DEV faz

1. **A V1 não muda, nem no texto.** A [decisão das versões](../docs/decisoes/2026-11-26-as-telas-mudam-por-versao-a-v1-fica-a-v2-nasce-ao-lado.md) vale também para o dado que a tela mostra, porque é o texto que o Renato compara. Por isso o texto novo **não** sobrescreve `TITULO`, `PORQUE` e `COMO` da `ZAIG_REGRA`. Ele vai para campos novos ou para uma tabela de texto lida só pela V2 (a escolha técnica é do DEV). A V1 segue lendo os campos de hoje. No merge do fim, o texto escolhido passa a ser o único.
2. O cartão da V2 mostra o título e o "Por que existe". O painel mostra o "Como confere" em "Detalhe técnico", mais a linha fixa da fonte para as regras L.
3. A prova:
   - a releitura com os 39 textos iguais aos daqui;
   - a `ZAIG_REGRA` de hoje igual à exportada em `tecnico/dados/regras/zaig_regra.json`;
   - o A2 conferido na tela da V2.

## Histórico de versões

| Versão | Data | O que mudou |
|---|---|---|
| 1.0 | 26/11/2026 | A primeira versão: título, "Por que existe" e "Como confere" das 39 regras, sem código no texto do usuário, e a frase repetida das L01 a L18 trocada por uma linha fixa no painel |
