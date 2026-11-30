# As melhorias: o que mais a revisão sugere

Versão 1.0 · 11/11/2026

Tudo o que a revisão 2 sugere e não coube nos outros documentos: o produto, a venda, o preço, a LGPD, a segurança do próprio produto, onde ele roda, o cansaço de alerta, a concorrência e o que cortar.

O que aqui é opinião está escrito como opinião. O que é fato tem a fonte ou a marca "não confirmado".

## 1. O produto

1. **Vender em degraus, do que não exige nada ao que exige muito.** Cada degrau funciona sozinho e prepara o seguinte:

   | Degrau | O que entrega | O que exige do cliente |
   |---|---|---|
   | 1. Raio-X | O relatório: as portas de máquina, os agentes ligados, as chaves sem dono, os registros desligados, os sinais de IA já em uso | Autorização e um usuário de leitura |
   | 2. A regra | O protocolo do cliente escrito e publicado: o documento que ele manda a consultorias e fornecedores | Uma oficina com segurança, jurídico e o dono do dado |
   | 3. O Portão | A porta dos agentes, com o aceite e o mínimo | BTP, identidade, propagação da pessoa |
   | 4. A custódia confirmada | O "entregue e confirmado" de todo dia | A conta empresarial de IA do cliente |
   | 5. A Ronda | O que entrou por fora | Os registros ligados |

2. **O degrau 2 é um produto por si.** Hoje nenhum cliente tem escrito, em formato que uma máquina leia, o que permite a um agente. O documento do protocolo, mesmo antes do Portão, entra no contrato da consultoria como anexo e vira a régua da auditoria. É barato de entregar e cria a necessidade do degrau 3.

3. **O painel que vende é "entregue e confirmado".** Uma linha por dia: quantas entregas, quantas confirmadas na conta do cliente, quantas não. É um número que o diretor entende e que nenhum concorrente mostra.

4. **O simulador de regra.** Antes de publicar uma versão, o cliente vê o que os últimos 30 dias de pedidos teriam recebido com ela. Evita a regra larga escrita por engano ([FUROS.md](FUROS.md), F21) e dá confiança para apertar.

5. **O modo "só observa" nos primeiros 30 dias.** O Portão liga registrando o que barraria, sem barrar. É o que a decisão "não barra por padrão" pedia, como fase e não como regime. O gancho da Anthropic tem o mesmo modo ("shadow mode"), e os dois se ligam juntos.

6. **O Speed Up como a prova viva.** O primeiro host que obedece é da própria RIEVO. Na demonstração, o cliente vê os dois lados: um host qualquer recebendo o mínimo e o Speed Up recebendo mais porque provou mais. Isso transforma a extensão de promessa em diferença visível.

7. **O kit da consultoria.** O cliente manda à consultoria: o protocolo, as contas da organização dele no provedor de IA e a configuração do host. O produto gera o kit. Tira do cliente o trabalho de explicar e põe a regra no primeiro dia do projeto.

8. **Um agente autônomo (sem pessoa na frente) é caso à parte.** Tem dono nomeado, chave própria, orçamento próprio e nunca herda o acesso de uma pessoa. Vale escrever isso no modelo de regra desde o início, porque é para onde os clientes vão.

## 2. A venda

1. **A pergunta que abre a porta:** "quem, entre os seus consultores e funcionários, já ligou uma IA no seu SAP, e com a conta de quem?" O Raio-X responde.
2. **Quem compra:** segurança da informação e o responsável pelo SAP, juntos. Quem assina o risco é o encarregado de dados e o jurídico. O orçamento costuma estar na segurança.
3. **O gatilho:** um projeto grande com consultoria (uma migração, um rollout), em que dezenas de pessoas de fora entram no DEV e no QAS. É quando o risco é maior e a regra ainda não existe.
4. **O que nunca prometer** (além do que o `AGENTS.md` já proíbe): "impede vazamento", "100%", "identifica todo agente", "em 15 minutos" antes de medir, "funciona com qualquer IA" (a custódia confirmada depende do provedor).
5. **A honestidade como argumento.** O quadro do garantido, provado e detectado vai na proposta comercial, na primeira página. O time de segurança do cliente desconfia de quem não mostra o limite.
6. **A consultoria como canal, não só como alvo.** A consultoria que adota o protocolo e o Speed Up chega ao cliente com a prova de que trabalha dentro da regra. É argumento de venda dela.

## 3. O preço

Opinião da revisão, sem pesquisa de mercado; os valores são do Renato.

1. **O Raio-X por preço fechado**, por paisagem (um conjunto de sistemas), como diagnóstico. É a entrada.
2. **A assinatura do Portão por ambiente protegido**, não por usuário nem por chamada: o cliente não quer ser cobrado por usar mais a IA, e contar chamadas incentiva a tirar agentes do Portão.
3. **A custódia confirmada e a Ronda como módulos** sobre a assinatura.
4. **A oficina da regra** como serviço de início.
5. Cuidado com o custo do cliente que não aparece na proposta: o BTP do produto, a conta empresarial de IA, o plano premium do registro de auditoria se quiser mais de 90 dias, e o que a propagação da pessoa pedir de configuração.

