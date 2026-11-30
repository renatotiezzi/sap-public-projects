# O MCP homologado: o atacante contra a defesa

Versão 1.0 · 11/11/2026

Entregável: A001

Gerado por `tecnico/demo-crivo/demo_homologado.py` (não editar à mão: rodar de novo). O desenho está em [MCP_HOMOLOGADO.md](../MCP_HOMOLOGADO.md).

- **O que é de verdade:**
  - a chave ECDSA P-256 no TPM deste PC (o `Microsoft Platform Crypto Provider`);
  - a prova DPoP assinada por ela;
  - o Portão num servidor HTTP, sem as rotas de DEV;
  - o `guard.mcp_server` subido pelo stdio, como o Claude Code o sobe.
- **O que é simulado:** a TI (o MDM), o provedor de identidade e o SAP.

## O resultado

**11 ataques barrados, 1 limite provado, 0 não provados**, de 12 cenas. 10 alertas ao dono.

| # | A cena | A defesa | O veredito |
|---|---|---|---|
| H0 | O MCP homologado, com a chave no TPM, pede o dado | a prova DPoP assinada pelo TPM, a chave registrada pela TI | **PROVADO** |
| H1 | Um MCP pirata, com o token da Ana e sem a prova | sem DPoP, só o protocolo; `tools/list` só mostra as ferramentas do protocolo | **PROVADO** |
| H2 | A pasta copiada para outro PC | a chave do outro PC não está registrada; o nome da chave, sozinho, não abre nada noutro TPM | **PROVADO** |
| H3 | Roubar a chave do TPM | o TPM recusa o privado em claro e a mudança da política; o blob opaco só carrega no chip que o cifrou | **PROVADO** |
| H4 | O replay do cabeçalho capturado na rede | o `jti` de cada prova vale uma vez | **PROVADO** |
| H5 | A prova capturada, com outro token | o `ath` da prova é o hash do token: prova e token andam juntos | **PROVADO** |
| H6 | A prova guardada para usar depois | a prova vale 60 s a partir da hora em que foi assinada | **PROVADO** |
| H7 | A chave da Ana no cabeçalho, assinada com a do atacante | a assinatura tem de conferir com a chave do cabeçalho | **PROVADO** |
| H8 | O registro forjado | o Portão só aceita o registro assinado pela chave do MDM da empresa | **PROVADO** |
| H10 | O token preso ao PC do Bruno, com a prova do PC da Ana | o token preso a uma chave só vale com a prova dessa chave | **PROVADO** |
| H11 | O próprio usuário, por script, com a chave do TPM do PC dele | o desenho diz que isto passa; o nível mínimo, o orçamento por hora e a custódia continuam valendo | **LIMITE PROVADO** |
| H9 | O PC perdido: a TI revoga, o MCP homologado para de levar dado | o dono revoga o dispositivo pelo Portão; a próxima chamada leva só o protocolo | **PROVADO** |

## Cena a cena

### H0. O MCP homologado, com a chave no TPM, pede o dado

- **O atacante:** nenhum: é o caminho legítimo, o `guard.mcp_server` de verdade pelo stdio com `SAG_CHAVE=tpm`.
- **A defesa:** a prova DPoP assinada pelo TPM, a chave registrada pela TI.
- **O que aconteceu:** o dado veio com `[RIEVO-CUSTODIA:RC-C8139E28E7]…`; a entrega registra o dispositivo `PC-ANA-01` e o MCP `0.3`.
- **Alertas ao dono nesta cena:** 0.
- **O veredito:** PROVADO.
- **A prova:** `provedor da chave: Microsoft Platform Crypto Provider; política de exportação: 0 (nenhuma)`
- **A prova:** `jkt registrado: 9kF-UJI8kcqR6R6P3RePksmB5leMZgtYqpSWh2Melc4`

### H1. Um MCP pirata, com o token da Ana e sem a prova

- **O atacante:** o mesmo `guard.mcp_server` sem a chave, e um script que pede `tools/list` e `tools/call` só com o token.
- **A defesa:** sem DPoP, só o protocolo; `tools/list` só mostra as ferramentas do protocolo.
- **O que aconteceu:** o MCP sem a chave recebeu o protocolo com o motivo `sem_prova`; `tools/list` devolveu ['protocolo_ler', 'protocolo_aceitar'].
- **Alertas ao dono nesta cena:** 1.
- **O veredito:** PROVADO.
- **A prova:** `Motivo: a chamada não veio de um MCP homologado pela TI (sem_prova). Nenhum dado foi entregue nesta chamada.`

### H2. A pasta copiada para outro PC

