# Referências visuais: pares de segurança, governança e compliance

Pesquisa de 26/11/2026. Pergunta: que telas de produtos de segurança e governança são **ricas e calmas ao mesmo tempo**, e o que cada uma faz para ter gráfico, número e cor sem virar poluição? Critério do dono do produto: a tela continua rica (gráfico, número com ícone e tendência, cartão, cor de estado, frase de negócio no topo) e perde só o excesso (repetição, código técnico, o mesmo aviso em todo cartão, rolagem dentro da página).

Marcação: **[Guia]** = documentação oficial de uso do produto; **[Fornecedor]** = página de marketing ou blog do fabricante; **[Voz do usuário]** = review ou fórum de usuário; **[Inferência]** = leitura minha da imagem ou do texto.

"Vi a imagem" = abri a imagem no navegador e olhei a captura. "Só texto" = a página descreve a tela, mas não consegui ver a imagem.

Nossas quatro telas: **Painel** ("está tudo bem?"), **Regras** (catálogo de cerca de 40 cartões de regra), **IAs e agentes** (inventário), **Investigação** (uma IA por vez).

---

## 1. Microsoft Agent 365: visão geral e "Top actions for you"

- Página: https://learn.microsoft.com/en-us/microsoft-agent-365/admin/agent-registry-overview
- Imagem direta: https://learn.microsoft.com/en-us/microsoft-agent-365/admin/media/agents/agent365-overview-agents-at-risk-card.png. **Vi a imagem.**
- Elementos ricos:
  - Uma faixa de 4 KPIs (Agent registry 126.350, Active users 58.293 com o chip verde "↑ 12% vs last month", Agent run-time, Connected platforms), cada um com um número grande, uma linha que explica o número e um botão. [Guia + Inferência]
  - Abaixo, a seção "Top actions for you": 4 cartões de mesmo esqueleto (Pending requests 3, Agents at risk 6, Agents without owners 8, Agents with exceptions 100 com o chip vermelho "↓ +30% this week"). Cada um tem título, número herói, uma frase curta, a lista dos 3 itens principais com um valor à direita e um único botão de ação ("View agents", "Assign owners"). [Guia + Inferência]
- O que mantém a calma:
  - Um número por cartão.
  - A cor aparece só no chip de tendência; o resto é cinza e branco.
  - A lista vem cortada em 3 itens ("top 3"), então nada rola dentro do cartão.
  - Cada cartão tem um verbo só.
  - A página abre com uma frase de negócio ("Track agent usage across your organization and take steps to improve impact…") e com "Last updated: … (Last 30 days)". [Inferência]
- Modelo para: **Painel**.
- O que copiar: **o cartão "número + frase + top 3 + um botão"**. O cartão de regra violada mostra o número, as 3 IAs mais afetadas e um verbo; nunca a lista inteira.

## 2. Microsoft Agent 365: Registry (inventário de agentes), painel de risco e Map

- Página: a mesma do item 1, mais https://learn.microsoft.com/en-us/microsoft-365/admin/manage/agent-map
- Imagens diretas:
  - https://learn.microsoft.com/en-us/microsoft-agent-365/admin/media/agents/agent-registry.png (**vi a imagem**)
  - https://learn.microsoft.com/en-us/microsoft-agent-365/admin/media/agents/agent-risk-details-pane.png (**vi a imagem**)
  - https://learn.microsoft.com/en-us/microsoft-365/media/agents/agent-map.png (**vi a imagem**)
- Elementos ricos:
  - 4 contadores no topo (Total agents, Agents at risk, Agents without owners, Unmanaged agents) e um cartão "Registry sync" com o estado "10 connections · 1 error". [Guia]
  - Tabela com o ícone colorido de cada agente (o avatar dá a riqueza), o status com ponto verde, a coluna Risks com contagem e as colunas Active users e Total sessions. [Guia + Inferência]
  - No **Map**, os agentes viram bolhas agrupadas por plataforma (Microsoft 27, Agent Builder 219.933, SharePoint 3.432…), com o logotipo no centro e a contagem no rótulo. [Guia]
  - No mapa de um agente só, a espessura da linha mostra o volume de interação e a linha da ferramenta com mais de 1% de exceção fica destacada. [Guia]
