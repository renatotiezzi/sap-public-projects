# O relatório dos ataques

Entregável: A001

O relatório "Ataques ao Portão" mostra, ataque por ataque, o que o Portão fez com cada atacante: se barrou e registrou a pessoa, o motivo e o PC; se só neutralizou, sem alerta; ou se furou. O entregável é um app Fiori no FLP do sistema do cliente (decisão de 12/11/2026), ainda não feito: [A ESCLARECER: em qual sistema SAP o app é publicado]. A página `pagina/index.html` foi só um rascunho interno.

Os números saem dos testes de verdade, nunca escritos à mão:

1. `coletar.py` roda cada prova num processo próprio, com um gancho na auditoria do Portão e nos alertas. As provas são o atacante independente (antes e depois da correção), as duas demos, a suíte e o atacante aleatório (60 sementes de 2.000 passos). Ele grava `dados/<prova>.json`.
2. `gerar.py` transforma esses dados nas tabelas da página e grava `publicar/*.json`.
3. A página (`pagina/index.html`) e as tabelas são anexadas à página publicada.

**A área do Raio-X no S/4** (o Speed Up ataca o S/4 da RIEVO; os programas do Raio-X pegam): cada rodada grava um arquivo em [`tecnico/raiox-s4/rodadas/`](../raiox-s4/rodadas/), com os ataques (a capacidade do Speed Up, o alvo, a hora e a evidência) e a saída do teste `ZRIEVO_RAIOX_TESTE`. Os cenários estão em `rodadas/cenarios.json`. `python raiox.py` confere cada cenário pela regra esperada e grava `publicar/raiox_*.json`. As rodadas 1 a 6 vêm do diário do [plano de melhoria](../../docs/RAIOX_PLANO_DE_MELHORIA.md).

```bash
cd "RIEVO/AI Governance for SAP/tecnico/relatorio"
python coletar.py
python gerar.py
```

A rodada inteira leva uns 4 minutos e precisa do TPM deste PC, por causa da demo do MCP homologado.

## O que os números dizem

- **"Barrado e identificado":** uma regra do Portão ou do Gateway barrou a chamada e gravou na auditoria a pessoa, o agente, o motivo e, quando há prova do chip, o PC.
- **"Neutralizado, sem alerta":** o ataque não tirou dado fora do protocolo, mas nenhuma regra marcou a pessoa como atacante. Por exemplo, o CPF que saiu escondido ou o atestado forjado que só deixou o nível no mínimo. É a lacuna de identificação.
- **"Limite conhecido":** o H11, o A20, o C14 e o C19 (ver o [mapa da malha](../../docs/MALHA.md)).
- As cenas do SAP, do HANA e da chave de integração (C17 a C22) são pegas pela Ronda, fora do Portão, e por isso não aparecem com o motivo do Portão.
