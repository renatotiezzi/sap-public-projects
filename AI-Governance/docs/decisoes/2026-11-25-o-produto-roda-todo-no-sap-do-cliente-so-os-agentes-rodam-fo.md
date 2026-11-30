# O produto roda todo no SAP do cliente; so os agentes rodam fora

Data: 25/11/2026 · Quem decidiu: o usuário

## Decisão

Tudo do AI Governance fica no SAP do cliente (porta, regras, registro, Raio-X, telas); so os agentes (Investigador e outros, que precisam da IA) rodam no nosso servidor. Nada de cofre de cripto nem codigo escondido. A protecao contra copia e o contrato (sem copia nem engenharia reversa), a licenca assinada presa ao numero de instalacao e ao SID, o S_DEVELOP fechando o pacote ZAIG para o desenvolvedor comum, e estar sempre uma versao a frente.

> ta entao vamos caminhar a gente deixa tudo no cliente nao to vendo saida

## Por quê

Codigo ABAP instalado no cliente sempre pode ser lido por quem administra o sistema; o cofre (codigo cifrado gerado na hora) seria marcado como risco critico pelas ferramentas de seguranca SAP e atrapalharia a venda de um produto de governanca; rodar fora so para proteger tira o produto do SAP, o que o Renato nao quer.