- O que mantém a calma:
  - **O contador é filtro**: clicar em "Agents without owners" filtra a lista ("one-click filter"). [Guia]
  - Os filtros são pílulas discretas (Status, Publisher type, Platform, Channel), e o filtro aplicado vira um chip azul. [Guia + Inferência]
  - O total não muda com o filtro, e o documento avisa disso. [Guia]
  - Há uma alternância **Normal list / Compact list**, que é o controle de densidade. [Guia]
  - Clicar no número de Risks abre um **painel lateral** (Risk details), sem trocar de página. O painel tem os grupos **High 25 / Medium 7 / Low 6, que abrem e fecham**, cada sinal com sua contagem de ocorrências e as fontes como links (Purview, Defender, Entra). [Guia]
- Modelo para: **IAs e agentes** e **Investigação**.
- O que copiar: **o contador que filtra e o risco por severidade em grupos recolhíveis no painel lateral**. Na lista, a linha mostra um número; a explicação mora no painel.

## 3. Microsoft Defender XDR: Secure Score

- Página: https://learn.microsoft.com/en-us/defender-xdr/microsoft-secure-score
- Imagem direta: https://learn.microsoft.com/en-us/defender-xdr/media/secure-score-home-page.png. **Vi a imagem.**
- Elementos ricos:
  - Um número herói em percentual ("Secure Score: 59.87%") com o subtítulo de pontos e uma linha de histórico pequena embaixo. [Guia]
  - "Breakdown points by: Category", com barras de progresso por categoria (Identity, Data, Device, Apps). [Guia]
  - "Actions to review": uma faixa de contadores com uma barra vertical colorida à esquerda de cada um (Regressed 37, To address 138, Planned 2, Risk accepted 7, Recently added 0). [Inferência]
  - "Comparison": duas barras, a sua nota e a de organizações de porte parecido. [Guia]
  - "History": linha do tempo de pontos ganhos e perdidos. [Guia]
- O que mantém a calma:
  - Grade de 3 colunas com títulos de seção curtos.
  - A cor fica num filete de 3 px ao lado do número, em vez de pintar o cartão inteiro.
  - A tabela "Top recommended actions" mostra 8 linhas e um "View all".
  - O filtro global no canto ("Filter") recalcula tudo. [Inferência]
- Modelo para: **Painel**.
- O que copiar: **o filete de cor ao lado do número** (a cor de estado sem pintar o cartão) e **a comparação com um referencial** ("você contra o esperado").

## 4. Microsoft Defender XDR: incidente (painel lateral, resumo e attack story)

- Página: https://learn.microsoft.com/en-us/defender-xdr/investigate-incidents
- Imagens diretas:
  - https://learn.microsoft.com/en-us/defender-xdr/media/investigate-incidents/incident-side-panel.png (**vi a imagem**)
  - https://learn.microsoft.com/en-us/defender-xdr/media/investigate-incidents/incident-summary.png (**vi a imagem**)
  - O GIF do grafo (play-alert-attack-story.gif) existe na página, mas **não o vi**.
- Elementos ricos:
  - Cabeçalho com a severidade em 3 barrinhas vermelhas ("■■■ High"), o status com ponto verde e chips de tag coloridos. [Guia + Inferência]
  - O resumo traz 4 cartões: "Alerts and categories", com barras de kill chain; "Scope", com contadores de dispositivos, usuários e caixas e as entidades ordenadas por risco; "Alerts", em linha do tempo vertical com pontos; "Evidence". [Guia]
  - O grafo do incidente pode ser **tocado no tempo** (play) para mostrar a cronologia. [Guia]
- O que mantém a calma:
  - Na fila, clicar na linha abre um **painel lateral de resumo** com setas de anterior e próximo, para triar sem abrir a página. [Guia]
  - No painel, os fatores da prioridade ficam em **acordeões** de uma linha ("3 Notable Alert Types", "1 High Risk Threats"…). [Guia]
  - O grafo tem "Add filter" e a opção de esconder tipos de entidade, para simplificar incidentes grandes, e um **estado vazio** quando o filtro tira tudo. [Guia]
  - As abas mostram contadores (Alerts 33, Assets 14…). [Inferência]
