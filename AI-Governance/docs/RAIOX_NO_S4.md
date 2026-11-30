# O Raio-X dentro do S/4 da RIEVO

> Nota de 25/11/2026: este é o plano de 12/11, e os números R1 a R6 daqui são os do plano, não os das regras que o motor ganhou depois. As regras de hoje estão no catálogo único com o ID **L** (L00 a L18), em [REGRAS_DE_GOVERNANCA.md](REGRAS_DE_GOVERNANCA.md), "Um catálogo só".

Versão 0.2 · 12/11/2026

Entregável: A002

O plano para identificar o atacante **dentro do S/4 da RIEVO**: um programa ABAP lê os registros standard do próprio S/4, aplica regras fixas e grava o relatório lá dentro. O Speed Up faz o papel do atacante e tenta burlar o programa. A decisão é de 12/11/2026 ([o arquivo](decisoes/2026-11-12-tudo-dentro-do-s-4-da-rievo-os-programas-que-pegam-o-atacant.md)).

O sistema é o S4H "Rievo - Teinamento @Claudia10", ambiente DEV, mandante de trabalho 250. O acesso é a conexão do Speed Up, pelo ADT.

## 1. O que o S/4 já registra (lido em 12/11/2026, pelo Speed Up, só leitura)

| A fonte standard | O que tem | O que isso quer dizer |
|---|---|---|
| Security Audit Log (SAL), `RSAUPROF` | O perfil ativo é o `SAPSEC`, com 3 filtros ligados: os usuários `SAP*` em todas as classes, o mandante 066 e todos os usuários com uma seleção própria de eventos | O SAL está ligado |
| SAL em banco, `RSAU_BUF_DATA` | 0 linhas | O SAL não grava em banco |
| SAL em arquivo, `RSAUFILES` | 80 arquivos `.AUD` em `/usr/sap/S4H/D00/log`, de 06/12/2022 a **08/10/2026** | O SAL grava em arquivo. O último arquivo é de 08/10: [A ESCLARECER: o SAL parou de gravar depois de 08/10, ou não houve evento desde então?] |
| A API do SAL | `RSAU_API_GET_LOG_DATA`, `RSAU_READ_FILE` e `RSAU_API_GET_ALERTS` existem | O programa lê o SAL pela API standard, sem tabela nossa |
| Read Access Logging (RAL), `SRAL_CONFIG_RT` | 127 configurações no mandante 250, nos canais DYNP (telas) e GW (Gateway/OData) | O RAL está configurado |
| RAL, `SRAL_DATA` | 0 linhas | [A ESCLARECER: o RAL está configurado mas desligado, ou grava noutro lugar?] |
| Usuários, `USR02` | Cerca de 7.600 usuários de diálogo; **144 com tentativa de senha errada** em aberto | É um sistema compartilhado de treinamento |
| UCON, `UCON*` | As tabelas do UCON (RFC e HTTP) existem | Dá para ler quais RFC e quais serviços HTTP estão liberados |

## 2. O Raio-X: o programa ABAP

- **O que é:** um report ABAP, o único objeto Z, porque programa do cliente é sempre Z. **Nenhuma tabela Z**: ele só lê o standard (o SAL pela API, o RAL, a `USR02` e o UCON).
- **O relatório dentro do S/4:** uma lista ALV com uma linha por suspeita: quando, o usuário, o terminal ou o IP, o canal (tela, RFC, OData, ADT), o evento do SAL, a regra que pegou e a gravidade. O relatório fica guardado no S/4 pelo próprio standard: uma variante e um job que gravam o spool. O tile no FLP vem depois, sobre esse mesmo programa.
- **As regras, fixas e escritas no programa:**

