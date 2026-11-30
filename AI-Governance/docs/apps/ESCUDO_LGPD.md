# Escudo LGPD por dentro

Versão 1.0 · 25/11/2026 · Pesquisa para o app **Escudo LGPD** ("Estou dentro da LGPD?") do AI Governance for SAP · Entregável: A005 (com A020, A021 e A023)

> **Como ler as marcas.** As marcas valem para cada afirmação:
>
> - **[Fato]**: texto de lei, de resolução, de formulário oficial ou de documentação oficial da SAP, ou dado lido no S/4 de teste da RIEVO. A leitura no S/4 vem com "lido no S/4 da RIEVO" e o número da evidência do Speed Up.
> - **[Fonte de fornecedor]**: o que um fornecedor afirma sobre o próprio produto.
> - **[Fórum]**: comunidade, blog, artigo não revisado ou fonte secundária, como a Wikipédia.
> - **[Inferência]**: a minha leitura, sem fonte que a confirme.
>
> Quando a marca vem de um trecho de busca, e não da página lida inteira, isso está dito. A complexidade vai em baixa, média ou alta, sem estimativa de horas ([a decisão](../decisoes/2026-11-25-sem-estimativa-de-horas-a-complexidade-no-lugar.md)). Para a força jurídica que o app mostra ao DPO, vale a convenção do catálogo: **fato** é o que o texto da norma diz ou o que o SAP mostra, e **interpretação** é o enquadramento sem decisão da ANPD que o confirme.
>
> **Limite desta pesquisa.** O orçamento de buscas da sessão (200 por turno, dividido entre os pesquisadores) acabou na metade do trabalho. Daí em diante só li páginas cujo endereço já tinha e conferi o que deu no S/4 da RIEVO pelo Speed Up, só lendo.
>
> - **Não há nenhum achado de [Fórum] sobre IRF, ILM e RAL.** As experiências de quem implantou ficaram para uma próxima rodada.
> - Ficaram sem conferência: a fórmula da alíquota-base da Res. 4/2023 (está em imagem no Diário Oficial), o licenciamento do ILM, se o IRF traz dado bloqueado e o sucessor do TDMS.
>
> Cada lacuna está marcada onde aparece e listada no fim.

## Em uma página

**O Escudo é viável dentro do S/4, e a parte mais valiosa é também a mais simples: ler o que o SAP já registra e mostrar ao DPO com a força certa.** O SAP guarda, em tabelas que um programa ABAP lê, quase tudo de que o DPO precisa:

- **De onde veio cada mandante.** Na `CCCFLOWV2`, cada cópia de mandante tem o mandante de origem, o sistema de origem por RFC, o perfil e a data. No S/4 da RIEVO há 8 cópias registradas, todas locais [Fato, lido no S/4 da RIEVO, evi_57d872c8].
- **Se o registro de leitura está ligado e o que cobre.** As configurações e o interruptor por mandante ficam em `SRAL_CONFIG` e `SRAL_PARAMS`. Na RIEVO só o mandante 250 tem configuração: 10 ativas e 109 inativas [Fato, lido no S/4 da RIEVO, evi_09a79eca].
- **Se a busca do titular está liberada.** O estado do IRF fica em `DTINF_SYS_STATE`, vazia na RIEVO [Fato, lido, evi_0f09e622].
- **As regras de retenção e bloqueio do ILM.**

Nenhuma ferramenta de privacidade do mercado chega a esse nível. A OneTrust lê o banco HANA, o Purview lê só metadados por RFC e as brasileiras não se ligam ao SAP (seção 4).

**Os artefatos da ANPD estão definidos com precisão suficiente para o produto preenchê-los.**

- **A comunicação de incidente.** A Res. CD/ANPD 15/2024 lista 12 informações obrigatórias (art. 6º, § 2º), e o formulário da ANPD tem 14 blocos com as opções de marcar. O produto preenche do SAP o tipo e a categoria dos dados, o número de titulares afetados, o total de titulares da atividade, as crianças e os idosos, as medidas antes do incidente e as datas. O resto vem do DPO.
- **O registro das operações.** O modelo simplificado da ANPD tem 8 campos, e 6 deles saem do SAP.
- **O RIPD.** Não há modelo oficial. A ANPD dá uma lista de conteúdo e o critério de alto risco, e o produto monta o rascunho a partir dessa lista. O modelo do governo federal tem licença que proíbe obra derivada comercial (seção 1.3).
- **A multa.** A fórmula da Res. 4/2023 é aberta (`Vmulta = Vbase × (1 + agravantes − atenuantes)`), com as alíquotas por gravidade e o atenuante de 20% por programa de governança. Falta conferir a fórmula exata do grau do dano.

**Três pontos pedem cuidado e decisão do dono.**

1. **O que a IA leu desta pessoa.** Hoje a `ZAIG_CHAMADA` guarda o alvo, as linhas e a categoria, mas não guarda quem foi lido [Fato, lido, evi_c0cc3baf]. Para o pedido do titular e o número de titulares do incidente, a porta precisa gravar a chave do titular lido. É uma mudança no núcleo e cria um registro novo de dado pessoal.
2. **A comparação entre PRD e QAS.** Ela só é segura com HMAC, um hash com chave secreta. Um SHA-256 puro de CPF se quebra por força bruta, porque o CPF tem só 10⁹ bases [Inferência, apoiada no EDPB, seção 3.3]. O hash continua sendo dado pessoal pseudonimizado, nunca anônimo.
3. **O relógio de 3 dias úteis.** Ele conta da ciência do controlador (art. 6º, § 1º). Se o produto detecta e ninguém olha, isso já pode contar como ciência [Interpretação]. O desenho precisa de um aviso que não se perca.

**Veredito por peça** (detalhe na seção 5.6):

| Peça | Complexidade |
|---|---|
| A matriz por ambiente | Média |
| O QAS tem gente de verdade: rastro e dígito | Baixa |
| O QAS tem gente de verdade: comparação por HMAC | Alta |
| As proteções do SAP | Baixa (estado); média (cobertura) |
| O que a IA leu, por categoria | Média |
| O que a IA leu, por titular | Alta |
| O incidente com o formulário | Média |
| O titular com 15 dias | Alta |
| A transferência por destino de IA | Média |
| O registro e o RIPD em rascunho | Alta |
| O simulador | Baixa |

