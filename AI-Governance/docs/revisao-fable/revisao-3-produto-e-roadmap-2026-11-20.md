# A revisão 3: o produto inteiro e o roadmap (20/11/2026)

Versão 1.0 · 20/11/2026

Entregável: A008

A revisão de tudo o que foi construído e planejado até 20/11/2026, feita pelo Claude Fable 5.2 a pedido do Renato: o que está errado, o que eu faria diferente, as opções que ainda não estavam na mesa e o roadmap corrigido. O roadmap em si mora no [plano](../PLANO.md); aqui fica o porquê.

## O veredito

**A direção está certa e o produto ainda não está pronto para um cliente.** O Raio-X funciona e achou coisas de verdade. Mas o plano cresceu para 11 apps e 13 frentes enquanto o primeiro app ainda tem defeitos que um cliente veria no primeiro dia. O risco maior hoje não é técnico: é fazer muita coisa rasa. O roadmap novo estreita: **três módulos bem feitos até o primeiro piloto**, e cada frente nova só abre quando a anterior passa por um portão de qualidade.

## Os erros e as correções

### 1. Os documentos se contradizem sobre o que é o produto

| Onde | O que diz |
|---|---|
| [Guia](../GUIA.md) (10/11) | Um app no BTP, aberto pelo Work Zone; módulos Raio-X, Ronda, Regras, Portão, Custódia |
| [O Raio-X como produto](../RAIOX_PRODUTO_NO_SAP.md) (13/11) | Dentro do S/4 do cliente, com o motor num sistema da RIEVO na fase 3 |
| [Cockpit](../COCKPIT.md) (19/11) | Tudo dentro do S/4, 11 apps |
| [Plano](../PLANO.md), [Status](../STATUS.md), Estado | Diziam que nada rodava em nenhum ambiente; itens A001 a A007 de 10/11 |

**Correção feita nesta revisão:** o plano, os itens, o estado e o guia foram regravados com uma verdade só: o produto roda dentro do S/4 do cliente, instalado por ordem de transporte, e a ordem do trabalho é a do [plano](../PLANO.md).

### 2. O nome "RIEVO" está dentro do produto

A RIEVO é o ambiente de teste (decisão de 19/11), mas o nome está em todos os objetos (`ZCL_RIEVO_*`, `ZRIEVO_*`, o pacote), no texto da licença (`RIEVO-RAIOX`), no certificado que assina a licença (`O=RIEVO`) e nos documentos antigos, que falam em "produto da RIEVO".
- **Correção:** os objetos novos nascem com o prefixo `ZAIG_` (a Central de Agentes já nasce assim). Os antigos são renomeados numa passada só, antes do primeiro cliente (item A008).
- **O certificado da licença precisa ser gerado de novo** com o nome da empresa dona do produto. Toda licença emitida com o de hoje deixa de valer; por isso é antes do primeiro cliente, não depois.
- [A ESCLARECER: qual é a empresa dona do produto, a que assina a licença e o contrato. Sem isso, o certificado, o contrato e o registro no INPI ficam parados.]

### 3. O nome "AI Governance" tem dois problemas

- **É descritivo.** O INPI não dá exclusividade a termo que só descreve o produto; qualquer concorrente pode usar "AI Governance". Dá para vender com ele, não dá para proteger.
- **Já ficou pequeno.** O plano tem acessos, fraude, licenças e código Z, que não são IA.
- **Sugestão, sem desfazer a decisão:** manter "AI Governance" como o nome da linha e registrar os nomes dos módulos, que são distintivos (Raio-X é fraco; "Central de Agentes" também é descritivo). [A ESCLARECER: se vale um nome de marca registrável por cima, antes de gastar com identidade visual.]

### 4. O Raio-X avisa demais para ser usado

Os números do S/4 de teste em 20/11, sete dias de coleta:

| Regra | Linhas | Usuários | Leitura |
|---|---|---|---|
| R1, senha errada repetida | 641 | 28 | Quase tudo é `SAP_WFRT` e `SAP_SYSTEM`: configuração quebrada, não ataque |
| R2, comunicação sem criptografia | 568 | sem usuário | Uma linha por IP por hora; é um achado de configuração, não 568 |
| R9, transação de leitura de tabela | 348 | 95 | Num sistema de treinamento, todo mundo usa a SE16 |
| R17, volume acima da linha de base | 302 | 87 | A linha de base tem poucos dias |
| Todas | 2.779 | mais de 120, de 7.637 cadastrados | |

Um gestor que abre 2.779 linhas na primeira semana fecha o app e não volta. É o defeito número um do produto, e mais regras só pioram.
- **O caso:** juntar as linhas num caso por usuário e por dia, com a nota de risco do caso. A tela principal mostra dezenas de casos, não milhares de linhas.
- **A exceção com validade:** "o `SAP_WFRT` falhando logon do próprio servidor é conhecido até 31/12", dita por quem tem autorização, com justificativa. Venceu, volta.
- **O achado de configuração separado do achado de comportamento:** R2 e a R18 de configuração aparecem uma vez, no Check-up.
- **A calibração na instalação:** as duas primeiras semanas em modo de aprendizado, sem gravidade alta para a R17.

