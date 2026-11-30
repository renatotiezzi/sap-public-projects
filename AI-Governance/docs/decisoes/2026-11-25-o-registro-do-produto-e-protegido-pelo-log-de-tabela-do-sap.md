# O registro do produto e protegido pelo log de tabela do SAP; o lacre assinado so se um auditor pedir

Data: 25/11/2026 · Quem decidiu: o usuário

## Decisão

O registro das chamadas das IAs fica numa tabela Z gravada so pela classe do produto, com o log de tabela do SAP ligado nela, e o Raio-X alerta quando alguem altera ou apaga o registro, limpa o log de tabela ou desliga a gravacao de mudancas. O lacre (a impressao digital assinada com o certificado do SAP) fica para quando um auditor ou um cliente pedir a garantia contra mudanca direto no banco.

> tem tabela z que salva log vc ativa, nao eh mais facil?? ... Sim, assim

## Por quê

Nao reinventar a roda: o SAP ja registra a mudanca em tabela; o lacre so acrescenta a protecao contra quem mexe direto no banco.
