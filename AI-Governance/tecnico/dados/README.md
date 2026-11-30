# Os dados de configuração

A configuração que o AI Governance precisa para funcionar, exportada do S/4 de teste (RIEVO, client 250) em 26/11/2026, uma tabela por arquivo JSON. Com o [inventário do SAP](../INVENTARIO_SAP.md), é o que basta para reconstruir o produto noutro SAP: os objetos sobem pelo repositório, e estes dados recarregam a configuração.

| Pasta | As tabelas | O que é |
|---|---|---|
| `regras` | `ZAIG_REGRA`, `ZAIG_RG_EST`, `ZAIG_RG_PAR`, `ZAIG_RG_EXC`, `ZAIG_RG_EMP`, `ZAIG_RG_MODELO`, `ZAIG_MODELO_RG`, `ZAIG_RG_DEPARA` e `ZAIG_RG_NBLOQ` | O catálogo de regras, o estado na empresa (ligada, efeito, parâmetros), as exceções, as regras da empresa, os modelos e o de/para dos IDs antigos |
| `categorias-e-funcoes` | `ZAIG_CATEG`, `ZAIG_CAT_CRIT`, `ZAIG_CAT_EXC` e `ZAIG_FUNCAO` | As categorias de dado, os critérios de onde o SAP as tira, as exceções e as funções de IA |
| `perfis-e-acessos` | `ZAIG_PERFIL`, `ZAIG_PERMIS`, `ZAIG_PERF_FUN` e `ZAIG_FERRAM` | O acesso de cada IA: as ferramentas, as funções, os sistemas e o horário |
| `agentes` | `ZAIG_AGENTE` e `ZAIG_AG_CAD` | As IAs cadastradas, com o dono e o acesso, e os agentes do produto |
| `raiox` | `ZAIG_RX_CFG` e `ZAIG_RX_EXC` | A configuração e as exceções do Raio-X |
| `configuracao` | `ZAIG_CONFIG` | O modo do bloqueio, a simulação, o limiar do caso e os prazos de retenção |
| `controles-e-riscos` | `ZAIG_CONTROLE`, `ZAIG_CTRL_NORMA`, `ZAIG_CTRL_REGRA`, `ZAIG_RISCOS` e `ZAIG_RISCO_CTRL` | Os controles, as normas e os riscos dos oito objetos |

**O que fica fora, de propósito:**
- os dados de chamada e de log (`ZAIG_CHAMADA`, `ZAIG_CH_*`, `ZAIG_RG_LOG`, `ZAIG_RG_RISCO`, `ZAIG_RX_ACHADO` e afins);
- os casos, as pendências e as evidências;
- a chave da IA (`ZAIG_AG_CHAVE`) e a licença (`ZAIG_LICENCA`).

Cada arquivo traz a tabela, a origem, a data e as linhas, sem o campo de mandante. A exportação foi feita pela IA, só leitura no SAP.