### 5. O Raio-X só mostra; ninguém fica sabendo

O achado crítico fica esperando alguém abrir o app. **Avisar vale mais do que bloquear**, e é mais seguro: um e-mail (ou Teams) para o responsável quando nasce um caso crítico. Entra antes do bloqueio.

### 6. O bloqueio automático é perigoso

A decisão de 20/11 permite ao Raio-X travar quem sai do caminho. Se isso existisse em 18/11 com as regras de hoje, o `SAP_WFRT` (o workflow) seria candidato a bloqueio. As travas que a Central de Agentes já nasce respeitando:
- só bloqueia usuário **cadastrado como agente** na Central; nunca pessoa, nunca usuário técnico de integração que a Central não conhece;
- três modos: desligado, avisar, bloquear; a instalação nasce em "desligado";
- todo bloqueio grava quem, quando e por quê, e desfaz com um clique;
- um interruptor geral que desliga todos os bloqueios.

### 7. A licença tem três fragilidades

- **O app não confere a licença.** A coleta e o relatório param sem licença; o app Fiori lê a tabela direto e continua mostrando o que já foi gravado. É aceitável, mas tem de ser decisão e não acidente.
- **Um produto de segurança que para de vigiar quando a licença vence é ele mesmo um risco.** Sugestão: vencida, a coleta segue por 30 dias com um aviso no app e no log; só depois para.
- **A conferência grava um arquivo temporário no servidor a cada vez** (o PSE em `DIR_TEMP`). Num cliente com gravação de arquivo restrita, a licença válida daria "inválida". Antes do primeiro cliente: testar com um usuário sem poderes, e ter o caminho alternativo (o certificado guardado na STRUST do cliente, um passo do Basis na instalação).
- Continua valendo o limite dito em 18/11: quem lê o código tira a conferência.

### 8. O próprio produto tem os defeitos que ele aponta nos outros

- **O job da coleta roda com o usuário de uma pessoa** (`RXTIEZZI`). É exatamente o achado "job agendado por usuário de diálogo". A instalação precisa de um usuário técnico do produto, com o papel mínimo.
- **Ninguém vigia o vigia.** Quem desligou o job, mudou uma regra, apagou achados ou criou uma exceção? O produto precisa registrar as mudanças nele mesmo e avisar quando a coleta para (o caso do spool cheio em 18/11 só foi visto por acaso).
- **O Raio-X guarda nome de usuário, IP e terminal por 30 dias: é dado pessoal** (LGPD). Falta registrar quem abriu cada dossiê (já estava pendente) e escrever a base legal para o cliente (segurança, legítimo interesse).
- **Os objetos de sobra continuam no S/4** (as classes de ataque, as sondas, o app V2). Apagar pede a aprovação do Renato no Speed Up desktop.

### 9. O produto só roda em S/4HANA recente

O app é Fiori elements V4 sobre RAP, com view entities: isso exige S/4HANA 2020 ou mais novo (ABAP 7.55). Boa parte dos clientes SAP no Brasil ainda está em ECC ou em S/4 antigo. O motor (a classe) roda em versões mais antigas; a tela não.
- **Opções:** (a) assumir S/4HANA 2021 ou mais novo e dizer isso na oferta; (b) manter o relatório clássico (`ZRIEVO_RAIOX`, em ALV) como a tela dos sistemas antigos. A opção (b) é barata porque o relatório já existe.
- [A ESCLARECER: a versão mínima que o produto promete.]

### 10. Instalou num sistema só

Tudo foi provado num único S/4, criado objeto a objeto. Nunca foi instalado por ordem de transporte num sistema limpo. Os passos manuais conhecidos: publicar o serviço V4 (`/IWFND/V4_ADMIN` e `/IWBEP/V4_ADMIN`), o tile no launchpad (que ainda não abre), a licença e o job. Sem a prova de instalação limpa e um manual de instalação de uma página, não existe produto para entregar.

### 11. O tile no launchpad continua sem abrir

Está parado desde 16/11. O app abre pelo endereço direto. É o primeiro item do portão de qualidade, porque todo app novo vai precisar do mesmo caminho. Próxima tentativa: criar o catálogo pela ferramenta standard (`/UI2/FLPD_CUST` ou o gerenciador de conteúdo `/UI2/FLPCM_CUST`) e conferir se o launchpad está no modo de espaços e páginas, em que o app precisa estar numa página.

### 12. Dois Portões

Existe o Portão em Python (`sap-agent-guard`, 187 testes, aprovação humana assinada, identidade presa ao TPM) e nasce agora a Central de Agentes em ABAP, dentro do SAP. Manter dois produtos que fazem a mesma porta é caro.
- **Decisão desta revisão:** a Central de Agentes em ABAP é o produto. O Portão em Python vira o laboratório das camadas avançadas (a aprovação humana presa à operação, a identidade do agente), que entram na Central quando houver cliente pedindo.
- **Uma promessa que muda:** no Portão em Python, a IA nunca recebia credencial do SAP. Na Central, o agente autentica no endereço MCP com um usuário técnico do SAP. A proteção passa a ser: esse usuário só tem autorização para aquele endereço (sem RFC, sem GUI), e o Raio-X trata qualquer outro uso dele como desvio. Para depois: trocar a senha por OAuth 2.0 ou certificado, que o ABAP já oferece.

