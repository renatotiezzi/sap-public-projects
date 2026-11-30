# Os objetos do Raio-X no S/4 da RIEVO

> Desde 25/11/2026 as regras do Raio-X estão no catálogo único com o ID **L** (L00 a L18; eram R0 a R18, o mesmo número): o de/para está em [REGRAS_DE_GOVERNANCA.md](REGRAS_DE_GOVERNANCA.md), "Um catálogo só". Este documento já usa o ID novo; os arquivos de rodada guardados em `tecnico/raiox-s4/rodadas/` ficam com o ID do dia.

Versão 1.1 · 23/11/2026

Entregável: A002

Tudo o que foi criado ou mudado no S/4 da RIEVO (S4H "Rievo - Teinamento @Claudia10", DEV), com o porquê. Serve para, no fim, apagar o que for lixo e não deixar o sistema poluído. O plano é o [Raio-X dentro do S/4](RAIOX_NO_S4.md).

Os objetos nasceram locais (pacote `$TMP`). Desde 18/11/2026 os que ficam estão no pacote `ZRIEVO_RAIOX`, e os de 23/11 no pacote `ZAIG`; todos na ordem de transporte `S4HK914263`.

| Objeto | Tipo | Criado em | Por quê | Fica ou é lixo |
|---|---|---|---|---|
| `Z_SPEEDUP_PROVA` | Programa | 10/09/2026 (antes desta frente) | A prova de escrita do Speed Up | Lixo: apagar no fim |
| `ZCL_RIEVO_RAIOX` | Classe | 12/11/2026 | O motor do Raio-X: lê o SAL pela API standard e aplica as regras L01 a L09 | Fica |
| `ZRIEVO_RAIOX` | Programa | 12/11/2026 | O relatório dentro do S/4: ALV online, lista no spool quando roda em job | Fica |
| `ZRIEVO_RAIOX_SONDA` | Programa | 12/11/2026 | Diagnóstico: devolve, pelo ABAP Unit, o que as fontes standard mostram | Lixo quando o Raio-X estiver pronto |
| `ZRIEVO_RAIOX_TESTE` | Programa | 12/11/2026 | Os testes do Raio-X: o canário dos ataques, a lupa e o app (`APP_MOSTRA_OS_ACHADOS` chama o OData do app) | Fica |
| `ZI_RIEVO_RAIOX_ACHADO` | CDS custom entity | 13/11/2026 | O app: os achados, sem tabela; a leitura roda o motor na janela pedida | Fica |
| `ZI_RIEVO_RAIOX_DOSSIE` | CDS custom entity | 13/11/2026 | O app: o dossiê do suspeito (a lupa), ligado ao achado | Fica |
| `ZCL_RIEVO_RAIOX_QUERY` | Classe | 13/11/2026 | A consulta das duas CDS (RAP query provider) | Fica |
| `ZUI_RIEVO_RAIOX` | Service definition | 13/11/2026 | Expõe `Achado` e `Dossie` | Fica |
| `ZUI_RIEVO_RAIOX_O2` | Service binding OData V2 UI, publicado | 13/11/2026 | O serviço do app: `/sap/opu/odata/sap/ZUI_RIEVO_RAIOX_O2/` | Fica |
| `ZUI_RIEVO_RAIOX_O4` | Service binding OData V4 UI, não publicado | 13/11/2026 | Tentativa: o S/4 não anuncia a rota de publicação do V4 | Lixo: apagar no fim |
| `ZRIEVO_RAIOX` | App SAPUI5 (BSP), Fiori elements V2 | 13/11/2026 | O app do FLP: lista dos achados e página do achado com a lupa e o dossiê, em `/sap/bc/ui5_ui5/sap/zrievo_raiox/` | Fica |
| `ZCL_RIEVO_RAIOX_GERAR_CDS` | Classe | 13/11/2026 | Ferramenta: criou as duas CDS em português (o ADT do Speed Up as cria em inglês e o sistema é PT) | Lixo: apagar no fim |
| `ZCL_RIEVO_RAIOX_ATAQUE` | Classe | 13/11/2026 | Ataque de teste (cenário C8): uma classe que conta linhas de `KNA1` e `USR02`, rodada pelo ADT | Fica enquanto houver rodadas; lixo no fim |
| `ZI_RIEVO_RAIOX_ACHADOS` | CDS view entity + DCL | 15/11/2026 | O app analítico: os achados gravados, sem a marca `OK`; o DCL pede `S_ADMI_FCD` = `AUDD` | Fica |
| `ZC_RIEVO_RAIOX_ACHADOS` | CDS projeção + DCL + metadata extension | 15/11/2026 | A projeção do app com as medidas (`Quantidade`, `Achados`) e a tela por anotação (gráfico, tabela, Object Page, lupa) | Fica |
| `ZUI_RIEVO_RAIOX_ANALISE` / `ZUI_RIEVO_RAIOX_ANALISE_O4` | Service definition / binding OData V4 UI, publicado | 15/11/2026 | O serviço do app novo; publicado em 16/11 pela `/IWFND/V4_ADMIN` (grupo, alias `LOCAL`) e pela `/IWBEP/V4_ADMIN` (serviço no grupo) | Fica |
| `ZRIEVO_RAIOXA` | App SAPUI5 (BSP), Fiori elements V4 | 16/11/2026 | O app novo do Raio-X: List Report e Object Page sobre os achados gravados, em `/sap/bc/ui5_ui5/sap/zrievo_raioxa/` | Fica |
| `ZRIEVO_PERFIL` | Tabela | 15/11/2026 | O perfil de uso por usuário e por hora (funções, caminhos, IPs, passos): a linha de base da L17, 30 dias | Fica |
| `ZCL_RIEVO_RAIOX_HANA` | Classe | 15/11/2026 | Confere, só lendo, se a auditoria do HANA está ligada e quais políticas existem | Fica |
| `ZCL_RIEVO_RAIOX_ATQ_SPRAY` | Classe | 15/11/2026 | Ataque de teste C12 (spray em usuários que não existem) | Lixo: apagar no fim |
| `ZRIEVO_ACHADO` | Tabela (a única Z de dado) | 13/11/2026 | Os achados gravados pela coleta, uma linha por regra, usuário e IP em cada hora, mais a marca `OK` da hora coletada. A estatística some em cerca de 48 h; aqui fica a memória, para a auditoria | Fica |
| `ZCL_RIEVO_RAIOX_COLETA` | Classe | 13/11/2026 | A coleta: roda o motor hora a hora e grava em `ZRIEVO_ACHADO`; pelo ADT (classrun), agenda os jobs | Fica |
| `ZRIEVO_RAIOX_COLETA` | Programa | 13/11/2026 | O passo do job: coleta as últimas `P_HORAS` horas fechadas | Fica |