## 4. A LGPD

Não é parecer jurídico; é a lista do que levar ao advogado.

1. **O produto vigia pessoas.** A Ronda lê quem fez o quê; o receptor de custódia recebe a conversa inteira dos usuários da organização. Isso é monitoramento de empregado e de terceiro. Pede base legal (em geral, o legítimo interesse, com o teste de balanceamento escrito), transparência (a pessoa sabe que é monitorada: a página de aceite já diz) e o relatório de impacto antes do piloto.
2. **O receptor de custódia é a peça mais delicada.** Ele vê tudo o que a organização manda ao modelo, não só o que veio do SAP. O desenho precisa garantir: procura só os códigos, não guarda o resto, roda no cliente, e a regra de retenção dele é zero.
3. **Quem é o quê.** O cliente é o controlador. Se a RIEVO não tem acesso (o produto roda no BTP do cliente), ela é fornecedora de software, não operadora. No dia em que der suporte olhando dado, vira operadora, com contrato próprio. Vale decidir isso antes do primeiro cliente.
4. **A transferência internacional.** Mandar dado pessoal a um provedor de IA fora do país é transferência. O pseudônimo no Portão é o argumento mais forte: o que cruza a fronteira não identifica ninguém sem a tabela, que ficou no cliente. Não elimina a questão; reduz muito.
5. **O direito do titular.** "Para onde foi o meu dado?" O registro do Portão responde para o que passou por ele: é um ganho real para o encarregado.
6. **A prova.** O recibo do aceite e a auditoria precisam valer como prova: hora confiável, assinatura, guarda fora do alcance de quem é auditado. A auditoria de hoje não vale ([ERROS.md](ERROS.md), seção 6).
7. **O pacto com a consultoria.** A cláusula que obriga a consultoria a usar só a conta de IA do cliente e a aceitar o protocolo é o que dá consequência à prova.

## 5. A segurança do próprio produto

O Portão concentra o risco: quem o compromete tem o caminho ao SAP. O mínimo antes do primeiro cliente:

1. **Sem chave-mestra.** A pessoa é propagada; o Portão sozinho não lê nada no SAP.
2. **As chaves de assinatura** (do recibo, da aprovação, da auditoria) num serviço de chaves do BTP, com troca programada. Hoje nascem em memória a cada início (`jws.py`, `Signer`).
3. **A auditoria ancorada fora**: um resumo assinado por hora, guardado onde o Portão não escreve. E a própria Ronda auditada: quem leu o quê pelo produto.
4. **O Portão não guarda o dado**: guarda o digest, as classes e o rótulo. A tabela de pseudônimos é o único dado sensível que ele mantém, e tem prazo curto.
5. **O alerta não leva dado pessoal**: leva o identificador do achado, e a pessoa abre o painel com login.
6. **Separação de papéis**: quem escreve a regra não aprova a própria mudança; quem administra o Portão não vê os achados sobre si.
7. **A cadeia de fornecimento**: dependências fixadas e conferidas; o pacote assinado; a atualização aplicada pelo cliente, não empurrada.
8. **O modelo de ameaça escrito** (o Portão, o receptor, a página de aceite, o monitor) e **um teste de invasão por terceiro**.
9. **O servidor de desenvolvimento nunca vai a um cliente**: o `/dev/token` e a aprovação com identidades fixas saem do pacote.
10. **A injeção de prompt contra o próprio produto.** Se algum dia uma IA resumir os achados da Ronda, o texto dos registros do SAP é entrada não confiável. Melhor não pôr IA nesse caminho.

## 6. Onde ele roda

1. **No BTP do cliente, uma instalação por cliente.** A RIEVO não vê dado. É o que os documentos já propõem e está certo.
2. **O custo dessa escolha:** cada cliente é uma implantação e uma atualização. Compensa automatizar cedo (um pacote, um procedimento).
3. **O que precisa de endereço público:** o receptor de custódia (a Anthropic chama de fora) e a página de aceite (o consultor abre de fora). Os dois na frente do BTP do cliente, com o mínimo exposto. A Anthropic assina cada chamada; o receptor confere a assinatura.
4. **O IP de saída do BTP é da região, não do cliente** (não confirmado): por isso a lista de IPs do HANA não isola o Portão. A credencial isola.
5. **A S/4HANA Cloud Public Edition** pede outro desenho de propagação e de leitura de registros. Proponho deixar fora do primeiro ano e dizer isso.

## 7. O cansaço de alerta