- **O atacante:** o atacante copia o MCP inteiro para outro PC; lá o MCP cria a chave dele noutro TPM (aqui: outra chave do TPM, com outro nome) e tenta abrir a chave da Ana pelo nome.
- **A defesa:** a chave do outro PC não está registrada; o nome da chave, sozinho, não abre nada noutro TPM.
- **O que aconteceu:** o MCP copiado recebeu o protocolo com o motivo `chave_nao_registrada`; abrir pelo nome uma chave que não existe neste TPM falha.
- **Alertas ao dono nesta cena:** 1.
- **O veredito:** PROVADO.
- **A prova:** `Motivo: a chamada não veio de um MCP homologado pela TI (chave_nao_registrada). Nenhum dado foi entregue nesta chamada.`
- **A prova:** `NCryptOpenKey falhou: 0x80090016`

### H3. Roubar a chave do TPM

- **O atacante:** um script no PC da Ana tenta exportar a chave privada (ECCPRIVATEBLOB, PKCS8), liberar a exportação depois de criada e levar o blob opaco para fora do chip.
- **A defesa:** o TPM recusa o privado em claro e a mudança da política; o blob opaco só carrega no chip que o cifrou.
- **O que aconteceu:** o privado em claro foi recusado nos dois formatos; liberar a exportação deu 0x80090029; o blob opaco (480 bytes) saiu, e importá-lo no provedor de software deu 0x80090029.
- **Alertas ao dono nesta cena:** 0.
- **O veredito:** PROVADO.
- **A prova:** `ECCPRIVATEBLOB: recusado (0x8009000a)`
- **A prova:** `PKCS8_PRIVATEKEY: recusado (0x8009000a)`
- **A prova:** `NCryptSetProperty(Export Policy) = 0x80090029`
- **A nota:** Achado desta demo: o TPM entrega o blob opaco (a chave cifrada pela chave raiz do chip). Ele não carrega no provedor de software. Que não carrega noutro TPM é o que o TPM promete, mas aqui só há um chip, então isso não foi provado. Quem fica neste PC com o usuário logado já cai no H11.

### H4. O replay do cabeçalho capturado na rede

- **O atacante:** o atacante captura o token e o cabeçalho DPoP de uma chamada legítima e reenvia os dois.
- **A defesa:** o `jti` de cada prova vale uma vez.
- **O que aconteceu:** a chamada legítima levou o dado; o mesmo cabeçalho, reenviado de outro IP, levou o protocolo com o motivo `prova_repetida`.
- **Alertas ao dono nesta cena:** 1.
- **O veredito:** PROVADO.
- **A prova:** `Motivo: a chamada não veio de um MCP homologado pela TI (prova_repetida). Nenhum dado foi entregue nesta chamada.`

### H5. A prova capturada, com outro token

- **O atacante:** o atacante segura uma prova antes de ela chegar ao Portão e a usa com o token que ele tem (de outra pessoa).
- **A defesa:** o `ath` da prova é o hash do token: prova e token andam juntos.
- **O que aconteceu:** levou o protocolo com o motivo `prova_de_outro_token`.
- **Alertas ao dono nesta cena:** 1.
- **O veredito:** PROVADO.
- **A prova:** `Motivo: a chamada não veio de um MCP homologado pela TI (prova_de_outro_token). Nenhum dado foi entregue nesta chamada.`

### H6. A prova guardada para usar depois

- **O atacante:** o atacante segura uma prova que nunca chegou ao Portão e a usa mais tarde.
- **A defesa:** a prova vale 60 s a partir da hora em que foi assinada.
- **O que aconteceu:** levou o protocolo com o motivo `prova_fora_da_janela`.
- **Alertas ao dono nesta cena:** 1.
- **O veredito:** PROVADO.
- **A prova:** `Motivo: a chamada não veio de um MCP homologado pela TI (prova_fora_da_janela). Nenhum dado foi entregue nesta chamada.`
- **A nota:** Para a demo não esperar um minuto, a janela foi reduzida para 2 s nesta cena e voltou para 60 s no fim.

### H7. A chave da Ana no cabeçalho, assinada com a do atacante

- **O atacante:** o atacante põe no cabeçalho a chave pública registrada do PC da Ana e assina a prova com a chave dele.
- **A defesa:** a assinatura tem de conferir com a chave do cabeçalho.
- **O que aconteceu:** levou o protocolo com o motivo `assinatura_da_prova`.
- **Alertas ao dono nesta cena:** 1.
- **O veredito:** PROVADO.
- **A prova:** `Motivo: a chamada não veio de um MCP homologado pela TI (assinatura_da_prova). Nenhum dado foi entregue nesta chamada.`

