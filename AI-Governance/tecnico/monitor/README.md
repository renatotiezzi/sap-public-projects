# Monitor MCP (o app, o serviço e a ponte HTTP)

O Monitor MCP é o app de quem vigia: o que pessoas, usuários técnicos e IAs estão fazendo no SAP, e por que chamou atenção. A versão 3.0 (25/11/2026) deixou o Fiori elements de abas com listas cruas e passou ao padrão visual da Visão geral, da Central e do Guardrails: UI5 freestyle, com cartões, gráficos, linha do tempo e o porquê de cada regra. O desenho das telas está em [docs/MONITOR.md](../../docs/MONITOR.md).

| O quê | Objeto |
|---|---|
| App | `ZAIG_MONITOR` (id `aig.monitor`, fonte em `app/webapp`), aberto por `#AigMonitor-analyze`. Com `?dia=AAAAMMDD&usuario=X`, abre direto no caso |
| A ponte HTTP do app | SICF `/sap/bc/zaig/monitor`, handler `ZCL_AIG_MON_HTTP`: `resumo`, `frase`, `caso`, `dossie`, `chamadas`, `saude` (só leitura, só com S_ADMI_FCD AUDD) |
| Os dados das telas | `ZCL_AIG_MON_API` lê os casos (`ZAIG_RX_I_CASO`), os achados (`ZI_AIG_RX_ACHADOS`, que desde 25/11 lê a `ZAIG_RX_I_ACHN`: o ID de hoje, L00 a L18, também no achado gravado antes), as chamadas (`ZAIG_CHAMADA`), as entradas por fora (`ZAIG_FORA`), os pareceres (`ZAIG_AG_RELAT`), as exceções (a `ZAIG_RG_EXC` do catálogo único; as da `ZAIG_RX_EXC` antiga foram copiadas) e a saúde (`ZCL_AIG_RX_VIGIA`) |
| O porquê de cada regra | `ZCL_AIG_MON_PORQUE`: as regras L00 a L18 do log (o Raio-X; eram R0 a R18), com o nome e a gravidade do catálogo único e os motivos de chamada barrada, em linguagem de negócio, com "o que olhar" |
| As atividades do dia já calculadas | a tabela `ZAIG_MON_ATIV` e o job `ZAIG_MON_AQUECER` (programa de mesmo nome, de hora em hora): o dossiê de um usuário movimentado leva ~30 s para virar atividades; o job calcula antes os casos de hoje e de ontem |
| A instalação | `ZCL_AIG_MON_INSTALAR`: cria o nó SICF, recalcula o índice UI5 do app, limpa o cache do launchpad e agenda o job. Pode rodar de novo |
| A versão 2.x (Fiori elements) | a fonte ficou em `app-fe-2.x/` só como histórico; o serviço `ZUI_AIG_MONITOR` (binding `ZUI_AIG_MONITOR_O4`) continua publicado |
| A publicação no Gateway, o atalho e o papel | `ZCL_AIG_MON_PUBLICAR`, `ZCL_AIG_MON_FLP`, `ZCL_AIG_PAPEL_GOVERNANCA` |
| As regras, a coleta e as CDS por trás | em `../raiox-s4`: `ZCL_AIG_RX_REGRAS`, `ZCL_AIG_RX_COLETA`, `ZCL_AIG_RX_QUERY`, `ZAIG_RX_ACHADO`, `ZAIG_RX_PERFIL`, `ZC_AIG_RX_ACHADOS`, `ZI_AIG_RX_DOSSIE` e as CDS `ZAIG_RX_*` |

O endereço no S/4 de teste: `https://ndc-s4hana.opus-idc.com.br:8100/sap/bc/ui2/flp?sap-client=250#AigMonitor-analyze`

**Para publicar uma mudança do app:**
1. `node app/preload.js` (gera o `Component-preload.js` da fonte; nunca editar o preload à mão);
2. o deploy do `app/webapp` no BSP `ZAIG_MONITOR` (pacote `ZAIG`), pelo Speed Up (`sap.ui5.app.plan` e depois `sap.ui5.app.deploy`);
3. rodar a `ZCL_AIG_MON_INSTALAR` (o índice UI5 e o cache do launchpad) e a `ZCL_AIG_CACHE_SERVICOS` (o cache do ICM).

**Cuidados aprendidos:**
- O UI5 deste S/4 é 1.108 e não publica as variáveis CSS do tema: as cores estão escritas direto no `css/style.css`.
- No sap.viz deste UI5, `plotArea.window` e `isFixedDataPointSize: false` fazem o gráfico se redesenhar sem parar e a página trava. Os rótulos das horas são só o número (0 a 23).
- O PCRE do ABAP liga o modo estendido: espaço no padrão é ignorado, use `\s`.

Prova em 25/11/2026, no Chrome do Alienware (as telas em `docs/MONITOR.md`):
- **O início:** 24 casos e 11 graves no dia, a linha por hora, a linha do tempo com as barradas da porta e os achados graves, os casos em cartões com o porquê e a frase das atividades.
- **O caso do MVFLEMOS:** as 2 atividades do dia em linha do tempo, os 4 achados agrupados por regra com o porquê e o que olhar, o convite para a investigação e o dossiê cru (12.880 linhas, mostrando 500) só no botão do fim.
- **As chamadas:** 66 no dia, por hora e por agente, e a lista em cartões com a ação em frase ("Abriu a conexão", "Pediu a lista de ferramentas").
- **Exceções e saúde:** a coleta, o job, a licença, as 4 exceções com a validade e as 19 regras com o porquê.