- Modelo para: **Investigação**.
- O que copiar: **o resumo da IA em 4 cartões (o que aconteceu, quem foi tocado, linha do tempo, evidência) com a lista de propriedades à direita**, e o painel lateral com anterior e próximo para passar de IA em IA.

## 5. Microsoft Purview: DSPM for AI (classic)

- Página: https://learn.microsoft.com/en-us/purview/dspm-for-ai (a própria página diz que a versão classic está sendo substituída por uma nova DSPM).
- Imagem direta: https://learn.microsoft.com/en-us/purview/media/example-dspm.png. **Vi a imagem.**
- Elementos ricos:
  - Faixa de topo com o título e uma frase de propósito em linguagem de negócio. [Guia]
  - "Setup tasks" numerados de 1 a 4, cada um com "Required" e um tempo estimado ("7 minutes"). [Inferência]
  - Cartões de Recommendations largos, com chip de categoria ("Data security", "Completed"), título-frase ("Protect your data from potential oversharing risks"), um mini gráfico de barras empilhadas e uma ilustração. [Guia + Inferência]
  - Reports com dois gráficos de linha ("Total interactions over time") e um indicador de tendência acima ("Up 24%…"). [Inferência]
- O que mantém a calma:
  - O título de cada cartão é **uma frase de ação**, não um código.
  - **A recomendação concluída ou dispensada some do Overview**. [Guia]
  - No máximo 2 cartões de recomendação visíveis, com "View all recommendations".
  - Cada cartão tem um botão só, "View details". [Inferência]
- Modelo para: **Regras** e **Painel**.
- O que copiar: **o cartão com uma frase de ação como título, um mini gráfico e um botão, que some quando resolvido**. Aplicado às regras: a regra em dia não precisa gritar.

## 6. Microsoft Purview: Compliance Manager (compliance score)

- Página: https://learn.microsoft.com/en-us/purview/compliance-manager-setup (a seção "Understand the Compliance Manager dashboard").
- Imagem: **só texto**. A página que abri não tem captura do dashboard.
- Elementos ricos:
  - O compliance score em percentual **em destaque no topo**. [Guia]
  - "Key improvement actions": as ações de maior impacto no score. [Guia]
  - "Solutions that affect your score", com a contagem de ações pendentes por solução. [Guia]
  - Breakdown por categoria e por avaliação (GDPR, NIST), com percentual de progresso. [Guia]
- O que mantém a calma:
  - O **filtro recalcula o score na hora** e aparece como chips "Applied filters" com X, acima do score. [Guia]
  - Na tabela de soluções, **o número de ações restantes é um link que abre a lista já filtrada**. [Guia]
- Modelo para: **Painel** e **Regras**.
- O que copiar: **cada número é um link para a lista filtrada** (contagem = porta de entrada, nunca um beco).

## 7. Vanta: lista de Frameworks e detalhe do framework

- Página: https://help.vanta.com/en/articles/11345369-framework-details-page
- Imagens: estão embutidas na página (as URLs da Intercom são assinadas e expiram, por isso não as copio). **Vi as duas capturas** pela página.
- Elementos ricos:
  - Na lista, cada framework tem um ícone, um **anel de progresso pequeno ao lado do percentual** (Evidence 44%, Controls 18%), um chip de status verde ("Active") ou roxo ("In audit") e chips de domínio (Security, Data protection). [Guia + Inferência]
  - No detalhe, o cartão "Completion" tem o número herói ("Controls OK 18%"), uma barra de progresso, "8 controls / 44 total" e, à direita, duas barras pequenas (Test 93/183, Document 8/34). [Inferência]
  - A navegação por categorias de requisito fica numa coluna à esquerda. [Guia + Inferência]