### 13. A política de API da SAP pode pegar o nosso próprio produto

A política de 2026 restringe IA que planeja e executa chamadas às APIs da SAP. Um endereço MCP que o próprio cliente publica em Z, lendo tabelas da SAP para um agente, pode cair nessa discussão. Antes de vender a Central: ler o texto oficial e posicionar o produto como **inventário e controle** (o cliente sabe e limita o que a IA faz), com a opção de ficar atrás do MCP Gateway da própria SAP quando o cliente o tiver.

### 14. A nota de 0 a 100 e a caixa "Pergunte"

- **A nota sem fórmula pública não convence auditor.** Definir: a nota de uma área é o percentual dos controles dela que passam, pesado pela gravidade; e mostrar sempre o número de achados ao lado.
- **A caixa "Pergunte" é uma IA lendo o SAP do cliente dentro de um produto que governa IA.** Ela tem de passar pela Central de Agentes como qualquer agente, com perfil e registro. Fica para depois da Central.

## As opções que não estavam na mesa

| Opção | O que é | Por que vale |
|---|---|---|
| **O check-up como produto de entrada** | Uma ordem de transporte, uma rodada, um relatório com a nota e os 20 achados principais | Vende sem projeto, em uma semana, e abre a porta para o monitoramento contínuo |
| **Iscas (honeytokens)** | Um usuário, uma tabela e um programa falsos, que ninguém tem motivo para tocar | Qualquer acesso é achado de altíssima confiança, sem falso positivo. Agentes de IA exploram o sistema e caem nelas |
| **Enviar os achados ao SIEM do cliente** | Sentinel, Splunk ou o SAP ETD, por syslog ou arquivo | Cliente grande exige; é barato de fazer e tira a objeção "já tenho SOC" |
| **O passaporte do agente** | Cada agente cadastrado ganha um usuário técnico com nome padronizado (`AGT_*`) | O Raio-X classifica sem errar, e a contagem de documentos por agente (a licença digital da SAP) sai de graça |
| **A visão de vários sistemas** | Um S/4 central que recebe os achados de DEV, QAS e PRD | Depois do piloto; todo cliente tem mais de um sistema |
| **O relatório clássico para sistemas antigos** | O ALV que já existe | Abre o mercado de ECC e de S/4 antigo |

## O portão de qualidade

Uma frente nova só abre quando a anterior tem tudo isto:
1. instalada por ordem de transporte num sistema limpo, com o manual de instalação;
2. o tile abre no launchpad;
3. roda com um usuário técnico do produto, de papel mínimo;
4. a tela principal cabe numa página (casos, não linhas) e tem exceção com validade;
5. cada regra tem um teste que prova que pega e um que prova que não pega;
6. o que o módulo grava e quem o consulta está escrito para a LGPD.

## O roadmap corrigido

Está no [plano](../PLANO.md), em sprints, com os itens em `plano/itens/`. Em uma linha por etapa:

| Etapa | O que entrega | O que saiu ou mudou |
|---|---|---|
| **Agora: a fundação** (A008) | Uma arquitetura só, os nomes, a instalação limpa, o tile, o usuário técnico, a limpeza das sobras | Era invisível no plano antigo |
| **Agora: o Raio-X utilizável** (A002) | Os casos, as exceções, o aviso por e-mail, o vigia do vigia | Antes o plano só somava regras |
| **Agora: a Central de Agentes** (A004) | Os agentes, os perfis, o servidor MCP gerado, o bloqueio em três modos | Substitui o "Portão" como produto; em construção numa subconversa |
| **Em seguida: o Cockpit mínimo e o Check-up** (A005, A003) | A tela inicial com dois módulos e o check-up de entrada | O Check-up sobe: é o que abre a venda |
| **O piloto** (A006) | Um cliente, com autorização por escrito | Só depois do portão de qualidade |
| **Depois do piloto** | Acessos, Mudanças com o chamado, Código Z, Integrações | A ordem entre eles se decide com o que o piloto pedir |
| **Mais tarde** | Fraude, Licenças, Dados e LGPD, Auditoria, a caixa "Pergunte", o Portão avançado, o motor fora do cliente | Ficam no [plano macro](../PLANO_MACRO_DE_FRENTES.md), sem item nem data |

## O que depende do Renato

- [A ESCLARECER: a empresa dona do produto (assina a licença e o contrato).]
- [A ESCLARECER: a versão mínima do SAP que o produto promete.]
- [A ESCLARECER: a licença vencida para a coleta na hora ou depois de 30 dias de aviso.]
- Aprovar, no Speed Up desktop, a limpeza dos objetos de sobra do S/4 de teste.
- Guardar a chave privada da licença num cofre (pendente desde 18/11).

## Histórico de versões

| Versão | Data | O que mudou |
|---|---|---|
| 1.0 | 20/11/2026 | A revisão 3: os catorze pontos, as opções novas, o portão de qualidade e o roadmap corrigido |
