# O dado só sai pelo MCP homologado da RIEVO

Data: 11/11/2026 · Quem decidiu: o usuário

## Decisão

O Portão só entrega dado a chamada feita pelo MCP homologado da RIEVO: pacote assinado, instalado pela TI, com a chave presa ao TPM do PC (não exportável) e a prova DPoP em cada chamada, mais o atestado do dispositivo gerenciado. Sem essa prova, o agente recebe só o protocolo. O que se homologa é o MCP (o cano), não o agente: qualquer host serve, desde que passe pelo nosso MCP.

> e se a gente criar o nosso mcp... e garantir que so funcione com mcp homologado ??? / ok, entao pode seguir e fazer isso testar usando atacante / defesa

## Por quê

O atestado do host era assinado com chave em arquivo comum: copiar a pasta copiava a identidade. E assim não dependemos de Claude Code, Copilot ou Joule implementarem a nossa extensão.