- O que mantém a calma:
  - É uma tabela clara, sem bordas pesadas.
  - O anel de progresso é do tamanho de um ícone, então dá riqueza sem tomar espaço.
  - Os controles ficam dentro de seções que abrem e fecham.
  - O menu "…" guarda as ações raras (Snooze, Delete). [Inferência]
  - Na página Tests, "por padrão a Vanta ordena os testes mais urgentes no topo", e uma barra lateral de categorias deixa cada dono ver só a sua lista. [Guia, https://help.vanta.com/en/articles/11345374-the-tests-page]
  - Pelo SLA, o ícone do teste fica laranja quando precisa de atenção e vermelho quando está vencido. [Guia, segundo o resultado da busca sobre "Test priorities SLAs"; não abri a página]
- Voz do usuário:
  - O resumo do G2 diz que o dashboard da Vanta acompanha o status "sem sobrecarregar" e que a interface da Drata é menos intuitiva. [Voz do usuário, agregada pela IA do G2: https://www.g2.com/compare/vanta-vs-drata]
  - O UpGuard registra a queixa de "vários cliques de drill-down" até o detalhe do risco. [Voz do usuário, via terceiro]
- Modelo para: **Regras**.
- O que copiar: **o anel de progresso do tamanho de um ícone ao lado do número, mais a ordenação "o urgente no topo" e a barra lateral de categorias**. Aplicado ao catálogo de 40 regras: o agrupamento por área na lateral, e no cartão um anel com o quanto das IAs cumpre a regra.

## 8. Drata: Dashboard (nova experiência)

- Página: https://help.drata.com/en/articles/13259515-dashboard-overview-new-experience (redireciona para /13259515-dashboard-overview)
- Imagens: embutidas, com URLs da Intercom assinadas. **Vi duas capturas**: o dashboard inteiro e o painel lateral "Failing tests: Observability".
- Elementos ricos:
  - "Readiness overview": cartões por framework com logotipo, barra de progresso e Ready controls 100%. [Guia]
  - "Test trends": um número herói vermelho (117 failing) com "↗149%" e uma tabela por categoria com chips de tendência (Infrastructure 68 ↗2167%…). [Guia]
  - "Policies" (746) e "Vendor risk levels" (467) em **rosca com o total no centro** e a legenda com contagens. [Guia]
  - "Task forecast" em barras por mês. [Guia]
  - Os cartões pequenos "Connections" (Failed 8 de 84) e "Personnel" (Noncompliant 4 de 456). [Guia]
- O que mantém a calma:
  - **O framework com 0% não aparece no dashboard** ("Frameworks with 0% readiness do not appear"). [Guia]
  - O cartão de framework leva aos Controls já filtrados. [Guia]
  - A categoria em Test trends abre um **painel lateral** com a lista de testes com falha, com setas de anterior e próximo ("3 of 9"). [Guia]
  - Os cartões pequenos mostram "falhou X de N", nunca a lista. [Inferência]
- Risco de excesso (contraexemplo útil): são 8 widgets numa tela, e há chips de tendência em percentual absurdo ("2167%"). A própria documentação admite que "mudanças grandes de percentual acontecem quando o número anterior era baixo". [Guia + Inferência] **Não copiar o percentual de variação sobre base pequena**; mostrar a variação em número absoluto.
- Modelo para: **Painel**.
- O que copiar: **a rosca com o total no centro e a legenda com contagens** (uma por tema, não uma por cartão) e **o painel lateral de lista com anterior e próximo**.

## 9. Wiz: Security Graph, toxic combinations e Issues

- Páginas:
  - https://www.wiz.io/blog/the-anatomy-of-a-toxic-combination-of-risk
  - https://www.wiz.io/blog/introducing-posture-issues-transform-security-findings-into-actionable-outcomes
- Imagens: carregam sob demanda (lazy-load) e o src é um placeholder em base64; não há URL direta estável. **Vi as duas capturas pela página**: o diagrama do Security Graph e a tela de Posture Issues. A documentação de produto (docs.wiz.io) **exige login**, então não a vi.
- Elementos ricos:
  - O grafo é **um caminho horizontal da esquerda para a direita** (internet → repositório → branch → chave → usuário IAM → bucket → dados PCI/PII). Cada nó é um círculo com um ícone; a cor só marca o estado (amarelo = o achado em cada camada, vermelho = alerta de runtime, verde = os dados sensíveis no fim). Há uma anotação curta em itálico por camada ("Code: …", "Cloud: …", "Runtime: …"). [Fornecedor + Inferência]
  - Na tela de Posture Issues: à esquerda, uma árvore de issues agrupadas; à direita, um painel com a grade de propriedades e a tabela "Vulnerability Findings 264", com chips vermelhos "Critical" e "Unfixable". [Fornecedor + Inferência]
- O que mantém a calma:
  - **Agrupar**: "264 vulnerability findings agrupados" numa issue só, pela ação de correção. [Fornecedor]
  - A toxic combination junta vários achados médios **num único Issue crítico**, em vez de N alertas. [Fornecedor]
  - O grafo mostra **só o caminho do risco**, não o ambiente inteiro. [Inferência]
- Modelo para: **Investigação**, com reflexo em **Regras**.
- O que copiar: **o caminho do risco como uma linha de nós com ícone, em que a cor marca só o nó que importa e cada camada ganha uma frase curta**. Para nós: usuário → IA → transação SAP → dado sensível, com a frase de negócio em cada passo. Em Regras: "quando duas regras falham na mesma IA, isso vira um achado só".

## 10. Cloudflare: AI Gateway (métricas) e Security Center / Security Insights

- Páginas:
  - https://developers.cloudflare.com/changelog/post/2026-02-19-ai-dashboard-experience-improvements/
  - https://developers.cloudflare.com/ai-gateway/observability/user-insights/
  - https://developers.cloudflare.com/security/security-insights/
  - https://blog.cloudflare.com/security-insights-quick-ciso-view/
- Imagem direta: https://developers.cloudflare.com/cdn-cgi/image/onerror=redirect,width=2400,height=1232,format=webp/_astro/onboarding-flow.DZ7aMcHa.png. **Vi a imagem.** Do Security Insights, **só texto**: a página de docs não tem imagem, e as do blog não carregaram.
- Elementos ricos:
  - Uma faixa única de **4 métricas numa só caixa com divisórias** (Requests 1.3k, Tokens 353.1k, Cost $0.15, Errors 186), cada uma com seta e delta, e o chip "Last 24 hours" no título. [Guia + Inferência]
  - O User Insights traz 8 métricas da organização (usuários ativos, adoção, gasto mediano, "users to review") e um sinal de uso anômalo com regra explícita: mais de 2x o p95 do próprio usuário e acima do p99 da organização. [Guia]
  - Na página vazia de uso, o "próximo passo claro" aparece quando ainda não houve requisição. [Guia]
- O que mantém a calma:
  - As métricas ficam numa faixa só, sem cartão por métrica.
  - O período aparece uma vez, no título.
  - O estado vazio orienta o próximo passo. [Inferência]
  - No Security Insights, cada insight pode ser **arquivado** quando o comportamento é intencional. [Guia]
- Cuidado (contraexemplo): na captura, **todas as setas de queda estão vermelhas**, inclusive custo e erros, que caindo é bom. A cor da tendência precisa seguir o sentido "bom ou ruim", não "subiu ou desceu". [Inferência]
- Modelo para: **Investigação** (a faixa de métricas de uso de uma IA) e **Painel**.
- O que copiar: **a faixa de métricas numa caixa só, com o período no título**, e **o "arquivar porque é intencional"** como gesto de exceção na regra.

## 11. CrowdStrike Falcon: Exposure Management e ExPRT

- Páginas:
  - https://www.crowdstrike.com/en-us/platform/exposure-management/risk-prioritization/
  - https://www.crowdstrike.com/en-us/blog/falcon-exposure-management-ai-driven-risk-prioritization-shows-what-to-fix-first
  - O link antigo de tech-center/spotlight-exprt-ai **redireciona para a página de produto**.
- Imagem: **não vi tela do console**. A página de produto tem só um fundo escuro do console atrás do herói, desfocado e encoberto por um chatbot; o blog não tem capturas no corpo.
- O que o texto diz:
  - O rating ExPRT é Low, Medium, High ou Critical, **muda quando chega dado novo** e mostra **indicadores positivos e negativos abaixo do rating** para explicar o porquê. [Fornecedor, via o resultado da busca]
  - As áreas do gráfico do dashboard são clicáveis e levam à lista filtrada. [Fornecedor, via o resultado da busca]
- Modelo para: **Regras** e **Investigação**.
- O que copiar (como conceito): **a nota com o porquê logo embaixo, em "+" e "−"**. Peso baixo: não há evidência visual.

## 12. Snyk (extra): Analytics e AppRisk

- Páginas:
  - https://docs.snyk.io/manage-risk/analytics/issues-analytics
  - https://docs.snyk.io/scan-fix-and-prevent/prevent/analytics/overview-tab
- Imagem: **só texto**. A página de Issues analytics não tem imagem.
- O que o texto diz:
  - O usuário escolhe os widgets de um inventário e mostra ou esconde seções. [Guia]
  - Widgets como "Open issues by severity" e "Organizations with the highest MTTR". [Guia]
  - Visões salvas (Saved Views). [Guia]
- Modelo para: **Painel**, como contraponto.
- Leitura: o dashboard montável **transfere a curadoria para o usuário**. É o oposto do que buscamos (uma tela opinativa que já responde "está tudo bem?"). [Inferência] Não copiar.

---

## O que não cobri ou não consegui ver

- **Microsoft Sentinel (workbooks)**: não abri; o Defender (itens 3 e 4) cobre a família.
- **Entra Agent ID**: a documentação diz que o registro de agentes migra para o Agent 365. A lista que importa é a do item 2. A página https://learn.microsoft.com/en-us/entra/agent-id/agent-registry-convergence foi vista só no resultado da busca. [Guia]
- **Copilot Studio admin**: não abri.
- **docs.wiz.io**: exige login.
- **Okta**: não pesquisado.

---

## Técnicas transversais (o que as telas boas fazem em comum)

1. **Um número herói por bloco**, com uma linha que diz o que ele significa: Agent 365, Secure Score, Drata. [Guia]
2. **A cor só para o estado, e pequena**: filete lateral (Secure Score), ponto de status (Agent 365), chip de tendência, 3 barrinhas de severidade (Defender). O cartão em si continua neutro. [Inferência]
3. **Todo número é um link para a lista já filtrada**: Agent 365 ("one-click filter"), Compliance Manager, Drata, CrowdStrike. [Guia]
4. **Top 3 + "ver tudo"**: o cartão nunca rola por dentro (Agent 365, Secure Score com 8 linhas, Purview com 2 recomendações). [Guia + Inferência]
5. **O detalhe vai para o painel lateral, não para página nova**, com anterior e próximo: Defender, Agent 365 Risk details, Drata. [Guia]
6. **Agrupar o que tem a mesma causa ou a mesma correção**: toxic combination e Posture Issues da Wiz, risco por severidade em grupos recolhíveis no Agent 365. [Fornecedor + Guia]
7. **O resolvido some ou encolhe**: a recomendação concluída sai do Overview (Purview), o framework 0% não aparece (Drata) e o insight intencional é arquivado (Cloudflare). [Guia]
8. **O mesmo esqueleto em todo cartão** (título, número, frase, top 3, um botão), que é o que permite ter 4 a 8 cartões sem ruído. [Inferência]
9. **A riqueza vem do ícone e do avatar, não do texto**: o logotipo do agente, o anel de progresso do tamanho de um ícone (Vanta) e o círculo com ícone no grafo (Wiz). [Inferência]
10. **Uma frase de negócio no topo e o período uma vez só** ("Last 30 days", "Last 24 hours"). [Guia + Inferência]
11. **Densidade controlada pelo usuário** (Normal ou Compact list no Agent 365), em vez de a tela já nascer densa. [Guia]
12. **Contraexemplos a evitar**:
    - variação percentual sobre base pequena ("2167%", na Drata);
    - seta vermelha para toda queda, mesmo quando cair é bom (Cloudflare);
    - dashboard que o usuário monta sozinho (Snyk), que transfere a curadoria;
    - muitos widgets por tela (8, na Drata). [Inferência]