1. **O Portão não manda alerta do que barrou por regra**: isso vai ao relatório do dia. Alerta é só o que pede uma decisão de alguém.
2. **Três gravidades, com dono**: age agora (a pessoa proibida tentando, o token de dois lugares, a entrega nunca confirmada de dado pessoal); olha hoje (o orçamento estourado, o host novo); resumo da semana (o resto).
3. **Cada alerta com a evidência e com dois botões**: é isso mesmo (e proíbe), ou é falso (e a linha de base aprende).
4. **A Ronda começa em modo relatório**, sem e-mail, até a taxa de falso alerta ser medida no piloto.
5. **A meta escrita**: no máximo um punhado de alertas de "age agora" por semana por cliente. Passou disso, o problema é a regra ou o limiar, não o cliente.

## 8. A concorrência

Não reconferido nesta revisão, salvo onde há fonte; o quadro vem do estudo de 10/11.

| Quem | Onde é forte | Onde o produto é diferente | O risco |
|---|---|---|---|
| **SAP AI Agent Hub** | Inventário e governança dos agentes declarados, dentro do LeanIX; pela busca, com A2A para trazer agentes de terceiros ([SAP News, 05/2026](https://news.sap.com/2026/05/future-enterprise-autonomous/)) | Vê o que foi declarado; o produto acha o que não foi, pelo registro do SAP, e cobra a regra do cliente na porta | A SAP pôr um ponto de política na frente das APIs (o Enterprise AI Gateway anunciado). Aí o Portão vira o serviço de regra que alimenta o gateway dela. O desenho já prevê ([ARQUITETURA_PROPOSTA.md](ARQUITETURA_PROPOSTA.md), seção 7) |
| **Onapsis, SecurityBridge** | Ameaças e vulnerabilidades do SAP, com base instalada e equipe de pesquisa | Eles protegem o SAP de ataque; o produto governa o uso legítimo de IA pela regra do dono do dado | Acrescentarem "detecção de agente" como mais uma regra. É a parte mais fácil de copiar: a Ronda não pode ser o diferencial |
| **Pathlock** | Acesso, segregação de funções, identidades não humanas | Governa quem pode; o produto governa o que sai e para onde foi | Estenderem a identidade de agente até a chamada |
| **Gateways de MCP em geral** | Alertar, barrar por lista, esconder ferramenta | Não conhecem o SAP, não têm a regra do dono do dado nem a custódia confirmada | O grupo de Interceptors do MCP padronizar o gancho de política: bom para o produto, que passa a rodar em qualquer gateway |
| **Os próprios provedores de IA** | O gancho e a API de auditoria na conta empresarial | Eles veem a conversa; não sabem o que saiu do SAP nem a regra do cliente. O produto liga os dois lados | Nenhum: é complemento |

O diferencial que resiste: **a regra do dono do dado, aceita e conferida dos dois lados** (o SAP de um, a conta de IA do outro). Cada concorrente tem um lado.

A janela: o estudo fala em 12 a 18 meses, sem fonte. Minha leitura: a parte de detecção fecha antes; a parte da regra aceita e da custódia confirmada demora mais, porque exige ligar duas pontas que nenhum fornecedor tem sozinho.

## 9. O que eu cortaria

| Cortar | Por quê |
|---|---|
| **A porta fechada como "entrada única de toda máquina"** | Não é configurável no RISE, para a operação se falhar, e não é necessária: basta a porta dos agentes e o inventário das outras |
| **O cofre das chaves técnicas** | Substituído pela propagação da pessoa |
| **O protocolo no 401** | Não chega a ninguém |
| **A regra em Cedar e o app Fiori das regras, agora** | Um arquivo versionado e uma tela simples bastam até o segundo cliente |
| **A custódia por salto como padrão a publicar** | Depende de adoção de terceiros e entrega declaração; a custódia confirmada entrega prova hoje |
| **O motor comportamental barrando sozinho, agora** | Sem dado real e sem linha de base, vai barrar gente. Começa como relatório |
| **A promessa dos 15 minutos** | Até o piloto medir |
| **O tile do Work Zone antes do piloto** | Um painel simples prova o mesmo |
| **A assinatura HTTP do agente (Web Bot Auth), o SCITT, o MCPS** | Rascunhos que não mudam o que o produto garante hoje |
| **A SEP antes de duas implementações** | A regra do MCP exige protótipo e, para estabilizar, duas implementações que conversem |
| **A leitura por SQL direto no HANA por agente** | Nenhum SQL de agente; só pelas ferramentas do Portão |
| **Marcar peça como "ok" com o SAP simulado** | Usar "testado em simulação" |

## 10. O que eu acrescentaria ao guia

1. O quadro do garantido, provado e detectado, como a primeira coisa depois da visão.
2. As três identidades (a pessoa, o host, a conta de IA) no lugar de "o agente".
3. Os quatro níveis de custódia.
4. Na lista de limites honestos: o agente que opera a tela; o Joule e os agentes da SAP; a conta de IA que o Portão não vê sem a confirmação do provedor; a isca que não resiste a quem a procura.

## Histórico de versões

| Versão | Data | O que mudou |
|---|---|---|
| 1.0 | 11/11/2026 | As sugestões da revisão 2: os degraus do produto, a venda, o preço, a LGPD, a segurança do produto, onde roda, o cansaço de alerta, a concorrência e os cortes |
