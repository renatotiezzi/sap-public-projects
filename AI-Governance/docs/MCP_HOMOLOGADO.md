# O MCP homologado

Versão 1.1 · 11/11/2026

Entregável: A001

O Portão só entrega dado a uma chamada feita pelo MCP homologado da RIEVO. O que se homologa é o MCP, não o agente. Qualquer host (Claude Code, Copilot, Speed Up) serve, desde que passe pelo nosso MCP. A decisão está em [decisoes/2026-11-11-o-dado-so-sai-pelo-mcp-homologado-da-rievo.md](decisoes/2026-11-11-o-dado-so-sai-pelo-mcp-homologado-da-rievo.md).

## O furo que isto fecha

O atestado do host era assinado com uma chave guardada num arquivo comum. Quem copiasse a pasta levava a chave e passava a se apresentar como o host. O token do agente, sozinho, também não prova nada: é um texto que qualquer script reapresenta.

## As quatro peças

| Peça | O que é | Em produção | Na prova deste PC |
|---|---|---|---|
| 1. O pacote | O `sap-agent-guard` MCP empacotado e assinado, instalado pela TI | MDM (Intune) + AppLocker/WDAC: só roda o executável assinado | Fora da prova: o PC não está num MDM |
| 2. A chave | Par ECDSA P-256 criado **dentro do TPM**, sem permissão de exportar | Igual, com o atestado da chave (AIK) conferido no registro | **Real**: `Microsoft Platform Crypto Provider` pelo `ncrypt.dll` |
| 3. O registro | A TI registra a chave no Portão: a impressão da chave (`jkt`, RFC 7638) ligada ao dispositivo e à versão do MCP | O MDM assina o registro depois de conferir que a chave é do TPM | Um "MDM simulado" assina o registro (`mcp-enrollment+jwt`) |
| 4. A prova por chamada | Cada `POST /mcp` leva o cabeçalho `DPoP` (RFC 9449): método, URL, hora, `jti` único e o hash do token (`ath`), assinado pela chave do TPM | Igual, e o token do IdP nasce preso à chave (`cnf.jkt`) | **Real**, com a chave do TPM |

O Portão confere, nesta ordem:
1. a prova DPoP é válida e assinada pela chave do cabeçalho;
2. a chave está registrada e o registro foi assinado pelo MDM;
3. o dispositivo não foi revogado;
4. o método e a URL batem;
5. a hora é recente (60 s);
6. o `jti` nunca foi usado;
7. o `ath` é o hash deste token;
8. se o token traz `cnf.jkt`, ele é a mesma chave.

Qualquer falha leva só o protocolo, nunca o dado, e gera um alerta ao dono.

## O atacante e a defesa

| # | O atacante | O que ele tenta | O que a defesa faz |
|---|---|---|---|
| H1 | MCP pirata | Chamar o Portão com o token, sem prova | Só o protocolo; alerta "MCP não homologado" |
| H2 | A cópia da pasta | Rodar o nosso código em outro PC (outra chave, não registrada) | Só o protocolo |
| H3 | Roubar a chave | Exportar a chave privada do TPM | O TPM recusa a exportação |
| H4 | O replay | Reenviar uma prova DPoP capturada | `jti` repetido: negado |
| H5 | A prova com outro token | Usar a prova capturada com o token de outra pessoa | `ath` não bate: negado |
| H6 | A prova velha | Guardar a prova e usar depois | Hora fora da janela: negado |
| H7 | A chave trocada no cabeçalho | Pôr a chave registrada no cabeçalho e assinar com a dele | A assinatura não confere: negado |
| H8 | O registro forjado | Assinar um registro da chave dele com uma chave que não é a do MDM | O registro não confere: negado |
| H9 | O dispositivo perdido | Usar o PC depois que a TI o revogou | Revogado: negado |
| H10 | O token preso a outra chave | Token com `cnf.jkt` de um PC e a prova de outro | Chave diferente: negado |
| H11 | O próprio usuário, por script | Usar o MCP homologado do próprio PC, fora do agente | **Limite**: passa. O nível, o orçamento, a custódia e a detecção de robô continuam valendo |

## O que a demo provou

[A prova](evidencias/2026-11-11-mcp-homologado.md) usa o TPM de verdade deste PC e o `guard.mcp_server` subido pelo stdio. **11 ataques barrados e 1 limite provado (H11)**, de 12 cenas. Os testes (`test_homologado.py` e `test_homologado_e2e.py`, 26) cobrem os mesmos ataques e mais as provas adulteradas (`alg: none`, HS256, a chave privada no cabeçalho, outra curva), o replay em paralelo e o registro vencido.

**O achado do H3:** o TPM recusa a chave privada em claro (`ECCPRIVATEBLOB` e `PKCS8`, erro `0x80090029`). Também recusa liberar a exportação depois de criada. Mas ele entrega o blob opaco, que é a chave cifrada pela chave raiz do próprio chip. O provedor de software não o carrega. Que ele não carrega noutro TPM é o que o TPM promete, mas não foi provado aqui, porque este PC só tem um chip.

## O que isto não garante

- **O que o agente faz com o dado depois que recebe.** A custódia e o DLP seguem como a camada para isso.
- **Quem tem o PC na mão, com o próprio usuário logado, usa a chave ali mesmo (H11).** A chave não sai do TPM, mas pode ser usada nele. A operação sensível pede a presença da pessoa (Windows Hello), e isso ainda não está feito.
- **O PC pessoal, sem gerenciamento.** Ele não tem registro, então leva só o protocolo.

## Histórico de versões

| Versão | Data | O que mudou |
|---|---|---|
| 1.0 | 11/11/2026 | O desenho: as quatro peças, a ordem da conferência e os 11 ataques |
| 1.1 | 11/11/2026 | O resultado da demo com o TPM de verdade e o achado do blob opaco |