### Os objetos de 23/11/2026 (pacote `ZAIG`): o Raio-X utilizável

| Objeto | Tipo | Por quê | Fica ou é lixo |
|---|---|---|---|
| `ZAIG_RX_EXC`, `ZAIG_RX_EXC_D` | Tabela e tabela de rascunho | As exceções: o risco aceito, com motivo e validade | Fica |
| `ZAIG_RX_I_EXCV` | CDS view entity | As exceções que valem hoje, para marcar o achado como aceito | Fica |
| `ZR_AIG_RX_EXC`, `ZC_AIG_RX_EXC`, `ZBP_AIG_RX_EXC` | CDS base e projeção, comportamento (RAP com rascunho) e classe | A aba Exceções: criar, alterar e apagar, com as validações | Fica |
| `ZAIG_RX_I_CASO`, `ZAIG_RX_C_CASO` | CDS view entities | Os casos: um usuário num dia, com a pior gravidade e o número de regras; a página do caso com os achados e o dossiê | Fica |
| `ZAIG_RX_CFG`, `ZAIG_RX_CFG_D` | Tabela e tabela de rascunho | A configuração do aviso e da vigia (uma linha por mandante) | Fica |
| `ZR_AIG_RX_CFG`, `ZC_AIG_RX_CFG`, `ZBP_AIG_RX_CFG` | CDS base e projeção, comportamento e classe | A aba Configuração: só alterar, com as validações | Fica |
| `ZAIG_RX_I_MODO_VH`, `ZAIG_RX_I_GRAV_VH` | CDS de ajuda de valores | As listas de escolha do modo do aviso e da gravidade | Fica |
| `ZAIG_RX_AVISO` | Tabela | Cada aviso enviado ou simulado (365 dias) | Fica |
| `ZAIG_RX_ACESSO` | Tabela | Quem abriu o dossiê de quem, e quando (365 dias) | Fica |
| `ZAIG_RX_C_REGISTRO` | CDS view entity | A aba Registro: a união dos avisos e das aberturas de dossiê | Fica |
| `ZAIG_RX_C_SAUDE` | CDS custom entity | A aba Saúde, lida na hora | Fica |
| `ZCL_AIG_RX_VIGIA` | Classe, com testes | A vigia da coleta, o aviso por e-mail, o registro do dossiê e a saúde; pelo console, grava a configuração padrão | Fica |
| `ZAIG_RX` | DCL | Casos, exceções, configuração e registro só para quem lê o SAL (`S_ADMI_FCD` = `AUDD`) | Fica |
| `ZCL_AIG_RX_PROVA`, `ZCL_AIG_RX_PROVA_APP`, `ZCL_AIG_RX_PROVA_VIGIA` | Classes de console | As provas dos casos e exceções, do serviço do app, e da vigia, aviso e dossiê | Ficam: são a prova que roda de novo |
| `ZCL_AIG_FLP_INSTALAR` | Classe de console | Monta o catálogo do launchpad com os dois apps (conserta o atalho do Raio-X e inclui a Central) | Fica: é a instalação do launchpad |
| `ZCL_AIG_FLP_PROVA` | Classe de console | Pergunta ao launchpad se ele resolve o atalho de cada app | Fica: é a prova que roda de novo |