O produto **nunca protocola** nada na ANPD nem envia comunicação ao titular. Ele prepara, conta o prazo e guarda a prova. O peticionamento é do encarregado, com login gov.br, no SEI!ANPD [Fato] ([ANPD](https://www.gov.br/anpd/pt-br/assuntos/incidente-de-seguranca)).

## 1. Os artefatos da ANPD que o produto preenche

### 1.1 A comunicação de incidente: o que a Res. 15/2024 exige

- **Prazo:** três dias úteis, contados do conhecimento de que o incidente afetou dados pessoais (art. 6º, caput e § 1º) [Fato] ([LegisWeb](https://www.legisweb.com.br/legislacao/?id=458235)).
- **Complemento:** pode vir, justificado, em até 20 dias úteis da comunicação (§ 3º) [Fato].
- **Pequeno porte:** os prazos contam em dobro (§ 8º) [Fato].
- **Como se comunica:** por formulário eletrônico da ANPD (§ 4º), pelo encarregado com prova de vínculo ou por representante com poderes (§ 5º). Os documentos de representação seguem no mesmo prazo (§ 6º) [Fato].
- **As 12 informações obrigatórias** (art. 6º, § 2º) [Fato] ([LegisWeb](https://www.legisweb.com.br/legislacao/?id=458235)):
  1. a natureza e a categoria dos dados pessoais afetados;
  2. o número de titulares afetados, com o número de crianças, adolescentes e idosos quando couber;
  3. as medidas técnicas e de segurança antes e depois do incidente, ressalvados os segredos comercial e industrial;
  4. os riscos, com os possíveis impactos aos titulares;
  5. os motivos da demora, se houver;
  6. as medidas para reverter ou mitigar os efeitos;
  7. a data da ocorrência, quando for possível saber, e a data do conhecimento;
  8. os dados do encarregado ou de quem representa o controlador;
  9. a identificação do controlador e, se for o caso, a declaração de pequeno porte;
  10. a identificação do operador, quando couber;
  11. a descrição do incidente, com a causa principal se conhecida;
  12. o total de titulares cujos dados são tratados nas atividades afetadas.
- **Quando o risco é relevante** (art. 5º): quando o incidente pode afetar significativamente os interesses e direitos fundamentais dos titulares **e** envolve ao menos um critério [Fato] ([LegisWeb](https://www.legisweb.com.br/legislacao/?id=458235)):
  - dados sensíveis;
  - dados de crianças, adolescentes ou idosos;
  - dados financeiros;
  - dados de autenticação;
  - dados sob sigilo legal, judicial ou profissional;
  - dados em larga escala.

  A larga escala considera o número de titulares, o volume, a duração, a frequência e a extensão geográfica (§ 2º).
- **A ANPD pode pedir mais a qualquer tempo** (art. 8º) [Fato]: o registro das operações, o RIPD e o relatório de tratamento do incidente. Ou seja, o incidente puxa os outros dois artefatos.

### 1.2 O formulário da ANPD, campo a campo

O canal é o **SEI!ANPD**, pelo peticionamento eletrônico: menu "Processo Novo", tipo "ANPD – Comunicados de Incidentes à Agência Nacional de Proteção de Dados". O formulário, preliminar ou completo, vai no "Documento Principal", e a prova de representação nos "Documentos Complementares" [Fato] ([ANPD](https://www.gov.br/anpd/pt-br/assuntos/incidente-de-seguranca)).

- **O complemento** vai por peticionamento intercorrente, no mesmo processo, com o formulário editável `formulario_cis_anpd.docx`. A ANPD avisa que a comunicação preliminar sozinha não cumpre o art. 48 [Fato] (mesma fonte).
- **Documento marcado como público** fica aberto na pesquisa pública do SEI [Fato]. O produto deve lembrar o DPO de marcar o nível de acesso.

A lista abaixo saiu do `.docx` oficial, baixado da página da ANPD em 25/11/2026. O texto já cita a Res. 15/2024 e os 20 dias úteis [Fato] ([formulário CIS](https://www.gov.br/anpd/pt-br/canais_atendimento/agente-de-tratamento/comunicado-de-incidente-de-seguranca-cis/formulario_cis_anpd.docx/@@download/file)). Uma versão anterior, que ainda circula em órgãos públicos, falava em "30 dias corridos" e "prazo sugerido de 2 dias úteis". O produto deve usar só a versão atual [Fato] ([cópia antiga na CDRJ](https://portosrio.gov.br/sites/default/files/2025-files/cdrj_formulario_cis_anpd.pdf)).

A coluna "De onde vem no produto" é a proposta [Inferência]. "SAP" quer dizer lido no sistema. "Produto" quer dizer calculado pelo Escudo. "DPO" quer dizer digitado ou confirmado por ele.

| Bloco do formulário | Campos e opções | De onde vem no produto |
|---|---|---|
| Dados do controlador | Razão social, CNPJ/CPF, endereço, cidade, estado, CEP, telefone, e-mail; declara ser ME/EPP (sim/não); declara ser agente de pequeno porte (sim/não); número aproximado de titulares tratados pela organização | SAP: empresa (T001, ADRC) e CNPJ da empresa. Produto: o número aproximado de titulares é a contagem de BPs pessoa física e de empregados. DPO: o porte |
| Dados do encarregado | Possui encarregado (sim/não); nome, CNPJ/CPF, telefone, e-mail | Cadastro do Escudo (a ficha do encarregado, uma vez) |
| Notificante / representante | O próprio encarregado ou outro; nome, CNPJ/CPF, telefone, e-mail; aviso de que a prova de legitimidade vai junto (ato de designação, procuração, contrato social) | Cadastro do Escudo; o produto lista os anexos que faltam |
| Tipo de comunicação | Completa / Preliminar (complemento em 20 dias úteis, art. 6º, § 3º) / Complementar (no mesmo processo) | Produto: sugere "preliminar" se faltar campo obrigatório ou a comunicação aos titulares; abre o relógio dos 20 dias úteis |
| Avaliação do risco | Pode acarretar risco ou dano relevante / não acarretou (só na complementar) / ainda em apuração (só na preliminar); justificativa | Produto: os critérios do art. 5º marcados a partir das categorias (sensível, financeiro, autenticação, idade, escala); DPO decide e justifica |
| Da ciência | Meio: identificado pelo próprio controlador, notificação do operador, denúncia de titular ou terceiro, notícias ou redes sociais, notificação da ANPD, outros; descrição; dados do operador (razão social, CNPJ/CPF, e-mail) | Produto: "identificado pelo próprio controlador" quando a origem é um achado do Raio-X; o operador vem do cadastro da IA (o fornecedor) |
| Da tempestividade | Quando ocorreu; quando tomou ciência; quando comunicou à ANPD; quando comunicou aos titulares; justificativa se passou de 3 dias úteis; outras autoridades comunicadas | Produto: a ocorrência vem do carimbo do primeiro evento (`ZAIG_CHAMADA` ou log); a ciência vem da confirmação do DPO; as datas de comunicação vêm dos marcos que o DPO registra |
| Comunicação aos titulares | Comunicados (sim / não, sem risco / não, em andamento / não, em apuração); quando serão; forma (individual por escrito, individual com confirmação, anúncio público, ampla divulgação, outros, não se aplica); descrição; quantos comunicados individualmente; justificativa; conferência dos 5 conteúdos mínimos (resumo e data, dados afetados, riscos, medidas, contato) | Produto: a contagem de titulares com canal de contato (e-mail ou telefone no endereço do BP) e o rascunho do texto com os 5 conteúdos; DPO: o envio, que é sempre fora do produto |
| Descrição do incidente | Tipo mais específico (18 opções, de ransomware com e sem transferência a falha de software e "outro não cibernético"); como ocorreu; causa raiz; medidas para corrigir a causa | Produto: sugere "acesso não autorizado a sistemas" ou "divulgação indevida" quando a origem é uma IA fora da política; DPO confirma |
| Impactos sobre os dados | Confidencialidade / integridade / disponibilidade; sensíveis (origem racial ou étnica, religião, opinião política, saúde, biométrico, genético, vida sexual, filiação); demais (identificação básica, documento oficial, contato, meio de pagamento, cópia de documento, sigilo, financeiro, nome de usuário, autenticação, imagem/áudio/vídeo, geolocalização, outros) | SAP e produto: o tipo de acesso (leitura = confidencialidade; escrita = integridade) vem da chamada; as categorias vêm da `ZAIG_CATEG` mapeada para as opções do formulário |
| Riscos e consequências | Houve RIPD da atividade (sim/não); total de titulares tratados nas atividades afetadas; titulares afetados (total, crianças/adolescentes, outros vulneráveis); categorias de titulares (funcionários, prestadores, estudantes, clientes, usuários, inscritos, pacientes, ainda não identificadas, outros) com a quantidade de cada; consequências prováveis (12 opções); impacto provável (4 níveis, uma marcação) | Produto: o total da atividade é a contagem de titulares no objeto (ex.: todos os clientes pessoa física); os afetados são os titulares distintos lidos; as crianças e os idosos vêm da data de nascimento do BP, quando existe; as categorias de titulares vêm do papel do BP e do RH. DPO: consequências e impacto |
| Medidas de segurança | Dados protegidos contra identificação (integral, parcial, não); descrição; medidas antes do incidente (18 opções: política, gestão de risco, registro de incidentes, acesso físico e lógico, segregação de rede, criptografia, backup, gestão de ativos, antivírus, firewall, atualização, logs, monitoramento, MFA, pentest, plano de resposta, outras); medidas depois; regulação setorial (sim/não, qual) | SAP: "registros de acesso (logs)" só se o RAL e o Security Audit Log estavam ligados no sistema e na data; "controle de acesso lógico" pela porta da IA e pelas regras; "registro de incidentes" pelo próprio Escudo. DPO: o resto |
| Declaração | "Declaro, sob as penas da lei..." e assinatura | DPO, sempre |

**O que o produto entrega.** O formulário é preenchido dentro do SEI. Por isso o produto entrega uma **ficha na ordem exata do formulário**, com cada resposta e a origem dela, para o DPO copiar. Entrega também o `.docx` preenchido para o complemento. Cada campo mostra se veio do SAP (fato) ou de uma sugestão (interpretação) [Inferência].

### 1.3 A comunicação ao titular e o registro do incidente

- **Ao titular** (art. 9º) [Fato] ([LegisWeb](https://www.legisweb.com.br/legislacao/?id=458235)):
  - **Prazo:** também três dias úteis.
  - **Conteúdo mínimo:** natureza e categoria dos dados, medidas de segurança, riscos e impactos, motivo da demora, medidas de mitigação, data do conhecimento, contato do encarregado.
  - **Forma:** linguagem simples, de forma direta e individual quando o titular é identificável. Quando não é, o aviso público fica no ar por pelo menos três meses.
  - **Declaração:** a declaração de comunicação, com os canais usados, vai à ANPD em até três dias úteis depois do prazo (§ 4º).
- **O registro de todo incidente, comunicado ou não** (art. 10) [Fato]:
  - **Guarda:** pelo menos 5 anos.
  - **Conteúdo mínimo:** data do conhecimento, circunstâncias, natureza e categoria dos dados, número de titulares, avaliação de risco, medidas, forma e conteúdo da comunicação, ou o motivo de não comunicar.
  - **Para o produto:** o Escudo guarda **todo** caso do Raio-X que o DPO tratou como incidente, inclusive o não comunicado. A guarda vai ao Cofre de Evidências [Inferência].

### 1.4 O RIPD: o que a ANPD orienta

- **Não há modelo oficial.** Enquanto o tema não for regulado, "controladores têm flexibilidade para determinar as melhores estruturas e formatos de seu RIPD" [Fato] ([ANPD, perguntas e respostas](https://www.gov.br/anpd/pt-br/canais_atendimento/agente-de-tratamento/relatorio-de-impacto-a-protecao-de-dados-pessoais-ripd)).
- **Envio:** o RIPD vai à ANPD só quando ela pede [Fato] (mesma fonte).
- **Quando a ANPD pode exigir o RIPD** [Fato] (mesma fonte): segurança e investigação (art. 4º, § 3º), legítimo interesse (art. 10, § 3º), poder público (art. 32) e tratamentos em geral, inclusive de dados sensíveis (art. 38).
- **Quando elaborar:** fora desses casos, é recomendado quando o tratamento for de alto risco. O ideal é fazê-lo antes de começar o tratamento e revisá-lo de forma contínua [Fato] (mesma fonte).
- **O critério de alto risco é emprestado do art. 4º da Res. 2/2022:** pelo menos um critério geral e um específico [Fato] (mesma fonte; [Res. 2/2022](https://www.in.gov.br/en/web/dou/-/resolucao-cd/anpd-n-2-de-27-de-janeiro-de-2022-376562019)).
  - Gerais: larga escala, ou afetar significativamente interesses e direitos fundamentais.
  - Específicos: tecnologias emergentes ou inovadoras, vigilância de áreas públicas, decisão só automatizada, dados sensíveis ou de crianças, adolescentes e idosos.
- **Conteúdo mínimo do art. 38, parágrafo único:** os tipos de dados coletados, a metodologia de coleta e de segurança, e a análise das medidas, salvaguardas e mecanismos de mitigação [Fato] ([Planalto](https://www.planalto.gov.br/ccivil_03/_ato2015-2018/2018/lei/l13709.htm)).
  - A ANPD recomenda uma lista mais longa, os itens "a" a "l": partes envolvidas, finalidades, bases legais, princípios, riscos identificados, resultado da avaliação, medidas e aprovações [Fato] ([ANPD](https://www.gov.br/anpd/pt-br/canais_atendimento/agente-de-tratamento/relatorio-de-impacto-a-protecao-de-dados-pessoais-ripd)).
- **Unidade:** "Um RIPD corresponde a cada projeto/processo do controlador", e operações semelhantes podem caber num só [Fato] (mesma fonte).
- **O modelo federal (SGD/MGI, versão 1.0 de 31/07/2026) é um bom esqueleto, mas não pode ser copiado pelo produto.** [Fato] ([modelo](https://www.gov.br/governodigital/pt-br/privacidade-e-seguranca/ppsi-2.0/arquivos/modelo-de-ripd-v1-0-31072026.pdf))
  - As seções: necessidade, descrição do tratamento, fluxo, agentes, compartilhamento, transferência internacional (já com a Res. 19/2024), eliminação, sistemas, um capítulo por princípio do art. 6º, riscos e medidas, e as versões integral e publicável.
  - A licença é **CC BY-NC-ND 4.0**: proíbe uso comercial e obra derivada.
  - **Para o produto:** o rascunho do Escudo segue a lista de conteúdo da ANPD (perguntas e respostas), que é orientação e não obra protegida, e não copia o modelo do governo [Inferência].
- **Regulamento próprio do RIPD:** está na agenda regulatória de 2025-2026 [Fato, trecho de busca] ([balanço da agenda, 01/2026](https://www.gov.br/anpd/pt-br/assuntos/regulacao/agenda-regulatoria-1/agenda-regulatoria-2025-2026/balanco-agenda-regulatoria-2025-2026-01-2026.pdf/@@display-file/file)). Um texto de terceiro diz que a análise de impacto estava em finalização em agosto de 2026, sem fonte oficial [Fórum, trecho de busca]. O rascunho do produto tem de ser fácil de reestruturar quando o regulamento sair [Inferência].

### 1.5 O registro das operações (art. 37)

- **A lei pede o registro, mas não diz o formato.** "O controlador e o operador devem manter registro das operações de tratamento" [Fato] ([Planalto](https://www.planalto.gov.br/ccivil_03/_ato2015-2018/2018/lei/l13709.htm)).
- **O modelo simplificado para agentes de pequeno porte** foi publicado em 14/06/2023, em Excel e PDF, e não é obrigatório [Fato, segundo fonte secundária] ([Felsberg](https://www.felsberg.com.br/anpd-sugere-modelo-de-registro-de-atividades-de-tratamento-de-dados-para-agentes-de-tratamento-de-pequeno-porte-atpp/); [Mayer Brown](https://www.mayerbrown.com/pt/insights/publications/2023/06/anpd-publishes-record-of-processing-activities-ropa-template-for-small-processing-agents)). Escritórios o usam como "parâmetro mínimo para qualquer agente" [Fonte de fornecedor, trecho de busca].
- **Os 8 campos, como os rótulos do artigo** [Fonte de fornecedor] ([Felsberg](https://www.felsberg.com.br/anpd-sugere-modelo-de-registro-de-atividades-de-tratamento-de-dados-para-agentes-de-tratamento-de-pequeno-porte-atpp/)):
  1. informações de contato do agente;
  2. categorias de titulares;
  3. categorias de dados pessoais;
  4. medidas de segurança;
  5. período de armazenamento;
  6. processo, finalidade e base legal;
  7. compartilhamento com terceiros;
  8. observações.

  Não li a planilha original, então os nomes exatos das colunas são lacuna.
- **No setor público** há um guia federal de registro, versão 1.0 de 01/07/2026 [Fato, trecho de busca; não li] ([guia](https://www.gov.br/governodigital/pt-br/privacidade-e-seguranca/ppsi-2.0/arquivos/guia-para-elaboracao-do-registro-das-operacoes-de-tratamento-v1-0-01072026.pdf)).

### 1.6 A dosimetria da multa (Res. CD/ANPD 4/2023)

**A fórmula:** `Vmulta = Vbase × (1 + Agravantes − Atenuantes)`, com `Vbase = alíquota-base × faturamento sem tributos` [Fato] ([LegisWeb](https://www.legisweb.com.br/legislacao/?id=442688)).

**O faturamento** é o do último exercício, no ramo de atividade em que ocorreu a infração (art. 11) [Fato] ([DOU](https://www.in.gov.br/en/web/dou/-/resolucao-cd/anpd-n-4-de-24-de-fevereiro-de-2023-466146077)).

- Somam-se os ramos afetados, inclusive quando o dado alimenta outros ramos do grupo (§ 2º).
- Sem informação do ramo, vale o faturamento do grupo no Brasil (§ 1º, IV, c).

**A classificação** (art. 8º) [Fato] ([LegisWeb](https://www.legisweb.com.br/legislacao/?id=442688)):

- **Leve:** nem média nem grave.
- **Média:** afeta significativamente interesses ou direitos fundamentais.
- **Grave:** média mais um de sete fatores (larga escala, vantagem econômica, risco à vida, dado sensível ou de criança, adolescente ou idoso, tratamento sem base legal, efeito discriminatório, prática irregular sistemática), ou obstrução da fiscalização.

**As alíquotas, o grau do dano e as faixas fixas** [Fato]:

| Classificação | Alíquota-base sobre o faturamento | Sem faturamento (faixa fixa) | Mínimo (com faturamento) |
|---|---|---|---|
| Leve | 0,08% a 0,15% | R$ 1.500 a R$ 3.500 | R$ 3.000 |
| Média | 0,13% a 0,50% | R$ 3.000 a R$ 7.000 | R$ 6.000 |
| Grave | 0,45% a 1,50% | R$ 6.750 a R$ 15.750 | R$ 12.000 |

- **O grau do dano**, de 0 a 3 [Fato]:
  - 0: nenhum dano, ou dano insignificante;
  - 1: dano limitado e de fácil reversão;
  - 2: impacto material ou moral significativo;
  - 3: dano irreversível ou de difícil reversão.
- **A posição dentro da faixa** depende do grau do dano. A fórmula do Apêndice I está **em imagem** no Diário Oficial e não foi conferida [lacuna]. Uma interpolação linear entre a alíquota mínima e a máxima (grau 0 = mínima, grau 3 = máxima) é a leitura mais provável [Inferência, a conferir antes de ir à tela].
- **O teto** é 2% do faturamento no Brasil ou R$ 50 milhões por infração, o que for menor. Se a vantagem auferida é mensurável, a multa é de pelo menos o dobro dela [Fato] ([LegisWeb](https://www.legisweb.com.br/legislacao/?id=442688); art. 52, II, [Planalto](https://www.planalto.gov.br/ccivil_03/_ato2015-2018/2018/lei/l13709.htm)).
- **Agravantes** (art. 12) [Fato]:
  - reincidência específica: +10% por caso, até 40%;
  - reincidência genérica: +5% por caso, até 20%;
  - medida de orientação descumprida: +20% por caso, até 80%;
  - medida corretiva descumprida: +30% por caso, até 90%.
- **Atenuantes** (art. 13) [Fato] ([LegisWeb](https://www.legisweb.com.br/legislacao/?id=442688)):
  - cessação da infração: 75%, 50% ou 30%, conforme a fase;
  - **20%** por "implementação de política de boas práticas e de governança ou de adoção reiterada e demonstrada de mecanismos e procedimentos internos capazes de minimizar os danos aos titulares", até a decisão de primeira instância (art. 13, II) [Fato, lido no texto do DOU];
  - mitigação dos efeitos: 20% ou 10%, conforme a fase;
  - cooperação ou boa-fé: 5%.
- **O que é política de boas práticas e governança** (art. 2º, VI): normas e processos internos "estabelecidos e implementados" pelo agente, pelas regras de boas práticas do art. 50, caput e § 1º, ou pelo programa de governança do art. 50, § 2º [Fato, lido no texto do DOU] ([DOU](https://www.in.gov.br/en/web/dou/-/resolucao-cd/anpd-n-4-de-24-de-fevereiro-de-2023-466146077)).
- **A ANPD pode afastar a dosimetria** quando ela ferir a proporcionalidade (art. 27) [Fato] (mesma fonte). Por isso, o simulador mostra sempre uma **faixa**, nunca um número.
- **A norma está em revisão.** Há um relatório de análise de impacto regulatório para rever a Res. 4/2023, na agenda 2025-2026 [Fato, trecho de busca] ([AIR](https://www.gov.br/anpd/pt-br/assuntos/regulacao/agenda-regulatoria-1/relatorio-de-analise-de-impacto-regulatorio-d-2_hugo-jordane-lucena.pdf/@@display-file/file)).

**Exemplo de faixa** [Inferência, só aritmética]:

| Passo | Valor |
|---|---|
| Faturamento do ramo, já sem tributos | R$ 1 bilhão |
| Classificação | média |
| `Vbase` | de R$ 1,3 milhão (0,13%) a R$ 5,0 milhões (0,50%) |
| Com o atenuante de 20% | de R$ 1,04 milhão a R$ 4,0 milhões |
| Teto | R$ 20 milhões (2%) |

### 1.7 A transferência internacional (Res. CD/ANPD 19/2024) e o titular

- **Os mecanismos** (art. 9º) [Fato] ([Res. 19/2024 no DOU](https://www.in.gov.br/en/web/dou/-/resolucao-cd/anpd-n-19-de-23-de-agosto-de-2024-580095396), lido em cópia da Migalhas):
  - Toda transferência precisa de uma base legal dos arts. 7º ou 11 **e** de um mecanismo.
  - Os mecanismos são: decisão de adequação da ANPD; cláusulas-padrão, normas corporativas globais ou cláusulas específicas; ou as hipóteses do art. 33, II, "d", e III a IX, da LGPD.
  - A transferência se limita ao mínimo necessário.
- **As definições** (arts. 3º, 5º e 6º) [Fato]:
  - exportador é quem transfere;
  - importador é o agente no exterior que recebe;
  - a "coleta internacional", feita direto pelo agente no exterior, **não** é transferência.
- **As cláusulas-padrão** [Fato]:
  - valem só se adotadas "integral e sem alteração" (art. 16);
  - quem já usava cláusulas contratuais tinha até 12 meses da publicação para incorporá-las, ou seja, até agosto de 2025, prazo já vencido.
- **A transparência obrigatória** (art. 17) [Fato]:
  - a íntegra das cláusulas vai ao titular que pedir, em 15 dias;
  - o controlador **publica na internet**, em português simples: a forma, a duração e a finalidade da transferência, o país de destino, a identificação do controlador, o uso compartilhado, as responsabilidades e medidas de segurança, e os direitos do titular, com o canal (§ 2º);
  - o texto pode ficar em página própria ou destacado na política de privacidade (§ 3º).
- **O pedido do titular** [Fato] ([Planalto](https://www.planalto.gov.br/ccivil_03/_ato2015-2018/2018/lei/l13709.htm)):
  - o acesso é imediato em formato simplificado, ou por declaração clara e completa "no prazo de até 15 (quinze) dias, contado da data do requerimento do titular" (art. 19, II);
  - os dados devem ficar em formato que favoreça o acesso (§ 1º);
  - o atendimento é sem custo (art. 18, § 5º);
  - os demais direitos do art. 18 seguem "prazos e termos previstos em regulamento", que ainda não existe: o balanço da agenda regulatória diz que os arts. 9º, 18, 19 e 20 "demandam regulamentação" [Fato, trecho de busca] ([balanço](https://www.gov.br/anpd/pt-br/assuntos/regulacao/agenda-regulatoria-1/agenda-regulatoria-2025-2026/balanco-agenda-regulatoria-2025-2026-01-2026.pdf/@@display-file/file)).
  - **Para o produto:** o relógio de 15 dias é **fato** para o acesso completo. Para correção, eliminação e oposição, é uma **interpretação** prudente, e a tela diz isso [Inferência].

### Lacunas da seção 1

- A fórmula exata da alíquota-base pelo grau do dano (Apêndice I, em imagem).
- Os nomes exatos das colunas da planilha de registro simplificado.
- Se o formulário web do SEI tem campos diferentes do `.docx` complementar. A página diz só que o formulário preliminar ou completo fica no SEI.
- O estado atual das decisões de adequação da ANPD, por exemplo União Europeia e Brasil: não verificado nesta rodada.

## 2. As peças standard da SAP e o comportamento real

### 2.1 Information Retrieval Framework (IRF): o relatório do titular

**O que é.** O IRF é o componente do ABAP que busca os dados pessoais de um titular e os devolve organizados por finalidade [Fato] ([SAP Help](https://help.sap.com/docs/SAP_S4HANA_ON-PREMISE/05a5505cc81943fb9d01e84cb2e135ef/8420ed4a3fe44394b3aaa33c0e97ef02.html)).

**Como sai o relatório** [Fato] ([SAP Help, ABAP Platform](https://help.sap.com/docs/ABAP_PLATFORM_NEW/1b0aa06133bd47ce8843635a99ee8ef5/b7ce5c62b41947adbf034900bd7eb084.html)):

- `DTINF_START_COLL` dispara a coleta.
- O job `DTINF_COLLECTION_MONITOR` executa.
- `DTINF_PROC_COLL` mostra e baixa o resultado.
- O log fica na SLG1, objeto DTINF.
- A nota composta é a 2646204, componente CA-DPP.

**Os pré-requisitos** [Fato] (mesma fonte):

- **Business function `CA_DTINF_FW`**: um interruptor de funcionalidade do SAP.
- **O estado do sistema na `DTINF_SYSTEM_STATE`**: o padrão é "Disallow Usage", e o IRF não roda até alguém liberar.
  - No S/4 da RIEVO, a tabela `DTINF_SYS_STATE` está vazia, ou seja, o IRF nunca foi liberado [Fato, lido, evi_0f09e622].
  - Ler essa tabela é a primeira célula da coluna "titular" na matriz [Inferência].
- **Os serviços OData, o job e os purposes.**

**O modelo de dados nasce dos objetos ILM.**

- `DTINF_ADJUST_MODEL` gera o modelo a partir das tabelas do objeto de arquivamento, das classes, das check tables e da BAdI "Tables Used by an ILM Object" [Fato] (SAP Help, mesmo deliverable).
- Os purposes ficam na `DTINF_MAINTAIN_PURP`, com filtros por empresa ou controlador, e os filtros também limitam a autorização [Fato].
- **Tabela Z** só entra por um *data collector*: uma classe que implementa `IF_DTINF_COLLECTOR`, método `RETRIEVE_DATA`, registrada e ligada a um purpose [Fato].
- **Para o produto:** o Escudo pode registrar um coletor próprio. Assim, o relatório standard do IRF passa a trazer "o que as IAs leram desta pessoa", sem tela paralela [Inferência].

**A busca parte de** número de BP, de cliente, de fornecedor, nome de usuário ou número pessoal. O parâmetro SEARCH permite outra tabela inicial [Fato].

- **Não há busca nativa por CPF** [Inferência].
- O produto resolve o CPF para o BP antes de chamar o IRF, pela identificação fiscal do BP (`DFKKBPTAXNUM`) ou pelo `STCD1`/`STCD2` de `KNA1` e `LFA1` [Inferência: os tipos fiscais BR1/BR2 e qual `STCD` guarda o CPF não foram conferidos].

**Os limites** [Fato] (SAP Help, mesmo deliverable):

- **Dado arquivado** só entra se ligado no perfil, com infoestrutura de arquivo.
- **Anexos** são opcionais.
- **Desempenho:** a coleta por BP foi pensada para pessoa física. Com BP organização, "heavy performance issues, or even lead to a program termination". As mitigações são a profundidade máxima e a lista de exclusão de tabelas.
- **Saída:** um ZIP com um arquivo por purpose, com mascaramento possível e edição manual registrada. A SAP exige revisão humana antes de entregar ao titular.
- **Autorização:** `S_INF_DPO`, com os purposes no campo de autorização.
- **Se o IRF traz dado bloqueado** não foi encontrado na documentação [lacuna].

### 2.2 ILM: fim de finalidade, bloqueio, destruição e retenção

- **As business functions** [Fato] ([SAP Help](https://help.sap.com/docs/SAP_S4HANA_ON-PREMISE/05a5505cc81943fb9d01e84cb2e135ef/1a63b699f6e3419d8c10c7e66432e140.html)):
  - `ILM`;
  - `ILM_BLOCKING`;
  - `BUPA_ILM_BF` (BP);
  - `ERP_CVP_ILM_1` (cliente e fornecedor).
- **O fim de finalidade (EoP)** [Fato] ([SAP Help](https://help.sap.com/docs/SAP_S4HANA_ON-PREMISE/05a5505cc81943fb9d01e84cb2e135ef/32b45853b2dc7425e10000000a44176d.html); Security Guide do S/4HANA 2025, lido em PDF pelo pesquisador):
  - `BUPA_PRE_EOP` bloqueia o BP, e o cliente e o fornecedor ligados precisam estar bloqueados antes;
  - `CVP_PRE_EOP` bloqueia cliente e fornecedor;
  - `CVP_UNBLOCK_MD` desbloqueia;
  - os logs ficam na SLG1 (`BUPA_EOP`) e no `CVP_DISPLAY_LOG`;
  - a verificação usa a última alteração (BUT000, KNA1, LFA1 ou change documents);
  - a data de início da retenção (SoRT) é gravada por aplicação.
- **O que o usuário vê depois do bloqueio** [Fato] ([SAP Help](https://help.sap.com/docs/SAP_S4HANA_ON-PREMISE/05a5505cc81943fb9d01e84cb2e135ef/2025fa8319264580ba212884330c7014.html)):
  - O dado bloqueado não aparece nem na busca do usuário de negócio, e não se altera.
  - Só quem tem autorização extra vê; para o BP, é a `B_BUP_PCPT` atividade 03.
  - A `SDMSK` mascara o dado bloqueado na dynpro a partir das configurações do RAL.
- **Retenção e destruição** [Fato] (Security Guide 2025; [ILM Solution in Detail](https://help.sap.com/doc/cdeddf4233124faab0dcdb68f2e7d79d/7.0/en-US/SAP_ILM_Solution_in_DetailE.PDF)):
  - as políticas ficam na `IRMPOL`, por audit area na `ILMARA` (`BUPA_DP` para o EoP), e as audit areas vêm sem objetos;
  - a destruição roda pela `ILM_DESTRUCTION`;
  - "Residence and retention periods are defined in the customer system".
- **Conteúdo de prazos para o Brasil:** a SAP **não entrega** [Fato quanto à ausência no Security Guide 2025]. O cliente define os prazos (fiscais, trabalhistas, consumidor) [Inferência].
  - O Escudo **não deve** inventar prazos legais. Ele mostra o que está configurado e o que falta, e o prazo é preenchido pelo jurídico do cliente [Inferência].
- **Licenciamento do ILM:** não encontrado [lacuna]. Isso decide se a coluna "eliminação" lê ILM ou só a ausência dele.

### 2.3 Read Access Logging (RAL): o registro de leitura

- **Vem desligado.** "By default, Read Access Logging is disabled" [Fato] ([SAP Help](https://help.sap.com/docs/ABAP_PLATFORM_NEW/025d1fb2f02c42c097f04f45df09106a/f0641c416766426e9d586169dd2c92c8.html)).
  - Liga-se por mandante na `SRALMANAGER`, em Administration > Enabling in Client.
  - Dá para ter configurações com o RAL desligado.
- **Os canais** [Fato] ([SAP Help, canais](https://help.sap.com/docs/ABAP_PLATFORM_NEW/025d1fb2f02c42c097f04f45df09106a/5469bbeab2e94c93b9031584711d989d.html); [tabela de canais](https://help.sap.com/docs/ABAP_PLATFORM_NEW/025d1fb2f02c42c097f04f45df09106a/11c08dd391174010826967f5f3babae7.html)):
  - RFC (s, a, t, q, bgRFC), Dynpro, Web Dynpro, Web services, ALE/IDoc, BW, KPro, formulários e **Gateway OData V2 e V4**;
  - **o RFC exige o parâmetro `sec/ral_enabled_for_rfc`**.
- **SELECT direto não é registrado.**
  - O RAL age só no canal: no RFC, registra quando o dado sai [Fato].
  - Um SELECT de uma classe Z que não sai por um canal não é registrado [Inferência].
  - O Security Guide lembra que APIs e extensões de cliente ficam fora da configuração de exemplo [Fato, Security Guide 2025].
  - **Para o produto:** a porta da IA (OData ou RFC) só é coberta pelo RAL se houver configuração para o serviço ou para o módulo de função da porta, e o RFC só com o parâmetro ligado [Inferência]. Por isso a `ZAIG_CHAMADA` é o registro que vale para a IA, e o RAL é o registro que vale para a pessoa no GUI e no Fiori.
- **A configuração** [Fato] (SAP Help, mesmo deliverable):
  - purposes, log domains e gravações para Dynpro;
  - campos "com valor" ou "sem valor", condições e lista de exclusão de usuários;
  - o log arquiva pelo objeto `SRAL`;
  - ver o log e mudar a configuração entram no Security Audit Log.
  - Os log domains entregues incluem BP, CUSTOMER, VENDOR, SSN, BANK e HEALTH.
- **Brasil:** as configurações por país do Security Guide cobrem China, Itália, Holanda, Noruega, Romênia, Tailândia e Arábia Saudita. **Não há configuração para o Brasil** [Fato, Security Guide 2025].
  - Para o BP, a API `API_BUSINESS_PARTNER` registra a identificação (número e tipo) [Fato].
  - Para `KNA1-STCD1/STCD2`, `LFA1-STCD*`, `BUT0ID` e `DFKKBPTAXNUM` em dynpro, não há configuração entregue. O Basis grava a transação e cria a configuração [Inferência].
- **Desempenho:** "depende do volume registrado e da complexidade das condições", sem número publicado [Fato] (SAP Help, canais).
- **No S/4 da RIEVO** [Fato, lido, evi_09a79eca e evi_5d9dbb36]:
  - a `SRAL_CONFIG` tem configuração só no mandante 250: 10 ativas (5 OData e 5 WebClient) e 109 inativas (OData, WebClient, IDoc e BW);
  - os mandantes 300 e 500 não têm nenhuma configuração;
  - a `SRAL_PARAMS` tem o parâmetro `CLI_SWITCH` do mandante 250 com valor vazio, o que indica o RAL desligado [Inferência a confirmar na SRALMANAGER].
  - É exatamente a célula "RAL ligado e cobrindo o quê?" da matriz, lida sem tela.

### 2.4 Security Audit Log (SAL)

- **Ligado por padrão só em sistema novo:** "Security audit logging is activated by default for new systems". Em sistemas antigos, a SAP recomenda ligar ao menos os eventos padrão (nota 2926224) [Fato, Security Guide 2025].
- **O que registra** [Fato] ([SAP Help](https://help.sap.com/docs/ABAP_PLATFORM_NEW/025d1fb2f02c42c097f04f45df09106a/4d41bec4aa601c86e10000000a42189b.html)):
  - logons dialog e RFC;
  - chamadas RFC a módulos de função;
  - início de transação e de report;
  - downloads e mudança de configuração.
  - **Não registra o conteúdo do dado.**
- **Configuração:** pela `SM19` ou pela `RSAU_CONFIG`. O próprio log contém dado pessoal [Fato] (mesma fonte).
- **Para o formulário da ANPD:** o SAL e o RAL ligados na data do incidente sustentam a marca "Registros de acesso (logs)" do bloco de medidas [Inferência].

### 2.5 UI Data Protection Masking e Logging

- **São add-ons à parte, com licença própria.** A página do Logging diz "SAP S/4HANA requires separate licenses" [Fato] ([Masking](https://help.sap.com/docs/UI_DATA_PROTECTION_MASKING_FOR_S4HANA); [Logging](https://help.sap.com/docs/UI_DATA_PROTECTION_LOGGING_FOR_S4HANA)).
- **O Masking** mascara por elemento de dados em qualquer UI, bloqueia linhas e apps e tem revelação sob demanda com justificativa [Fato] ([feature scope](https://help.sap.com/doc/7cb9ba3338714d1493e0da846c69ee47/2011.08/en-US/loio58395034eab14126940c6cf801109fa2.pdf)).
- **O Logging** registra o que o usuário vê e digita em SAP GUI, Web Dynpro, Fiori e WebClient, com logging condicional e pseudonimização do usuário [Fato] ([feature scope](https://help.sap.com/doc/490e32380e38467c859cbc2735b620c1/2011.08/en-US/loio1201b0934caf4c07bf7299a62a9d60dc.pdf)).
- **Para o produto:** o Escudo detecta se estão instalados (componentes `UIDP`/`UIMUI5`) e os conta como medida. Não depende deles [Inferência].
- A relação com o GRC 2026 não foi encontrada [lacuna].

### 2.6 SAP Data Privacy Integration (DPI, no BTP)

- **O que é:** um serviço SaaS do BTP para relatório do titular, correção, exportação, deleção e orquestração da retenção. Há uma linha "NextGen" com Data Retention Management [Fato] ([SAP Help](https://help.sap.com/docs/data-privacy-integration/development/data-privacy-integration)).
- **Como se liga:** aplicações fora do BTP entram por Destination [Fato] (mesma fonte).
- **S/4 on-premise ligado ao DPI:** nenhum cenário documentado encontrado [lacuna].
- **Para o produto:** o DPI não muda o desenho. O Escudo roda no S/4, e o IRF é o caminho on-premise [Inferência].

### 2.7 Dados de teste: embaralhar na cópia

- **SAP TDMS:** a documentação pública ainda é a do TDMS 4.0 SP14, com um guia "How To Scramble Data" [Fato] ([SAP Help](https://help.sap.com/docs/SAP_TEST_DATA_MIGRATION_SERVER)). O sucessor para o S/4 não foi encontrado [lacuna].
- **EPI-USE Labs Data Secure** [Fonte de fornecedor] ([EPI-USE](https://www.epiuselabs.com/data-secure)):
  - regras prontas para mais de 1.300 campos SAP;
  - embaralhamento consistente entre sistemas, durante a cópia;
  - "Works with RISE".
- **Libelle DataMasking** [Fonte de fornecedor] ([Libelle](https://www.libelle.com/products/datamasking/)):
  - modelos SAP e mais de 40 algoritmos;
  - "até 200 mil registros por segundo";
  - confere que o alvo não é produção.
- **Delphix (Perforce)** promete "scramble 100% of SAP data" e cópias virtuais [Fonte de fornecedor] ([Perforce](https://www.perforce.com/solutions/sap)).
- **Natuvion DCS Test** diz transferir e anonimizar dados mestres e transacionais [Fonte de fornecedor] ([Natuvion](https://www.natuvion.com/products/data-conversion-suite/dcs-test/)).
- **O vão:** todos agem **na hora da cópia**. Nenhum diz verificar depois se o QAS continua sem dado real, por exemplo depois de uma cópia de mandante feita por fora da ferramenta. Essa verificação contínua é o espaço do Escudo [Inferência].

### Lacunas da seção 2

- Experiências de fórum com IRF, ILM e RAL.
- Se o IRF traz dado bloqueado.
- Os formatos do download do IRF.
- O licenciamento do ILM.
- O sucessor do TDMS.
- O DPI com S/4 on-premise.

## 3. Achar dado real no QAS

### 3.1 O rastro da cópia

**A cópia de mandante nova grava um cabeçalho por execução na `CCCFLOWV2`** [Fato, lido no S/4 da RIEVO, evi_57d872c8]:

- `TIMESTAMP`, `COPY_MODE_DB` (LOCAL ou remota);
- `CLIENT` (destino), `SOURCE_CLIENT`;
- **`SOURCE_RFC_SYSTEM_ID`** e `SOURCE_RFC_DESTINATION` (o sistema de origem na cópia remota);
- `TARGET_SYSTEM_ID`, `PROFILE_NAME` (por exemplo `SAP_ALL`, que leva dado mestre e transacional, ou `SAP_UCUS`, só customizing de usuário);
- `TEST_MODE`, `STATUS_PROCESSING`, `CREATED_BY`, `CREATED_ON`.

Na RIEVO há 8 linhas, de 07/12/2022 a 05/06/2026:

- todas locais;
- mandantes de origem 000, 250, 300 e 500;
- três canceladas ("At least one table failed in SELTAB_SPLITTER");
- nenhuma vinda de outro sistema.

**Para o produto:** uma linha com `SOURCE_RFC_SYSTEM_ID` igual ao SID da produção e perfil que leva dados de aplicação (`SAP_ALL`, `SAP_APPL`) é o sinal mais forte de "o QAS recebeu a produção" [Inferência].

**As outras tabelas** [Fato, lido, evi_0f244d69 e evi_0584dfdd]:

- `CCCFLOW` (a cópia antiga), `CCCEXIT` e `CCCINFO` existem.
- A família da conversão de sistema lógico (BDLS) existe: `BDLSHDR`, `BDLSLOG`, `BDLSPOS`, `BDLSTATUS`, `BDLSESSIONHEAD`.
  - A `BDLSHDR` tem `LOGSYS_OLD`, `LOGSYS_NEW`, `PROGRAMM`, `USERNAME` e `CDATE`.
  - Na RIEVO, a `BDLSHDR` está vazia.
  - **Uma BDLS de `PRDCLNTxxx` para `QASCLNTxxx` é a marca típica de uma cópia de sistema da produção** [Inferência: é o pós-processamento usual da cópia homogênea, sem fonte lida nesta rodada].
- **A `T000`** [Fato, lido, evi_f5d2c4bf]:
  - tem `CCCATEGORY` (papel do mandante), `CCCORACTIV`, `CCCOPYLOCK`, `LOGSYS` e `CHANGEDATE`;
  - `CHANGEDATE` é só a última alteração da linha, não prova cópia [Inferência];
  - na RIEVO, o mandante 600 se chama "Cópia Rocket" e não tem sistema lógico [Fato, lido].
- **Cópia de sistema inteira** (restore do banco da produção):
  - não deixa linha na `CCCFLOWV2` do alvo, porque o banco inteiro é substituído [Inferência];
  - os sinais seriam a BDLS posterior, o `T000-LOGSYS` trocado, e o histórico de jobs e de usuários com datas da produção;
  - **Não confirmado por fonte.** Vale uma rodada de pesquisa sobre o que o SAP LaMa e o pós-processamento (SE06, "Database copy or migration") deixam gravado.
- **Autorização:** o perfil CONSULTA da Central de Agentes **não** lê `CCCFLOW`, `CCCEXIT` e `BDLSS` [Fato, recusa registrada pelo pesquisador]. O usuário técnico do Escudo precisa de leitura dessas tabelas técnicas, o que entra no papel do produto [Inferência].

### 3.2 O dígito do CPF e do CNPJ

- **CPF:**
  - DV1: pesos 10 a 2 sobre os 9 primeiros dígitos, resto da divisão por 11; resto 0 ou 1 dá 0, senão 11 − resto;
  - DV2: pesos 10 a 3 sobre os dígitos 2 a 9, mais 2 × DV1, mesma regra;
  - o **9º dígito** é a região fiscal da inscrição (8 = SP, 7 = RJ e ES, 6 = MG, 0 = RS);
  - [Fórum] ([Wikipédia](https://pt.wikipedia.org/wiki/Cadastro_de_Pessoas_F%C3%ADsicas)); o algoritmo é público, mas não achei texto da Receita nesta rodada.
  - Sequências repetidas (000.000.000-00 a 999.999.999-99) passam no cálculo e são rejeitadas à parte [Inferência].
- **CNPJ alfanumérico** [Fato] ([perguntas e respostas da RFB](https://www.gov.br/receitafederal/pt-br/centrais-de-conteudo/publicacoes/perguntas-e-respostas/cnpj/cnpj-alfanumerico.pdf); [página da RFB](https://www.gov.br/receitafederal/pt-br/acesso-a-informacao/acoes-e-programas/programas-e-atividades/cnpj-alfanumerico)):
  - as 12 primeiras posições aceitam 0-9 e A-Z, e cada caractere vale o código ASCII − 48;
  - DV1 com pesos 5,4,3,2,9,8,7,6,5,4,3,2 e DV2 com 6,5,4,3,2,9,8,7,6,5,4,3,2, os dois numéricos;
  - norma: IN RFB 2.229/2024, com o primeiro CNPJ alfanumérico previsto para julho de 2026;
  - os CNPJs atuais não mudam.
  - **O validador do produto já nasce alfanumérico** [Inferência].
- **No SAP:**
  - Existem `CONVERSION_EXIT_CPF_INPUT/OUTPUT` e `CONVERSION_EXIT_CNPJ_INPUT/OUTPUT` (grupos de funções do documento eletrônico) e `J_1BNFE_GET_CUSTOMER_FROM_CNPJ` [Fato, lido na TFDIR, evi_7e42b04c].
  - Nenhum módulo com "CPF" ou "CNPJ" no nome valida o dígito [Fato quanto à busca por nome].
  - O Escudo implementa o próprio cálculo, que é simples [Inferência].
- **O que o dígito prova, e o que não prova** [Inferência]:
  - Um número de 11 dígitos ao acaso passa nos dois DVs em cerca de 1 vez em 100. Uma taxa alta de CPFs válidos indica dado real **ou** gerado por um gerador de CPF válido, que é comum e gratuito.
  - Se o SAP do cliente valida o número fiscal na entrada, até o dado de teste digitado à mão tem dígito válido.
  - **O dígito é condição necessária, não suficiente.** A tela nunca diz "real" só por ele.
- **Sinais estatísticos que um gerador não imita bem** [Inferência, a testar no S/4 da RIEVO]:
  - A **distribuição do 9º dígito** segue a geografia dos clientes do cliente: numa varejista de São Paulo, o "8" domina. Um gerador costuma sortear a região de forma uniforme.
  - **O CPF cruzado com o endereço do BP:** a região fiscal bate com a UF do endereço.
  - **O e-mail e o telefone com formato e domínio reais:** DDD válido, domínios de provedor.
  - **A coincidência com a produção** (3.3), o único sinal que é prova.

### 3.3 Comparar PRD com QAS sem mover o dado

- **O problema do hash simples:**
  - o CPF tem 10⁹ bases, porque os DVs saem delas;
  - o SHA-256 de todas as bases se calcula em pouco tempo numa GPU, então mandar o hash puro equivale a mandar o CPF [Inferência];
  - o EDPB diz o mesmo: um SHA-256 simples se quebra aplicando-o a valores conhecidos, e a transformação precisa de um segredo de entropia suficiente (MAC/HMAC ou cifra) (§ 88, § 89 e nota 23) [Fato] ([EDPB Guidelines 01/2025](https://www.edpb.europa.eu/system/files/2025-01/edpb_guidelines_202501_pseudonymisation_en.pdf), versão de consulta pública, sem confirmação da versão final).
- **As peças ABAP existem:** `CL_ABAP_HMAC` e `CL_ABAP_MESSAGE_DIGEST` [Fato, lido na SEOCLASS, evi_16fc3b47].
- **O fluxo proposto** [Inferência]:
  1. O DPO dispara a comparação no Escudo, no sistema central, e registra o motivo. A comparação é, ela mesma, um tratamento de dado pessoal.
  2. A PRD gera uma **chave efêmera** só para esta rodada.
  3. A PRD chama, por RFC com SNC (a criptografia do RFC), o módulo `ZAIG_LG_HMAC_RFC` do QAS, passando a chave. O QAS calcula o HMAC-SHA256 de uma **amostra** de CPFs normalizados (por exemplo, 2.000 ao acaso de `KNA1`, `LFA1` e `DFKKBPTAXNUM`) e devolve só os HMACs.
  4. A PRD calcula o HMAC dos seus CPFs com a mesma chave, em memória, num job de fundo, e conta as coincidências.
  5. A chave é destruída, e os HMACs não são gravados. Fica só o resultado: "1.874 de 2.000 coincidem (93,7%)", a data e quem pediu.
- **Por que nessa direção** [Inferência]:
  - **Nada da produção sai da produção:** só a chave, que morre na rodada.
  - O que sai do QAS são pseudônimos de dados que, se forem reais, a produção já tem. Se forem fictícios, não valem nada.
  - A direção inversa mandaria os pseudônimos da produção para um sistema menos protegido.
- **Desempenho** [Inferência]:
  - Calcular o HMAC de alguns milhões de CPFs na PRD é trabalho de job de fundo, não de tela. A medida tem de ser feita no S/4 da RIEVO antes de prometer.
  - O RFC leva 2.000 hashes de 64 caracteres sem esforço.
  - A `RFC_READ_TABLE` não serve, porque leria o dado em claro.
- **Alternativas mais fortes:** interseção privada de conjuntos (PSI) ou filtro de Bloom com HMAC. São mais complexas e não trazem ganho relevante quando os dois lados são do mesmo controlador [Inferência].
- **A visão jurídica:**
  - **LGPD:** dado anonimizado não é dado pessoal, salvo se a anonimização puder ser revertida com esforço razoável (art. 12) [Fato] ([Planalto](https://www.planalto.gov.br/ccivil_03/_ato2015-2018/2018/lei/l13709.htm)). A definição de pseudonimização do art. 13, § 4º, é "para os efeitos deste artigo", ou seja, os estudos em saúde pública. Usá-la fora dali é analogia [Inferência].
  - **O guia de anonimização e pseudonimização da ANPD** não foi encontrado [lacuna].
  - **EDPB:** dado pseudonimizado continua sendo dado pessoal [Fato] (Guidelines 01/2025, sumário).
  - **TJUE, C-413/23 P (EDPS v SRB, 04/09/2025):** o dado pseudonimizado pode não ser pessoal **para quem o recebe** sem meios razoáveis de reidentificar, mas é pessoal para quem tem esses meios [Fato] ([EUR-Lex](https://eur-lex.europa.eu/legal-content/EN/TXT/?uri=CELEX:62023CJ0413)). Aqui, o controlador tem a chave e o dado, logo os HMACs são dado pessoal para ele [Inferência].
  - **Conclusão para a tela:** "a comparação trata dado pseudonimizado, que é dado pessoal; nada é gravado além da contagem". E o resultado do QAS nunca diz "anonimizado" sem prova, como o catálogo já decidiu [Interpretação].

### 3.4 O que a ISO pede

- **ISO/IEC 27001:2022, controle A.8.33 (informação de teste)** [Fonte de fornecedor] ([ISMS.online](https://www.isms.online/iso-27001/annex-a/8-33-test-information-2022/)):
  - proteger a informação de teste;
  - evitar dado pessoal em DEV e QAS;
  - exigir autorização para copiar dado de produção;
  - aplicar o mesmo controle de acesso da produção;
  - registrar a cópia e o uso;
  - mascarar o que for sensível;
  - apagar ao fim do teste.
- **A ligação com a LGPD:** a lente ISO A.8.33 fica ao lado da lente LGPD no QAS. Na LGPD, dado real no QAS bate no princípio da necessidade (art. 6º, III) e na segurança (art. 46). Esse enquadramento é **interpretação**, sem decisão da ANPD [Interpretação].
- Dados sobre vazamentos fora da produção não foram reconferidos nesta rodada. O catálogo cita a Perforce [lacuna].

## 4. Como o mercado faz, e como liga ao SAP

| Fornecedor | Titular (DSAR) | Incidente | Registro | RIPD/DPIA | Como liga ao SAP |
|---|---|---|---|---|---|
| OneTrust | Entrada, verificação de identidade, busca, deleção com retenção legal, tarja, portal de resposta; "reduce their cost to fulfill by up to 99%" [Fonte de fornecedor] ([OneTrust](https://www.onetrust.com/products/privacy-rights-automation/)) | Orientação de notificação por jurisdição [Fonte de fornecedor] ([OneTrust](https://www.onetrust.com/products/incident-management/)); modelo da ANPD não confirmado | Data Mapping Automation, inventário "evergreen" | Assessment Automation | Integração **SAP HANA** para DSAR, descoberta e mapeamento, sem método técnico publicado [Fonte de fornecedor] ([OneTrust](https://www.onetrust.com/integrations/sap-hana/)); não encontrei conector S/4 na camada de aplicação |
| Securiti | Não verificado | Modelos de avaliação, cruzamento com o dado sensível achado, pesquisa por jurisdição, modelos de notificação [Fonte de fornecedor] ([Securiti](https://securiti.ai/breach-management/)) | Não verificado | Não verificado | Conector SAP não verificado |
| BigID | Não verificado | Não verificado | Mapeamento | Não verificado | "SAP Data Mapping and Protection by BigID", via SAP Data Intelligence, sem método publicado [Fonte de fornecedor] ([BigID](https://bigid.com/blog/bigid-sap/)) |
| Microsoft Purview | eDiscovery só para M365 [Fato] ([Microsoft Learn](https://learn.microsoft.com/en-us/purview/edisc)) | Não é o foco | Inventário técnico | Não | Só **metadados** do S/4 e do ECC, por RFC com SAP JCo, servidor à parte com 128 GB recomendados e uma função `Z_MITI_DOWNLOAD` criada no SAP; os recursos de governança de dados estão em retirada, com manutenção até 12/11/2027 [Fato] ([Microsoft Learn](https://learn.microsoft.com/en-us/purview/register-scan-saps4hana-source)) |
| Privacy Tools | Gestão de pedidos e portal | Gestão de incidentes | Data Mapping, com descoberta on-premise | Não citado | Nenhuma menção a SAP; "APIs (REST), scripts e conectores" [Fonte de fornecedor] ([Privacy Tools](https://www.privacytools.com.br/)) |
| DPOnet | Canal do titular | Gestão de incidentes | Registro gerado do mapeamento | RIPD e LIA | Nenhuma menção a SAP [Fonte de fornecedor] ([DPOnet](https://www.dponet.com.br/)) |
| SAP | Peças técnicas: IRF, ILM, DPI (seção 2) | Não | O SAP Privacy Governance existiu como serviço BTP; o estado atual não foi confirmado [lacuna] | Idem | Nativo |

- **O fluxo típico do pedido do titular** [Inferência, consolidada dos fornecedores]: entrada, verificação de identidade, tipo de direito, busca por sistema, retenção legal, revisão e tarja, resposta, evidência.
- **O fluxo típico do incidente** [Inferência]: entrada, triagem, avaliação por jurisdição, árvore de decisão, notificação por modelo, registro.
- **O registro das operações** nasce de duas formas [Inferência]:
  - por questionário, área a área (DPOnet, OneTrust clássico);
  - por descoberta automática (OneTrust Data Discovery, Privacy Tools Data Discovery).
- **A conclusão:**
  - Nenhum desses produtos entra no SAP pela camada de aplicação, respeitando a autorização ABAP e o objeto de negócio (BP, cliente, empregado), nem usa o IRF e o ILM.
  - A OneTrust chega pelo banco, o Purview pelos metadados, e as brasileiras não chegam [Inferência].
  - **O Escudo não concorre com o portal do titular nem com o questionário de mapeamento.** Ele é a peça SAP que essas plataformas não têm, e pode alimentá-las [Inferência].

## 5. O desenho do Escudo

### 5.1 Os princípios

1. **Ler, não perguntar.** Cada célula nasce de uma leitura do SAP com data e evidência. O questionário só entra onde o SAP não sabe: base legal, porte e consequências.
2. **Separar o fato da interpretação.**
   - "O RAL está desligado no mandante 300" é fato.
   - "Isso fere o art. 46" é interpretação.
   - "O prazo é de 3 dias úteis" é fato (texto expresso).
   - A tela mostra os dois selos, e o DPO pode rebaixar ou confirmar com a justificativa dele.
3. **Preparar, nunca protocolar.** O produto não entra no SEI, não envia e-mail ao titular e não publica aviso. Ele monta, conta o prazo e guarda a prova.
4. **O produto também trata dado pessoal.** Ele aparece no próprio registro das operações, com finalidade, base legal e retenção. A primeira linha do registro que o Escudo gera é ele mesmo.
5. **Faixa, não número.** A exposição em reais é sempre uma faixa, com o aviso de que a ANPD pode afastar a dosimetria e de que a norma está em revisão.

### 5.2 Os objetos

Tudo no pacote ZAIG, com os nomes da convenção do produto. Os nomes são propostas [Inferência].

| Objeto | Para que serve | Reaproveita |
|---|---|---|
| `ZAIG_LG_FOTO` | O retrato de cada sistema, por leitura: mandantes e cópias (`CCCFLOWV2`, `T000`, `BDLSHDR`), RAL (`SRAL_CONFIG`, `SRAL_PARAMS`), SAL, IRF (`DTINF_SYS_STATE`), ILM (business functions, `IRMPOL`), add-ons UIDP; com data, sistema e evidência | O coletor do Raio-X e a evidência do Cofre |
| `ZAIG_LG_CELULA` | A célula da matriz: artigo × sistema, cor, frase de prova, selo (fato ou interpretação), quem confirmou, link para a foto | As regras L do catálogo único (`ZAIG_REGRA`) como verificação |
| `ZAIG_LG_QAS` | O resultado da checagem do QAS: cópia de origem, taxa de dígito válido, distribuição do 9º dígito, coincidência com a PRD (só a contagem), veredito (real, provável, pseudonimizado, sem sinal) | — |
| `ZAIG_CHAM_TIT` (novo no núcleo) | Os titulares lidos por chamada de IA: chamada, tipo de chave (BP, cliente, fornecedor, empregado), chave, categoria; sem CPF em claro | `ZAIG_CHAMADA` (hoje sem titular) |
| `ZAIG_LG_INCID` e `ZAIG_LG_INC_EV` | O incidente e a linha do tempo: detecção, ciência confirmada, avaliação do art. 5º, preliminar, complementar, comunicação aos titulares, declaração; os 12 itens do art. 6º e os campos do formulário | O caso do Raio-X, que vira incidente |
| `ZAIG_LG_TITPED` | O pedido do titular: tipo de direito, recebido em, identidade conferida por quem, chaves resolvidas, coleta do IRF, prazo, resposta | O IRF e o coletor do Escudo |
| `ZAIG_LG_DESTINO` | O destino de cada IA: fornecedor, país e região do modelo, mecanismo do art. 9º da Res. 19, data do contrato com as cláusulas-padrão, página do art. 17 publicada (sim/não) | O cadastro de IAs (`ZAIG_AGENTE`) |
| `ZAIG_LG_ROPA` e `ZAIG_LG_RIPD` | O rascunho do registro (8 campos) e do RIPD (itens da ANPD), por processo, com a origem de cada campo e a versão | `ZAIG_CATEG`, `ZAIG_CAT_CRIT` |
| `ZAIG_LG_SIMUL` | A simulação de exposição: entradas, faixa, data, quem simulou | — |
| Classes | `ZCL_AIG_LG_COLETOR` (por sistema), `ZCL_AIG_LG_QAS`, `ZCL_AIG_LG_HMAC`, `ZCL_AIG_LG_RELOGIO` (dias úteis pelo calendário de fábrica com os feriados do Brasil), `ZCL_AIG_LG_CIS` (ficha e `.docx`), `ZCL_AIG_LG_TITULAR`, `ZCL_AIG_LG_DOSIMETRIA`, `ZCL_AIG_LG_COLETOR_IRF` (implementa `IF_DTINF_COLLECTOR`) | — |
| Módulos RFC | `ZAIG_LG_COLETA_RFC` (o retrato de um sistema, chamado pelo central), `ZAIG_LG_HMAC_RFC` (a amostra com HMAC) | A lista de RFC liberada (UCON) |
| App Fiori | UI5 freestyle, com cartões e o assistente com o porquê de cada passo, no FLP do cliente | O padrão visual dos outros apps |

### 5.3 O que roda onde

- **Em cada sistema (DEV, QAS, PRD):**
  - o coletor `ZCL_AIG_LG_COLETOR` roda num job diário (`ZAIG_LG_FOTO_DIA`) e grava o retrato local;
  - ele só lê tabelas e não muda nada;
  - no QAS, o mesmo job calcula a taxa de dígito válido e a distribuição do 9º dígito, sem tirar nada do sistema.
- **No sistema central do produto:**
  - o job das 07:00 chama `ZAIG_LG_COLETA_RFC` nos outros sistemas e monta a matriz;
  - os relógios do incidente e do titular são recalculados a cada hora, e o aviso de prazo vai à Central de Ação;
  - o lugar do central é pergunta ao dono (seção 6).
- **Na porta da IA (núcleo):** cada chamada grava em `ZAIG_CHAM_TIT` as chaves dos titulares devolvidos. É o que permite "o que a IA leu desta pessoa" e "quantos titulares".
- **No IRF:**
  - o coletor `ZCL_AIG_LG_COLETOR_IRF`, registrado num purpose próprio, faz o relatório standard trazer as leituras das IAs;
  - o pedido do titular dispara o `DTINF_START_COLL` em fundo.
- **Fora do SAP:** nada. O peticionamento, o envio ao titular e a publicação da página do art. 17 são passos do cliente, e o Escudo registra a data em que foram feitos.

### 5.4 As telas e os fluxos, passo a passo

**Tela principal: "Estou dentro da LGPD?"**

1. **No topo:** o placar, o relógio dos incidentes abertos (dias úteis que restam dos 3, e dos 20 do complemento) e o relógio dos pedidos de titular (dias que restam dos 15).
2. **No centro, a matriz.**
   - **As linhas:**
     - art. 6º, III (necessidade: dado real fora da PRD);
     - art. 16 (eliminação: EoP e destruição rodando);
     - arts. 18 e 19 (titular: IRF liberado, pedidos no prazo);
     - art. 33 com a Res. 19 (destinos de IA com mecanismo);
     - art. 37 (registro em dia com o SAP);
     - art. 38 (RIPD dos tratamentos de alto risco);
     - art. 46 (RAL, SAL e masking ligados e cobrindo);
     - art. 48 com a Res. 15 (incidentes registrados e prazos cumpridos);
     - art. 50 (o programa de governança demonstrado).
   - **As colunas:** DEV, QAS e PRD.
   - **Cada célula:** a cor, uma frase de prova (por exemplo, "PRD 100: RAL desligado; 0 configurações ativas; lido em 25/11 07:00") e os dois selos.
3. **O clique na célula** abre a leitura, a data, a evidência, o texto da norma com o link e o botão "virar pendência", que manda à Central de Ação com o dono sugerido (Basis para o RAL, DPO para o registro).
4. **Embaixo, os cartões:** "O QAS tem gente de verdade?", "As proteções do SAP", "O que a IA leu", "Para onde vai o dado" e "Exposição".

**Fluxo "O QAS tem gente de verdade?"**

1. O cartão mostra, por sistema e mandante, a última cópia: origem, perfil, data e quem fez. Uma cópia vinda da PRD com perfil de aplicação acende o alerta.
2. Abaixo vêm a taxa de CPFs com dígito válido, a distribuição do 9º dígito contra a UF dos endereços e os sinais de e-mail e telefone.
3. O botão "Comparar com a produção" pede o motivo, explica que a comparação trata dado pseudonimizado e roda o fluxo da seção 3.3. O resultado é só a contagem.
4. **O veredito:**
   - "Real (coincide com a produção)";
   - "Provável real" (cópia da PRD e sinais fortes, sem comparação);
   - "Pseudonimizado, ainda dado pessoal" (embaralhado, mas com estrutura válida);
   - "Sem sinal de dado real".
   - Nunca "anonimizado".
5. **O cruzamento que só nós temos:** "neste QAS, 3 IAs leram 1.240 titulares desde a última cópia". Vem da `ZAIG_CHAM_TIT` filtrada pelo sistema.

**Fluxo "As proteções do SAP"**

- Um quadro por sistema mostra:
  - RAL: ligado no mandante, configurações ativas por canal, RFC liberado pelo parâmetro;
  - SAL: ligado, filtros;
  - IRF: liberado ou não;
  - ILM: business functions, políticas para BP, cliente e fornecedor, último EoP e última destruição;
  - os add-ons UIDP.
- **O destaque** é a diferença entre os sistemas: "ligado em QAS, desligado em PRD depois do transporte de 12/11".
- **A ligação com a IA:** "a porta da IA não tem configuração de RAL; o registro que vale é o do produto".

**Fluxo "O que a IA leu"**

- Por IA e por finalidade: titulares distintos, categorias e sistema, por período.
- O clique abre as chamadas.
- Para o DPO, os números vêm por categoria e contagem. A chave do titular só aparece no pedido do titular e no incidente, com autorização própria.

**Fluxo "Incidente com relógio"**

1. **A abertura:** pelo botão "Tratar como incidente" num caso do Raio-X, ou à mão (origem externa, por exemplo o operador ou a imprensa).
2. **A ciência:** o produto grava o carimbo da detecção e pede ao DPO para confirmar a data de ciência. O aviso de "possível incidente sem ciência confirmada" vai à Central de Ação e por e-mail ao encarregado. Enquanto ninguém confirma, a tela mostra o tempo desde a detecção [Inferência, sujeita à pergunta 2 da seção 6].
3. **A avaliação do art. 5º:** o produto marca os critérios que o SAP sabe (sensível, financeiro, autenticação, crianças e idosos pela data de nascimento, escala pela contagem). O DPO decide se o risco é relevante e justifica. Se não for, o incidente só entra no registro do art. 10, com o motivo.
4. **A ficha do formulário:** os 14 blocos na ordem do `.docx`, com cada campo marcado SAP, Produto ou DPO, e os anexos de representação que faltam. Se faltar campo, o tipo sugerido é "preliminar", e o relógio dos 20 dias úteis abre.
5. **O texto ao titular:** o rascunho com os 7 itens do art. 9º e o número de titulares com canal de contato. O envio é do cliente, e o produto registra a data e o canal. Daí nasce o lembrete da declaração do § 4º.
6. **Os marcos:** "protocolado no SEI em (data), processo nº (digitado)", "complemento em (data)", "declaração de comunicação em (data)".
7. **O fecho:** o pacote vai ao Cofre de Evidências e fica guardado 5 anos ou mais.

**Fluxo "Pedido do titular"**

1. **A entrada:** pelo canal do cliente, como portal, e-mail ou OneTrust. O DPO registra o pedido, o direito e a data. O relógio de 15 dias começa na data do requerimento.
2. **A identidade:** o DPO marca como conferiu. O produto nunca confere documento.
3. **A resolução:** o CPF vira BP, cliente, fornecedor ou empregado. Se der mais de uma chave, o DPO escolhe.
4. **A coleta:** o IRF roda em fundo com o purpose do cliente mais o purpose do Escudo, que traz o que as IAs leram dessa pessoa, quando e para quê.
5. **O bloqueado:** a tela diz se há dado bloqueado e se a coleta o trouxe. Enquanto a lacuna da seção 2.1 não fecha, isso é aviso, não promessa.
6. **A revisão:** a revisão humana é obrigatória pela SAP. O pacote ZIP é entregue pelo canal do cliente, e o produto registra a data.

**Fluxo "Para onde vai o dado"**

1. **O mapa:** cada IA ligada aparece com o fornecedor, o país e a região do modelo, o mecanismo do art. 9º e a data das cláusulas-padrão.
2. **O alerta:** acende quando houve dado pessoal na chamada, pela `ZAIG_CHAMADA` com categoria pessoal, e falta mecanismo, ou quando a página do art. 17, § 2º, não foi publicada.
3. **O volume que saiu, por destino:** titulares e categorias por mês.
4. **A IA que roda no Brasil** (região local) aparece em verde, sem transferência. A confirmação da região é do cliente.

**Fluxo "Registro e RIPD em rascunho"**

1. **O registro, por processo do SAP** (os processos derivados dos objetos ILM, dos purposes do IRF e das portas de IA). Cada campo do modelo simplificado tem uma origem:
   - **contato:** o cadastro do encarregado;
   - **categorias de titulares:** o papel do BP e o RH;
   - **categorias de dados:** a `ZAIG_CATEG`;
   - **medidas de segurança:** a foto do sistema;
   - **armazenamento:** as regras da `IRMPOL`, ou "não configurado";
   - **finalidade e base legal:** o DPO, porque a base legal nunca sai do SAP;
   - **compartilhamento:** os destinos RFC e HTTP (`RFCDES`), os parceiros de IDoc e os destinos de IA;
   - **observações:** o DPO.
2. **O RIPD**, para o processo marcado de alto risco pelo critério da Res. 2/2022. Qualquer uso de IA conta como "tecnologia emergente" [Interpretação], e a decisão só automatizada vem dos Guardrails. O rascunho segue os itens da ANPD, com os riscos sugeridos a partir dos achados do Raio-X.
3. **As versões:** cada mudança do SAP (uma IA nova, uma categoria nova lida) marca o registro como "desatualizado desde (data)".

**Fluxo "Exposição em reais"**

1. **As entradas:** o DPO ou o CFO digita o faturamento do ramo, porque o produto não lê a contabilidade. O produto sugere a classificação (leve, média ou grave) pelos critérios do art. 8º que o SAP sabe; o grau do dano e os agravantes e atenuantes são marcados pelo usuário.
2. **A saída:** a faixa, o teto e a diferença que o atenuante de 20% faz, com o lembrete de que ele exige demonstrar a política "estabelecida e implementada". O Cofre de Evidências é essa demonstração.
3. **Os avisos fixos:** a ANPD pode afastar a dosimetria (art. 27), a norma está em revisão e a fórmula do grau do dano ainda está para conferir. O histórico real de sanções vem do catálogo.

### 5.5 A marca de força jurídica

| Selo | Quando | Exemplo |
|---|---|---|
| Fato do sistema | Leitura do SAP com data e evidência | "RAL desligado no mandante 300, lido em 25/11" |
| Fato da norma | Texto expresso de lei, resolução ou formulário | "3 dias úteis (Res. 15/2024, art. 6º)"; "15 dias (LGPD, art. 19, II)" |
| Interpretação | Enquadramento sem decisão da ANPD | "Dado real no QAS fere a necessidade (art. 6º, III)"; "IA é tecnologia emergente para o RIPD" |
| Interpretação confirmada | O DPO ou o jurídico confirmou, com nome, data e justificativa | O mesmo enquadramento, agora assinado |

A cor da célula vem só do **fato**. O selo de interpretação muda o texto, não a cor. Assim o placar não fica vermelho por uma leitura jurídica que ninguém assinou [Inferência].

### 5.6 O veredito por peça

| Peça | É possível? | Como | Depende de | Complexidade |
|---|---|---|---|---|
| A matriz por ambiente | Sim | Coletor por sistema, RFC ao central e regras L do catálogo | Usuário técnico com leitura de tabelas técnicas em cada sistema | Média |
| QAS: o rastro da cópia | Sim, provado na RIEVO | `CCCFLOWV2`, `T000`, `BDLS*` | Autorização de leitura de `CCCFLOW*` e `BDLS*` | Baixa |
| QAS: dígito e distribuição | Sim | Cálculo próprio em ABAP | Leitura de `KNA1`, `LFA1` e `DFKKBPTAXNUM` | Baixa |
| QAS: comparação com a PRD | Sim, com HMAC | Fluxo da 3.3; job de fundo na PRD | RFC com SNC da PRD ao QAS; aprovação do DPO por rodada; medir o desempenho | Alta |
| As proteções: estado | Sim, provado na RIEVO | `SRAL_*`, `DTINF_SYS_STATE`, SAL, business functions | — | Baixa |
| As proteções: cobertura | Em parte | Configurações por canal e objeto, contra as categorias achadas | Não há configuração SAP de RAL para o Brasil | Média |
| O que a IA leu, por categoria | Sim | `ZAIG_CHAMADA` como está | — | Média |
| O que a IA leu, por titular | Sim, com mudança no núcleo | `ZAIG_CHAM_TIT` gravada pela porta | Decisão do dono (pergunta 4); retenção desse registro | Alta |
| O incidente com o formulário | Sim | Ficha do `.docx` oficial, relógio em dias úteis | Calendário de fábrica com feriados; o formulário web do SEI pode ter mudado | Média |
| O titular com 15 dias | Sim, com o IRF | IRF mais o coletor do Escudo | IRF liberado no cliente; a lacuna do dado bloqueado | Alta |
| A transferência por destino de IA | Sim | Cadastro do destino mais o volume da `ZAIG_CHAMADA` | O cliente informar país, região e contrato | Média |
| O registro e o RIPD em rascunho | Sim, como rascunho | Derivação do SAP mais os campos do DPO | A base legal e as consequências são sempre do DPO; regulamento do RIPD a caminho | Alta |
| O simulador | Sim | Fórmula da Res. 4/2023 | Conferir o Apêndice I; o faturamento digitado | Baixa |

## 6. Perguntas para o dono

1. **Onde mora o central?** O Escudo consolida a matriz num sistema. É a PRD (o RFC sai da PRD para o QAS e o DEV, e o DPO entra no FLP da produção) ou outro sistema do cliente?
2. **A ciência automática.** Quando o Raio-X detecta uma IA lendo dado sensível fora da política, o relógio de 3 dias úteis começa na detecção ou só na confirmação do DPO? O desenho proposto mostra as duas datas e cobra a confirmação. A resposta é jurídica e muda o aviso.
3. **O papel do produto na LGPD.** O AI Governance roda no SAP do cliente. O fornecedor (RIEVO) não é operador, porque não acessa o dado. Confirmar essa posição para o contrato e para o registro que o Escudo gera de si mesmo.
4. **Gravar quem a IA leu.** A `ZAIG_CHAM_TIT` cria um registro novo de dado pessoal, só com a chave do BP e sem CPF em claro. Aprovar essa mudança no núcleo e o prazo de retenção dela (por exemplo, o mesmo do log da porta)?
5. **A comparação com a produção.** Ela fica na primeira versão (alta complexidade) ou a primeira versão para no rastro da cópia e nos sinais estatísticos? E cada rodada pede o OK do DPO, ou ele aprova uma vez com a frequência?
6. **O dado bloqueado no pedido do titular.** O usuário técnico do Escudo recebe a autorização de ver dado bloqueado (`B_BUP_PCPT`) para que o relatório seja completo? É acesso forte, e a decisão é do cliente.
7. **O que o Escudo assume do RIPD e do registro.** O produto entrega rascunho com a origem de cada campo, ou também o documento final exportável? E num formato que o cliente leva para a OneTrust ou a DPOnet?
8. **O portal do titular.** O Escudo recebe o pedido só pelo DPO, à mão, ou abre uma API para o portal do cliente (OneTrust, Privacy Tools) registrar o pedido e buscar o pacote?
9. **O embaralhamento do QAS.** O Escudo só diagnostica e manda a pendência, ou o produto ganha um embaralhador próprio, entrando no espaço da EPI-USE e da Libelle?
10. **O faturamento.** O simulador recebe o faturamento digitado, ou vale ler a receita do FI do cliente? Ler a contabilidade pede outra autorização e outra conversa.
11. **Os destinos de IA.** Quem informa o país e a região de cada modelo: o cadastro da IA no Inventário, preenchido pelo dono da IA, ou uma lista mantida pela RIEVO dos fornecedores comuns?
12. **O RH na primeira versão.** O RH (infotipos, dado sensível de saúde e sindicato) entra na primeira versão do Escudo, ou só BP, cliente e fornecedor? O RH é onde mora o dado sensível e o alto risco.
13. **Uma nova rodada de pesquisa.** Liberar uma rodada para fechar as lacunas: fórum de IRF, ILM e RAL; a fórmula do Apêndice I; o licenciamento do ILM; o sucessor do TDMS; o formulário web do SEI; e as decisões de adequação da ANPD.

## Fontes que ficaram de fora

- **Não pesquisado**, porque o orçamento de buscas acabou: SAP Community e fóruns sobre IRF, ILM e RAL.
- **Não pesquisado:** as notas SAP do CNPJ alfanumérico.
- **Não pesquisado:** o que o SAP LaMa e o pós-processamento de cópia de sistema gravam.
- **Não pesquisado:** o guia de anonimização da ANPD.
- **Não pesquisado:** as decisões de adequação.
- **Não lido:** o Apêndice I da Res. 4/2023, que está em imagem no Diário Oficial.
- **Não lido:** a planilha do registro simplificado.
- **Não lido:** o guia federal do registro.
- **Não lido:** as páginas de conector SAP da Securiti e da BigID, que deram 404.
- **Não lido:** o Priva (Microsoft).
- **Não lido:** o estado do SAP Privacy Governance.
- **Sem conferência (o pesquisador leu o PDF, mas não há link público direto aqui):** as afirmações atribuídas ao Security Guide do S/4HANA 2025.

## Histórico de versões

| Versão | Data | O que mudou |
|---|---|---|
| 1.0 | 25/11/2026 | A pesquisa: os artefatos da ANPD campo a campo (o formulário CIS atual, a Res. 15, o RIPD, o registro, a dosimetria e a Res. 19), as peças da SAP (IRF, ILM, RAL, SAL, UIDP, DPI, dados de teste) com a leitura no S/4 da RIEVO, o dado real no QAS (o rastro da cópia, o dígito, a comparação por HMAC e a visão jurídica), o mercado e o SAP, o desenho com os objetos, as telas, o veredito por peça e as perguntas ao dono |
