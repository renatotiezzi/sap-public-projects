# No S/4 de teste da RIEVO o Speed Up nao pede autorizacao nem barra o projeto

Data: 27/11/2026 · Quem decidiu: o usuário

## Decisão

O AI Governance e uma POC no S/4 de teste da RIEVO (client 250, conexao Rievo DEV). Nesse ambiente o Speed Up so acelera: nao pede nenhuma autorizacao, nao abre pop-up de aprovacao e nao deixa reserva prendendo objeto. Uma gravacao recusada pelo SAP volta como erro e solta o objeto; a reserva parcial que ja existe se concilia lendo o sistema. Continuam valendo: nao travar usuario real e nao mexer no SAL/RAL sem avisar.

> garanta que vc consiga fazer o que for necessario, speedup nao deve te barrar num ambiente de teste... esse projeto nesse ambiente nao deve pedir NENHUMA autorizacao !! o speedup so acelera o projeto essa POC

## Por quê

A POC parou varias vezes esperando o usuario liberar reservas do Speed Up que nao chegavam; o Speed Up deve acelerar o projeto, nao barrar.