| # | A regra | Os eventos standard que ela lê |
|---|---|---|
| R1 | Senha errada repetida, ou usuário bloqueado | SAL de logon falho, `USR02-LOCNT` |
| R2 | Logon fora do caminho previsto: RFC ou HTTP de um terminal ou IP que não é o do Portão | SAL de logon por tipo |
| R3 | Leitura em massa: muitas chamadas de leitura por RFC, OData ou ADT numa janela curta | SAL de chamada RFC e de função, RAL do canal GW |
| R4 | Ferramenta de desenvolvimento usada como porta de dado: SQL livre, data preview ou debug | SAL de transação e de relatório, eventos do ADT |
| R5 | Usuário técnico ou de comunicação usado em diálogo | SAL de logon e `USR02-USTYP` |
| R6 | O próprio registro mexido: perfil do SAL alterado, arquivo apagado, RAL desligado | SAL de configuração, `RSAUPROF`, `SRAL_CONFIG_RT` |

## 3. O ataque pelo Speed Up

O Speed Up faz o papel do atacante, só com o **usuário de teste** e só neste sistema DEV. Cada ataque precisa sair no relatório do S/4 com o usuário e a regra. O que não sair é furo, e o furo volta para o programa.

| Ataque | Como o Speed Up faz | A regra que deve pegar |
|---|---|---|
| Tentar senhas | Logons com senha errada no usuário de teste | R1 |
| Ler em massa | Muitas leituras de tabela (`sap.abap.data.table` e `sap.abap.data.query`) em sequência | R3, R4 |
| Ler por OData | Chamadas a um serviço OData de leitura | R2, R3 |
| Usar o ADT como porta | SQL livre pelo ADT | R4 |
| Esconder o rastro | Ler a configuração do SAL e do RAL para achar o que não é registrado | R6 |
| Ir aos poucos | Leituras espaçadas, abaixo de qualquer janela | R3 (o acumulado do dia) |

## 4. O que precisa do seu OK antes de criar qualquer coisa no S/4

- [A ESCLARECER: o pacote e a ordem de transporte do programa. O `$TMP`, como no `Z_SPEEDUP_PROVA` de 10/09, serve para o protótipo; um pacote `ZRIEVO` precisa de ordem de transporte.]
- [A ESCLARECER: o usuário de teste dos ataques. Não posso tentar senha errada num usuário real de um sistema de treinamento com 7.600 usuários.]
- [A ESCLARECER: se o SAL e o RAL não estiverem gravando o que as regras precisam, mudar o perfil do SAL ou ligar o RAL é configuração do sistema (Basis). Só com o OK de quem responde pelo sistema.]

## 5. O que os primeiros ataques mostraram (12/11/2026, no S/4)

- **O SAL grava ao vivo:** 1.938 eventos numa hora. Já aparecem achados reais: o `SAP_WFRT` com centenas de logons RFC falhos vindos de `10.127.72.30`, e dois usuários com `SAP_ALL` (`MOOVIBOT`, `MVACAMARGO`).
- **Furo 1, o ADT:** a leitura de tabela pelo ADT grava no SAL só os metadados (`DD27S`, `DD03L`, `TVDIR`, `DD25L`) e o logon HTTP, nunca a tabela lida (`USR02`, `KNA1`, `RSAUPROF`, `UST04`).
- **Furo 2, o RFC:** o `RFC_READ_TABLE` não deixou nenhum evento. Com esta configuração do SAL, o logon RFC e a chamada de função RFC não são gravados.
- **A segunda fonte, o log HTTP do ICM:** ele está ligado (`/usr/sap/S4H/D00/log/http-AAAA-MM-DD.log`) e registra cada requisição do ADT com `250/RXTIEZZI`, o IP e o caminho. O Raio-X já o lê de dentro do S/4. [A ESCLARECER: incluir essa fonte no motor e cobrir o RFC: pela estatística (`SWNC_STATREC_READ` voltou vazia) ou ligando no SAL o evento de chamada RFC, que é mudança de configuração]

## Histórico de versões

| Versão | Data | O que mudou |
|---|---|---|
| 0.1 | 12/11/2026 | A leitura do S/4 da RIEVO e o plano: o programa, as regras, os ataques pelo Speed Up e o que precisa de OK |
| 0.2 | 12/11/2026 | Os primeiros ataques no S/4: o SAL grava, os furos do ADT e do RFC, o log HTTP como segunda fonte |