Mudados em 23/11: `ZI_RIEVO_RAIOX_ACHADOS` e `ZC_RIEVO_RAIOX_ACHADOS` (os campos `Situacao` e `GravidadeNum`), a metadata extension (a aba Aceitos), `ZUI_RIEVO_RAIOX_ANALISE` (as entidades novas), `ZCL_RIEVO_RAIOX_QUERY` (o registro do dossiê e o dia inteiro na página do caso), `ZRIEVO_RAIOX_COLETA` (chama o aviso no fim) e o app `ZRIEVO_RAIOXA` (versão 1.2.0).

O que as provas de 23/11 deixaram gravado: 4 exceções do laboratório (até 22/01/2027), a linha da configuração (tudo desligado), 2 avisos simulados e 3 aberturas de dossiê no registro.

O fonte de cada objeto está em [tecnico/raiox-s4](../tecnico/raiox-s4/).

## O que foi gerado no S/4 (não é objeto de desenvolvimento)

| O quê | Quando | Por quê | Fica ou é lixo |
|---|---|---|---|
| Job `ZRIEVO_RAIOX` 09005400 e spool 27315 | 13/11/2026, 09:00 | Primeira execução do relatório em job | Lixo depois de conferido |
| Job `ZRIEVO_RAIOX` 09033900 e spool 27322 | 13/11/2026, 09:03 | Relatório com as 14 regras | Lixo depois de conferido |

| Job `ZRIEVO_RAIOX_COLETA` 13123900, periódico | 13/11/2026, 13:12 | A coleta de hora em hora, aos 5 minutos, a partir das 14:05, com `P_HORAS = 1` | Fica; é o monitoramento |
| Job `ZRIEVO_RAIOX_COLETA_INI` 13123900 | 13/11/2026, 13:12 | A coleta inicial das últimas 12 horas, uma vez | Lixo depois de conferido |

## Mudanças de configuração

- **16/11/2026, o catálogo do FLP:** `ZRIEVO_RAIOX` (customizing, mandante 250), com o target mapping `RievoRaioX-analyze` e o tile "RIEVO Raio-X". Fica.
- **16/11/2026, o papel `ZRIEVO_RAIOX_FLP`:** só o catálogo, atribuído ao `RXTIEZZI` com o OK do Renato. Fica enquanto o app estiver no FLP.
- **23/11/2026, o catálogo do FLP de novo:** o atalho do Raio-X regravado sem a chave `client`, o atalho `AigCentralAgentes-manage` e o tile da Central incluídos, e o nome do catálogo trocado para "AI Governance" (classe `ZCL_AIG_FLP_INSTALAR`). Fica.
- **16/11/2026, os caches:** os do FLP foram invalidados (`/UI2/INVALIDATE_CLIENT_CACHES` e `/UI2/INVALIDATE_GLOBAL_CACHES`). Não deixa nada configurado.

O perfil do SAL e o RAL não foram mexidos.

## Histórico de versões

| Versão | Data | O que mudou |
|---|---|---|
| 1.0 | 12/11/2026 | O inventário começa |
| 1.1 | 23/11/2026 | Os objetos do Raio-X utilizável (pacote `ZAIG`), o que mudou nos antigos e o que as provas deixaram gravado |