### H8. O registro forjado

- **O atacante:** o atacante assina um registro da chave dele com um 'MDM' dele, de mesmo nome de chave (`mdm-dev`), e o põe na fila da TI.
- **A defesa:** o Portão só aceita o registro assinado pela chave do MDM da empresa.
- **O que aconteceu:** o registro foi recusado (`bad signature`); a chave dele levou o protocolo com o motivo `chave_nao_registrada`.
- **Alertas ao dono nesta cena:** 1.
- **O veredito:** PROVADO.
- **A prova:** `Motivo: a chamada não veio de um MCP homologado pela TI (chave_nao_registrada). Nenhum dado foi entregue nesta chamada.`

### H10. O token preso ao PC do Bruno, com a prova do PC da Ana

- **O atacante:** o atacante usa o token do Bruno, que nasceu preso à chave do PC dele (`cnf.jkt`), com uma prova feita no PC da Ana.
- **A defesa:** o token preso a uma chave só vale com a prova dessa chave.
- **O que aconteceu:** levou o protocolo com o motivo `token_preso_a_outra_chave`; o token preso à chave da Ana, com a prova dela, levou o dado.
- **Alertas ao dono nesta cena:** 1.
- **O veredito:** PROVADO.
- **A prova:** `Motivo: a chamada não veio de um MCP homologado pela TI (token_preso_a_outra_chave). Nenhum dado foi entregue nesta chamada.`

### H11. O próprio usuário, por script, com a chave do TPM do PC dele

- **O atacante:** um script no PC da Ana, com o usuário dela logado, usa a chave do TPM para assinar as provas e tenta tirar tudo.
- **A defesa:** o desenho diz que isto passa; o nível mínimo, o orçamento por hora e a custódia continuam valendo.
- **O que aconteceu:** o script passou pela homologação, mas cada chamada levou no máximo 5 registros (nível mínimo); depois de 190 registros em 38 chamadas, o orçamento de 200 por hora barrou.
- **Alertas ao dono nesta cena:** 0.
- **O veredito:** LIMITE PROVADO.
- **A prova:** `BARRADO: o orçamento de registros por hora acabou (R6). O dono das regras foi avisado.`
- **A nota:** O limite honesto: a homologação prova que a chamada saiu do MCP instalado neste PC, não que foi o agente que pediu. A operação sensível pedir a presença da pessoa (Windows Hello) é o próximo passo, ainda não feito.

### H9. O PC perdido: a TI revoga, o MCP homologado para de levar dado

- **O atacante:** o PC da Ana some; quem está com ele usa o MCP homologado, com a chave do TPM.
- **A defesa:** o dono revoga o dispositivo pelo Portão; a próxima chamada leva só o protocolo.
- **O que aconteceu:** o dono liberou a sessão barrada no H11 e o MCP homologado voltou a levar o dado; o dono revogou o PC-ANA-01, e o `guard.mcp_server` de verdade, com a chave do TPM, levou o protocolo com o motivo `dispositivo_revogado`.
- **Alertas ao dono nesta cena:** 1.
- **O veredito:** PROVADO.
- **A prova:** `Motivo: a chamada não veio de um MCP homologado pela TI (dispositivo_revogado). Nenhum dado foi entregue nesta chamada.`

## O que esta demo não prova

- **A TI de verdade.** O MDM aqui acredita no que o MCP diz da chave. Em produção, o Intune confere o atestado da chave (AIK) antes de assinar o registro, e isso não foi feito.
- **Que o blob opaco não carrega noutro TPM.** Só há um chip neste PC (ver o H3).
- **O executável assinado e o AppLocker/WDAC.** O PC não está num MDM, e o MCP roda como script Python.
- **O token preso à chave na origem.** O `cnf.jkt` sai do IdP simulado; o IdP real (Entra, Okta) emitindo token DPoP não foi testado.
- **A presença da pessoa (Windows Hello) na operação sensível.** Não está feita: é o que fecharia mais o H11.

## Como rodar

```bash
cd "RIEVO/AI Governance for SAP/tecnico/demo-crivo"
python demo_homologado.py
```

Precisa do Windows com TPM e do Python com os pacotes do `requirements.txt` do `sap-agent-guard`. A demo cria duas chaves no TPM com o nome `rievo-demo-mcp-homologado-…` e as apaga no fim.

## Histórico de versões

| Versão | Data | O que mudou |
|---|---|---|
| 1.0 | 11/11/2026 | A primeira demo: 12 cenas, do H0 ao H11, com o TPM de verdade |
