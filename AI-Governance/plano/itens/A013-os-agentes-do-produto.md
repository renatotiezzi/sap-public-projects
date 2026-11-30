---
id: A013
titulo: Os agentes do produto: o motor, os seis agentes e os relatórios no monitor
grupo: Agentes do produto
responsavel: Renato Tiezzi
sprint: 
andamento: 24/11/2026 · o motor, os dois adaptadores (Anthropic e SAP), o Investigador e o dado do monitor construídos no S/4 de teste; a prova sem IA deu 7 de 7 e 47 casos esperam na fila; falta o certificado na STRUST, a chave da Anthropic e publicar a tela do monitor
dev: 
qas: 
prd: 
testes: []
---
# A013 — Os agentes do produto: o motor, os seis agentes e os relatórios no monitor

## O que é

O motor que roda os agentes do próprio produto dentro do SAP do cliente: quem dispara cada agente (um gatilho, a agenda ou o botão no monitor), a chamada à IA que o cliente escolheu, as ferramentas de leitura pela porta da Central, o registro de cada execução e o relatório de cada agente no monitor. Em cima dele, os seis agentes da [matriz](../../docs/AGENTES.md): o Investigador e o Atacante de prova aqui; o Revisor de acessos com o A009, o Revisor de mudança com o A010, o Revisor de código com o A011 e o Mapeador de dado pessoal com Dados e LGPD.

## Como está

- **24/11/2026:** a matriz aprovada pelo Renato ([a decisão](../../docs/decisoes/2026-11-24-os-seis-agentes-aprovados-construidos-agora-e-com-os-relator.md)); o desenho do motor, dos gatilhos e do monitor em [AGENTES.md](../../docs/AGENTES.md).
- **24/11/2026, a IA:** o motor fala com a Anthropic e com o Generative AI Hub da SAP, por adaptador ([a decisão](../../docs/decisoes/2026-11-24-o-motor-dos-agentes-fala-com-a-anthropic-e-com-a-ia-da-sap.md)); o teste começa pela conta Anthropic do Renato.
- **24/11/2026, construído no S/4 de teste:** as tabelas, o motor e o job de 5 minutos, os dois adaptadores, o Investigador com o perfil dele na Central, a conta de IA e o dado do monitor; a prova sem IA deu 7 de 7. O detalhe e o que falta estão em [tecnico/agentes/README.md](../../tecnico/agentes/README.md).
- **Falta (antes):** a chave da Anthropic cadastrada pelo Renato no SAP; construir as tabelas, o motor e a aba Agentes do monitor; o Investigador; o Atacante de prova.

## Desde o mapa 7.0 (25/11/2026)

Fica para a onda 2 do [catálogo](../../docs/CATALOGO_DOS_APPS.md), sem sprint até a data das ondas 2 e 3 ser decidida.
