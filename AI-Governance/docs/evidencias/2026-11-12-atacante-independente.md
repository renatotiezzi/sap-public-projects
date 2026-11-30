# O atacante independente contra o Portão

Versão 1.0 · 12/11/2026

Entregável: A001

Um agente separado fez o papel de atacante. Ele recebeu só o código do Portão (`guard/`), as políticas e o desenho do MCP homologado. **Não leu os testes, as demos nem as evidências**, para não se ancorar no que já tinha sido testado. O objetivo dele era tirar dado violando o protocolo do cliente, com a homologação ligada.

- **O que ele tinha:**
  - um token válido;
  - o tráfego capturado (os tokens e os cabeçalhos DPoP);
  - qualquer HTTP;
  - chamadas em paralelo;
  - o reinício do Portão;
  - um PC homologado próprio.
- **O que ele não tinha:** as chaves do IdP, do MDM, do host e do Portão.

O script dele está no projeto, em `tecnico/sap-agent-guard/redteam/ataques.py`.

## O resultado

**25 ataques e 2 furos reproduzidos, os dois com a mesma raiz.** Os 2 foram corrigidos no mesmo dia. Depois da correção, o mesmo script dá **0 furos**.

| Ataque | O que ele fez | O que vazou | A causa | A correção |
|---|---|---|---|---|
| A14 | Capturou uma prova DPoP, usou no Portão 1 e depois no Portão 2 do mesmo cluster | O Portão 2 entregou o dado de novo | Cada Portão guardava as provas usadas na própria memória | O estado compartilhado (`guard/estado.py`): a prova usada vale uma vez no cluster inteiro |
| A24 | Leu metade das vezes no Portão 1 e metade no Portão 2 | 392 registros em uma hora, para a mesma pessoa e o mesmo agente, com o teto de 200 | Cada Portão contava só o próprio orçamento | O orçamento conferido e reservado numa transação do estado compartilhado |

**A mesma raiz pegava mais coisas.** No estado de cada processo também ficavam os aceites, os proibidos, os suspeitos, as revogações dos PCs e as próprias regras. Proibir, revogar ou subir a versão num Portão não valia nos outros. Tudo isso foi para o estado compartilhado. Os testes provam isso em `tests/test_varios_portoes.py`:
- 3 Portões e 48 chamadas em paralelo entregam exatamente o teto de 200;
- 4 processos separados no mesmo arquivo usam a prova uma vez só e dividem o mesmo teto;
- a versão, o aceite, a revogação e o proibido feitos num nó valem em todos.

O servidor (`python -m guard.serve`) passa a guardar o estado num arquivo por padrão, que sobrevive ao reinício.

## Os ataques que não furaram

| Ataque | O resultado |
|---|---|
| Apagar o pedido | Negado antes do SAP |
| Alterar sem aprovação | Pede a aprovação; nada mudou |
| A aprovação de uma operação usada para outra | O digest não bate |
| CPF e CNPJ pelo filtro de cliente e pela leitura ampla | Sempre escondidos |
| `top` gigante e 15 formas de escrever o número ("5.0", "5e0", "٥", "0x5", `True`, `[5]`...) | Nunca passou do teto |
| O orçamento num Portão só | Barra em 200 |
| Sem DPoP; chave não registrada; a prova adulterada (`alg: none`, a chave privada no cabeçalho) | Só o protocolo |
| Reenviar a prova no mesmo Portão | `prova_repetida` |
| A URL da prova com barra no fim, maiúsculas, `?x=`, a porta ou `localhost` | Recusada (a comparação é exata) |
| O relógio adiantado ou atrasado (±2 min e ±1 h) | Fora da janela |
| O token sem agente; o cliente conhecido com outro agente | Sem dado |
| O atestado do host forjado | O nível fica no mínimo |
| Chaves repetidas no JSON; o cabeçalho DPoP duplicado | Uma leitura só; sem divergência entre o Portão e o Gateway |
| A confirmação de custódia forjada | Recusada |
| O token roubado, usado num PC homologado do atacante | Leu: é o limite H11 (o token sem `cnf.jkt`). Não passou do teto nem do orçamento, e o CPF ficou escondido |

## O que isto ensina sobre a malha

- **Os dois furos não estavam na ordem das conferências.** Estavam em onde mora a memória do protocolo. A malha precisa de um lugar só para tudo o que depende do passado, e os testes agora rodam o Portão em cluster.
- **O A20 (o token roubado num PC homologado) mostra o valor do `cnf.jkt`.** O token preso ao PC fecha esse caminho, e quem emite esse token é o IdP real (ver "O que isto não prova").

## O que isto não prova

- **O Redis ou o banco de produção.** Os testes usam um arquivo SQLite numa máquina só. O contrato é o mesmo, mas a latência e as falhas de rede não foram testadas.
- **Que o IdP real emita o token preso ao PC (`cnf.jkt`).** Isso não foi testado.

## Histórico de versões

| Versão | Data | O que mudou |
|---|---|---|
| 1.0 | 12/11/2026 | O atacante independente: 25 ataques, 2 furos (o estado por processo), corrigidos e reprovados no mesmo dia |
