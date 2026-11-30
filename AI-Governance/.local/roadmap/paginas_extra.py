# As telas e a prova: abas lidas dos .md de cada assunto (a fonte unica), ja em forma de dado
# para a casca desenhar (cartoes, mapas de calor, linha do tempo). O desenho: DESENHO_DA_PAGINA.md.
# Incluido pelo montar6.py (exec), com secs, links, inline, celulas, quote, RAIZ e aqui ja definidos.
PROJ = aqui.parent.parent
lista2 = lambda s: re.sub(r'(?m)^((?!\s*([-*]|\d+\.) |\s*$).+)\n(\s*([-*]|\d+\.) )', r'\1\n\n\3', s)


def prosa(txt, pasta):
    if not txt.strip():
        return ''
    txt = re.sub(r'(?m)^  ([-*] |\d+\. )', r'    \1', txt)  # a sublista de 2 espaços (GitHub) vira a de 4 (python-markdown)
    h = markdown.markdown(lista2(txt), extensions=['tables', 'fenced_code'])
    h = h.replace('<table>', '<div class="tablewrap"><table>').replace('</table>', '</table></div>')
    return links(h, RAIZ + quote(pasta) + '/')


def doc(rel):
    txt = (PROJ / rel).read_text(encoding='utf-8')
    partes = re.split(r'\n(?=## )', txt)
    cab = partes.pop(0)
    v = re.search(r'Versão[^\n]*', cab)
    secs_d = []
    for q in partes:
        tt = re.match(r'## (.+)', q).group(1).strip()
        if tt.startswith('Histórico'):
            continue
        secs_d.append((tt, re.sub(r'^## .+\n', '', q)))
    return {'rel': rel, 'pasta': rel.rsplit('/', 1)[0], 'ver': v.group(0) if v else '',
            'url': RAIZ + quote(rel), 'secs': secs_d}


def pega(d, inicio):
    return next(b for tt, b in d['secs'] if tt.startswith(inicio))


def quadro(titulo, corpo, abre=False):
    return '<details class="dd"' + (' open' if abre else '') + '><summary>' + titulo + '</summary>' + corpo + '</details>' if corpo else ''


def fonte(d):
    return {'url': d['url'], 'nome': d['rel'], 'ver': d['ver']}


def tabela(txt):
    ls = [l for l in txt.split('\n') if l.startswith('|')]
    h = celulas(ls[0])
    return h, [dict(zip(h, celulas(l))) for l in ls[2:]]


def sem_tabela(txt):
    return '\n'.join(l for l in txt.split('\n') if not l.startswith('|'))


def cartoes(txt, pasta):
    """A lista numerada '1. **Titulo.** texto' vira cartoes: o numero, o titulo e o resto (com as sublistas)."""
    partes = re.split(r'(?m)^(?=\d+\. )', txt)
    antes, itens = partes[0], []
    for p in partes[1:]:
        m = re.match(r'(\d+)\. \*\*(.+?)\*\*[.:]?\s*(.*)', p, re.S)
        if not m:
            continue
        n, tit, resto = m.groups()
        resto = re.sub(r'(?m)^   ', '', resto.strip())
        itens.append({'n': n, 't': inline(tit.rstrip('.:')), 'x': prosa(resto, pasta)})
    return prosa(antes, pasta), itens


def chip(h):
    def um(m):
        out = []
        for w in m.group(1).split(','):
            w = w.strip()
            k = w.split(':')[0].split(' ')[0]
            out.append('<span class="tg tg-' + k + '">' + w + '</span>')
        return ''.join(out)
    return re.sub(r'\[((?:existe|visual|texto|novo)[^\]]*)\]', um, h)


RIQ, REF, REG = doc('funcional/UX_ESTUDO_RIQUEZA.md'), doc('docs/UX_REFERENCIAS_VISUAIS.md'), doc('docs/UX_PRINCIPIOS.md')
ANA, AUD, MAT = doc('funcional/UX_ANALISE_DAS_TELAS.md'), doc('docs/AUDITORIA_DE_PRODUTO.md'), doc('funcional/MATRIZ_FEITO_E_RADAR.md')

# ---- As telas: hoje e a proposta ----
TELAS = [('torre', 'Torre de Controle', 'Painel', ['painel.jpg'], 0),
         ('guard', 'Guardrails', 'Regras', ['regras-topo.jpg', 'regras-cartoes.jpg'], 1),
         ('ias', 'IA e Agentes', 'IAs e agentes', ['ias.jpg'], 2),
         ('raiox', 'Raio-X', 'Investigação', ['investigacao.jpg'], 3)]
s6 = {r['Tela']: r for r in tabela(pega(ANA, '6.'))[1]}
s3 = pega(ANA, '3.')
_, notas_l = tabela(s3[s3.index('### O score'):])
nota_tela = {re.sub(r'\*', '', r['Tela']): (re.sub(r'\*', '', r['Score']), r['O que mais pesa']) for r in notas_l}
intro7, *subs = re.split(r'\n(?=### )', pega(ANA, '7.'))
subs7 = {re.match(r'### (.+)', x).group(1).split(' (')[0].strip(): re.sub(r'^### .+\n', '', x) for x in subs}
refs3 = re.split(r'\n(?=### )', pega(REF, '3.'))[1:]
itens = lambda c: [inline(x) for x in re.split(r';\s+', c) if x.strip()]
telas = []
for key, nome, hoje, imgs, n in TELAS:
    r6 = s6[hoje]
    nt = nota_tela.get(hoje, ('', ''))
    telas.append({'key': key, 'nome': nome, 'hoje': hoje, 'imgs': ['telas/' + i for i in imgs],
                  'nota': nt[0], 'pesa': inline(nt[1]),
                  'maq': (aqui / 'maquetes' / (key + '.html')).read_text(encoding='utf-8'),
                  'fica': itens(r6['Fica (é riqueza)']), 'sai': itens(r6['Sai ou muda (é excesso)']),
                  'prop': chip(prosa(subs7[nome], ANA['pasta'])),
                  'refs': prosa(re.sub(r'^### .+\n', '', refs3[n]), REF['pasta'])})
conjunto = nota_tela.get('O conjunto', ('', ''))[0]
secs.append({'t': 'Hoje e a proposta', 'id': 'nossas-telas', 'fonte': [fonte(ANA), fonte(REF)], 'conjunto': conjunto,
             'antes': chip(prosa(intro7, ANA['pasta'])), 'telas': telas})

# ---- As telas: a régua ----
ra, princ = cartoes(pega(REG, '1.'), REG['pasta'])
secs.append({'t': 'A régua', 'id': 'a-regua', 'fonte': [fonte(REG)], 'cards': princ,
             'html': quadro('A ficha de pontuação, critério por critério', prosa(pega(REG, '3.'), REG['pasta']))
             + quadro('Os princípios, um a um, com a evidência', prosa(pega(REG, '2.'), REG['pasta']))
             + quadro('O teste com usuário', prosa(pega(REG, '4.'), REG['pasta']))})

# ---- As telas: por que assim (a ciência e os pares) ----
_, ciencia = cartoes(pega(RIQ, '1.'), RIQ['pasta'])
g = pega(REF, '1.')
gestos = [{k: inline(v) for k, v in r.items()} for r in tabela(g)[1]]
secs.append({'t': 'Por que assim', 'id': 'por-que-assim', 'fonte': [fonte(RIQ), fonte(REF)],
             'ciencia': ciencia, 'gestos': gestos,
             'html': quadro('O que a pesquisa diz, com os números', prosa(pega(RIQ, '2.'), RIQ['pasta']))
             + quadro('O modelo de casa: o assistente "Criar uma regra"', prosa(pega(REF, '2.'), REF['pasta']) + prosa(pega(RIQ, '3.'), RIQ['pasta']))
             + quadro('Os contraexemplos: rico, mas barulhento', prosa(pega(REF, '4.'), REF['pasta']))
             + quadro('Os limites que o Fiori já dá', prosa(pega(REF, '5.'), REF['pasta']))})

# ---- O caminho: feito e radar (a matriz) ----
feito = pega(MAT, 'O que está feito')
grupos = []
for bl in re.split(r'\n(?=### )', feito)[1:]:
    tt = re.match(r'### (.+)', bl).group(1).strip()
    h, rs = tabela(bl)
    grupos.append({'t': tt, 'head': h, 'rows': [{k: inline(v) for k, v in r.items()} for r in rs]})
rh, radar = tabela(pega(MAT, 'O que está no radar'))
secs.append({'t': 'Feito e radar', 'id': 'feito-e-radar', 'fonte': [fonte(MAT)], 'grupos': grupos,
             'radar_head': rh, 'radar': [{k: inline(v) for k, v in r.items()} for r in radar],
             'legenda': prosa(pega(MAT, 'A legenda'), MAT['pasta']),
             'leitura': prosa(pega(MAT, 'A leitura'), MAT['pasta'])})

# ---- A prova: a nota e o que corrigir ----
a1 = AUD['secs'][0]
nh, nrows = tabela(a1[1])
secs.append({'t': 'A nota', 'id': 'a-nota', 'fonte': [fonte(AUD)], 'titulo': a1[0].replace('A nota: ', ''),
             'head': nh, 'rows': [{k: inline(v) for k, v in r.items()} for r in nrows],
             'html': prosa(sem_tabela(a1[1]), AUD['pasta'])})
ca, corrigir = cartoes(pega(AUD, 'O que corrigir'), AUD['pasta'])
secs.append({'t': 'O que corrigir', 'id': 'o-que-corrigir', 'fonte': [fonte(AUD)], 'antes': ca, 'cards': corrigir})

# ---- As telas: para aprovar (o documento de aprovacao, app por app, sem resumir as tabelas) ----
APR = doc('funcional/APROVACAO_DAS_QUATRO_TELAS.md')


def chip_tipo(h):
    return re.sub(r'\[(fica|forma|texto|novo|sai)\]', lambda m: '<span class="tg tg-' + m.group(1) + '">' + m.group(1) + '</span>', h)


apr_intro = prosa(re.split(r'\n---', (PROJ / APR['rel']).read_text(encoding='utf-8').split('\n', 5)[5])[0], APR['pasta'])
r0_todo = pega(APR, '0.')
NL = chr(10)
r0, *leg0 = re.split(NL + '(?=### )', r0_todo)
rh0, rr0 = tabela(r0)
resumo = [{k: inline(v) for k, v in r.items()} for r in rr0]
iguais = chip_tipo(prosa(sem_tabela(r0), APR['pasta']))
_, perguntas = cartoes(pega(APR, '7.'), APR['pasta'])
s8 = pega(APR, '8.')
blocos8 = [b.strip() for b in re.split(NL + r'\s*' + NL, s8) if b.strip()]
tabs8 = [b for b in blocos8 if b.startswith('|')]
_, aprov = tabela(tabs8[0])
respostas = {r['#'].strip(): inline(r['Resposta']) for r in tabela(tabs8[1])[1]} if len(tabs8) > 1 else {}
for p in perguntas:
    if respostas.get(str(p['n'])):
        p['x'] = (p.get('x') or '') + '<p class="resp"><b>A resposta com que a V2 é feita:</b> ' + respostas[str(p['n'])] + '</p>'
aprovado_txt = prosa(NL.join(b for b in blocos8 if b.startswith('**Aprovado')), APR['pasta'])
depois_txt = prosa(NL.join(b for b in blocos8[blocos8.index(tabs8[-1]) + 1:] if not b.startswith('---')), APR['pasta']) if tabs8 else ''
# a decisao das versoes (a V1 fica, a V2 nasce ao lado)
DEC_REL = 'docs/decisoes/2026-11-26-as-telas-mudam-por-versao-a-v1-fica-a-v2-nasce-ao-lado.md'
dec_txt = (PROJ / DEC_REL).read_text(encoding='utf-8')
decisao = {'t': re.match(r'# (.+)', dec_txt).group(1).strip(), 'url': RAIZ + quote(DEC_REL), 'nome': DEC_REL,
           'h': prosa(re.search(r'## Decisão\n(.+?)(?=\n## )', dec_txt, re.S).group(1), 'docs/decisoes'),
           'pq': prosa(re.search(r'## Por quê\n(.+?)(?=\n## |\Z)', dec_txt, re.S).group(1), 'docs/decisoes')}
# os prints da V2, quando o DEV entregar: docs/evidencias/<data>-telas-v2/<o mesmo nome do print V1>
v2dir = sorted((PROJ / 'docs/evidencias').glob('*-telas-v2'))
v2nomes = sorted(f.name for f in v2dir[-1].glob('*.jpg')) if v2dir else []
# o prefixo do print V2 de cada app e o print V1 do mesmo dia (v1-<nome>.jpg); o topo vem primeiro
V2PREF = {'torre': ('torre-', 'v1-monitor.jpg'), 'guard': ('regras-', 'v1-regras.jpg'),
          'ias': ('ias-', 'v1-ias.jpg'), 'raiox': ('raiox-', 'v1-investigacao.jpg')}
v2de = lambda k: sorted((n for n in v2nomes if n.startswith(V2PREF[k][0])), key=lambda n: ('topo' not in n, n))
v1de = lambda k: [V2PREF[k][1]] if V2PREF[k][1] in v2nomes else []
launchpad = 'telas-v2/launchpad.jpg' if 'launchpad.jpg' in v2nomes else ''
# a conferencia da V2 (o paragrafo 9): a nota por app, o que melhorou e o que ajustar
try:
    s9 = pega(APR, '9.')
except StopIteration:
    s9 = ''
# o paragrafo 9 (2.0): 9.1 a tela, 9.2 o produto (P1 a P9), 9.3 o radar, 9.4 a ordem
s9_corpo = s9.split(NL + '---')[0]
s9_cab, *s9_subs = re.split(NL + '(?=### )', s9_corpo)
sub9 = {re.match(r'### (\S+)', b).group(1): re.sub(r'^### .+\n', '', b) for b in s9_subs}
tit9 = {re.match(r'### (\S+)', b).group(1): re.match(r'### (.+)', b).group(1).strip() for b in s9_subs}
m = re.search(r'\*\*O veredito:\*\*\s*(.+)', s9_cab)
veredito = inline(m.group(1).strip()[:1].upper() + m.group(1).strip()[1:]) if m else ''
fontes9 = prosa(re.sub(r'\*\*O veredito:\*\*.+', '', s9_cab), APR['pasta'])
conf9 = {}
if '9.1' in sub9:
    for r in tabela(sub9['9.1'])[1]:
        conf9[r['App'].strip()] = {'tela': r['Nota da tela'].strip(), 'pesa': inline(r['O que ainda pesa na tela'].strip())}
mp = re.search(r'\*\*A nota de produto:\*\*\s*([^\n]+)', sub9.get('9.2', ''))
nota_prod, era_prod = {}, {}
if mp:
    for par in mp.group(1).split('·'):
        mm = re.match(r'\s*(.+?)\s+([\d,]+)(?:\s*\(era ([\d,]+)\))?', par)
        if mm:
            nota_prod[mm.group(1).strip()] = mm.group(2)
            era_prod[mm.group(1).strip()] = mm.group(3) or ''
regua_head, regua = (tabela(sub9['9.2']) if '9.2' in sub9 else ([], []))
regua = [{k: inline(v) for k, v in r.items()} for r in regua]
prod_txt = prosa(sem_tabela(sub9.get('9.2', '')), APR['pasta'])
radar9 = prosa(sub9.get('9.3', ''), APR['pasta'])
# o paragrafo 9.5: as tres camadas do dado (o diagrama DEV -> QAS -> PRD) e o que a tela faz ao gravar, pelo mandante
t95 = sub9.get('9.5', '')
blocos95 = [b.strip() for b in re.split(NL + r'\s*' + NL, t95) if b.strip()]
tabs95 = [b for b in blocos95 if b.startswith('|')]
camadas, mandante = [], []
if tabs95:
    for r in tabela(tabs95[0])[1]:
        vj = r['Como viaja']
        tipo = 'fica' if re.match(r'\s*Não viaja', vj) else 'customizing' if 'customizing' in vj else 'workbench'
        camadas.append({'nome': re.sub(r'\*', '', r['Camada']).strip(), 'oque': inline(r['O que é']),
                        'tabelas': inline(r['As tabelas']), 'n': len(re.findall(r'`ZAIG_', r['As tabelas'])),
                        'viaja': inline(vj), 'tipo': tipo})
if len(tabs95) > 1:
    mandante = [{'m': inline(r['O mandante']), 'faz': inline(r['O que a tela faz ao gravar'])} for r in tabela(tabs95[1])[1]]
sem_tab95 = [b for b in blocos95 if not b.startswith('|')]
intro95 = prosa(sem_tab95[0], APR['pasta']) if sem_tab95 else ''
resto95 = prosa((NL + NL).join(b for b in sem_tab95[1:] if not b.startswith('**As três camadas') and not b.startswith('**Quando a pessoa')), APR['pasta'])
DEC2_REL = 'docs/decisoes/2026-11-27-o-produto-se-instala-em-cada-sistema-e-sobe-por-request-como.md'
d2 = (PROJ / DEC2_REL).read_text(encoding='utf-8')
m2 = re.search(r'(?m)^> (.+)', d2)
dec95 = {'t': re.match(r'# (.+)', d2).group(1).strip(), 'url': RAIZ + quote(DEC2_REL), 'nome': DEC2_REL,
         'frase': inline(m2.group(1).strip()) if m2 else ''}
t94 = sub9.get('9.4', '')
ult = list(re.finditer(r'(?m)^\d+\. ', t94))
corte = t94.find(NL + NL, ult[-1].start()) if ult else -1
t94_lista, t94_fim = (t94[:corte], t94[corte:]) if corte > 0 else (t94, '')
ordem_antes, ordem9 = cartoes(t94_lista, APR['pasta']) if t94 else ('', [])
ordem_fim = prosa(t94_fim, APR['pasta'])
falta9 = re.search(r'\*\*O que ainda falta da conferência de tela:\*\*', s9) is not None
# as tres notas de cada app (intuicao, UX e fundo) e a intuicao criterio a criterio, da Validacao
ITU = doc('funcional/INTUICAO_E_PRODUTO_DOS_APPS.md')
try:
    s3 = pega(ITU, '3.')
except StopIteration:
    s3 = ''
sub3 = {re.match(r'### (\S+)', b).group(1): re.sub(r'^### .+\n', '', b) for b in re.split(NL + '(?=### )', s3)[1:]} if s3 else {}
tit3 = {re.match(r'### (\S+)', b).group(1): re.match(r'### (.+)', b).group(1).strip() for b in re.split(NL + '(?=### )', s3)[1:]} if s3 else {}
notas3 = {}
if '3.2' in sub3:
    h32, r32 = tabela(sub3['3.2'])
    for r in r32:
        _nota = lambda v: (re.match(r'\s*\**([\d,]+)', v) or re.match('(.*)', v)).group(1).strip()
        _era = lambda v: (re.search(r'\(era ([\d,]+)\)', v) or [None, ''])[1]
        notas3[re.sub(r'\*', '', r[h32[0]]).strip()] = {'int': _nota(r[h32[1]]), 'ux': _nota(r[h32[2]]), 'fundo': _nota(r[h32[3]]),
                                                        'int_era': _era(r[h32[1]]), 'ux_era': _era(r[h32[2]]), 'fundo_era': _era(r[h32[3]])}
crit3_head, crit3 = [], []
if '3.3' in sub3:
    crit3_head, r33 = tabela(sub3['3.3'])
    for r in r33:
        linha = {'app': re.sub(r'\*', '', r[crit3_head[0]]).strip(), 'cel': [], 'pontos': re.sub(r'\*', '', r[crit3_head[-1]]).strip()}
        for h in crit3_head[1:-1]:
            v = r.get(h, '').strip()
            m3 = re.match(r'(\d)\s*:?\s*(.*)', v, re.S)
            linha['cel'].append({'n': m3.group(1) if m3 else '', 'x': inline(m3.group(2)) if m3 else inline(v)})
        crit3.append(linha)
_, sobe3 = cartoes(sub3.get('3.4', ''), ITU['pasta'])
regua3_txt = prosa(sub3.get('3.1', ''), ITU['pasta'])
leitura32 = prosa(sem_tabela(sub3.get('3.2', '')), ITU['pasta'])
nota3de = lambda key, nome: next((v for k, v in notas3.items() if any(c in k or k in c for c in CHAVE[key] + [nome.split(' ')[0]])), None)
CHAVE = {'torre': ['Torre'], 'guard': ['Guardrails'], 'ias': ['IA & Agentes', 'IA &amp; Agentes'], 'raiox': ['Raio-X']}
apps_apr = []
for i, (key, nome, hoje, imgs, n) in enumerate(TELAS):
    tt, corpo = APR['secs'][i + 1]
    intro, *subs = re.split(r'\n(?=### )', corpo)
    partes_app = []
    for sb in subs:
        st_ = re.match(r'### (.+)', sb).group(1).strip()
        partes_app.append({'t': st_, 'h': chip_tipo(prosa(re.sub(r'^### .+\n', '', sb), APR['pasta']))})
    linha = next((r for r in aprov if any(c in r['App'] for c in CHAVE[key]) or nome.split(' ')[0] in r['App']), {})
    marca = lambda c: '[x]' in c.lower()
    ok, aj = marca(linha.get('Aprovo', '')), linha.get('O ajuste', '')
    estado = 'Aprovado, em construção como V2' if ok and 'V2' in aj else ''
    c9 = next((v for k, v in conf9.items() if any(c in k for c in CHAVE[key])), None)
    kp = next((k for k in nota_prod if any(c in k or k in c for c in CHAVE[key] + [nome.split(' ')[0]])), '')
    np_, era_ = nota_prod.get(kp, ''), era_prod.get(kp, '')
    if c9:
        c9 = dict(c9, produto=np_, produto_era=era_)
        estado = 'Tela ' + c9['tela'] + (' · Produto ' + np_ + (' (era ' + era_ + ')' if era_ else '') if np_ else '')
    n3 = nota3de(key, nome)
    if n3:
        c9 = dict(c9 or {}, n3=n3)
        estado = 'Intuição ' + n3['int'] + ' · UX ' + n3['ux'] + ' · Fundo ' + n3['fundo']
    apps_apr.append({'key': key, 'titulo': tt, 'nome': nome, 'imgs': ['telas/' + x for x in imgs], 'estado': estado,
                     'v2imgs': ['telas-v2/' + x for x in v2de(key)], 'v1imgs': ['telas-v2/' + x for x in v1de(key)], 'conf': c9,
                     'intro': chip_tipo(prosa(intro, APR['pasta'])), 'partes': partes_app,
                     'perguntas': [p for p in perguntas if any(c in p['t'] for c in CHAVE[key])],
                     'aprov': {'Aprovo': marca(linha.get('Aprovo', '')), 'Aprovo com ajuste': marca(linha.get('Aprovo com ajuste', '')),
                               'Não aprovo': marca(linha.get('Não aprovo', '')), 'ajuste': inline(linha.get('O ajuste', ''))}})
secs.append({'t': 'Para aprovar', 'id': 'para-aprovar', 'fonte': [fonte(APR), {'url': decisao['url'], 'nome': DEC_REL, 'ver': '26/11/2026'}, {'url': RAIZ + quote(DEC2_REL), 'nome': DEC2_REL, 'ver': '27/11/2026'}],
             'intro': apr_intro, 'resumo_head': rh0, 'decisao': decisao, 'aprovado': aprovado_txt, 'launchpad': launchpad,
             'veredito': veredito, 'fontes9': fontes9, 'regua_head': regua_head, 'regua': regua, 'prod_txt': prod_txt,
             'ordem9': ordem9, 'ordem_antes': prosa(ordem_antes, APR['pasta']), 'ordem_fim': ordem_fim, 'radar9': radar9, 'camadas': camadas, 'mandante': mandante, 'intro95': intro95, 'resto95': resto95, 'dec95': dec95, 'tit9': tit9, 'depois': depois_txt,
             'resumo': resumo, 'iguais': iguais, 'apps': apps_apr,
             'html': quadro('A legenda dos tipos e de onde vêm os motivos', chip_tipo(prosa(NL.join(leg0).replace('### ', '#### '), APR['pasta'])))
             + quadro('Do que depende', prosa(pega(APR, '5.'), APR['pasta']))
             + quadro('Como a Validação aceita, por app, no S/4', prosa(pega(APR, '6.'), APR['pasta']))
             + quadro('Todas as perguntas que só você responde', prosa(pega(APR, '7.'), APR['pasta']))
             + quadro('A aprovação inteira e as respostas do §7 (o §8 do documento)', prosa(s8, APR['pasta']))
             + quadro('A conferência da V2, inteira (o §9 do documento)', prosa(s9_corpo, APR['pasta']))})


# ---- As telas: a intuicao (o estudo de 27/11: ver e entender sem texto que explique) ----
INT = doc('docs/UX_ESTUDO_INTUICAO.md')
i_ante1, i_achados = cartoes(pega(INT, '1.'), INT['pasta'])
i1 = pega(INT, '1.')
i_conseq = prosa(i1[i1.find('**A consequência'):], INT['pasta']) if '**A consequência' in i1 else ''
gh, gr = tabela(pega(INT, '2.'))
gestos = [{k: inline(v) for k, v in r.items()} for r in gr]
g_resto = prosa(sem_tabela(pega(INT, '2.')).split(NL + NL, 1)[-1], INT['pasta'])
_, porques = cartoes(pega(INT, '3.'), INT['pasta'])
rh_, rr_ = tabela(pega(INT, '5.'))
regua_i = [{k: inline(v) for k, v in r.items()} for r in rr_]
r5 = pega(INT, '5.')
r5_antes = prosa(r5.split(NL + '|', 1)[0], INT['pasta'])
r5_depois = prosa(sem_tabela(r5[r5.rfind('|') + 1:]), INT['pasta'])
hh_, hr_ = tabela(pega(INT, '6.'))
hipoteses = [{k: inline(v) for k, v in r.items()} for r in hr_]
# o estudo profundo da Validacao (27/11): a resposta direta, as oito coisas e o que muda na regua
PRO = doc('docs/UX_ESTUDO_INTUICAO_PROFUNDO.md')
try:
    rd = pega(PRO, 'Resposta direta').split(NL + '---')[0]
except StopIteration:
    rd = ''
rd_partes = re.split(NL + r'(?=\*\*[^*\n]+\*\*\s*' + NL + ')', rd) if rd else []
pro_resp = prosa(rd_partes[0], PRO['pasta']) if rd_partes else ''
pro_oito, pro_muda_h, pro_muda = [], [], []
for parte in rd_partes[1:]:
    tt = re.match(r'\*\*([^*]+)\*\*', parte).group(1)
    hh, rr = tabela(parte)
    rr = [{k: inline(v) for k, v in r.items()} for r in rr]
    if 'oito' in tt.lower():
        pro_oito = [{'n': r[hh[0]], 'f': r[hh[1]], 'e': r[hh[2]]} for r in rr]
    elif 'régua' in tt.lower():
        pro_muda_h, pro_muda = hh, rr
def pro_quadro(ini, tit):
    try:
        return quadro(tit, prosa(pega(PRO, ini).split(NL + '---')[0], PRO['pasta']))
    except StopIteration:
        return ''
pro_html = pro_quadro('8.', 'A régua critério a critério e os três critérios novos (o §8 do estudo profundo)') + pro_quadro('9.', 'O que o estudo profundo faz com o estudo 1.0 (o §9)') + pro_quadro('5.', 'Onde as fontes discordam (o §5)')
pro_cab = re.split(NL + '## ', (PROJ / PRO['rel']).read_text(encoding='utf-8'), 1)[0]
pro_marcas = prosa(pro_cab[pro_cab.find('| Marca'):].split(NL + '---')[0], PRO['pasta']) if '| Marca' in pro_cab else ''
secs.append({'t': 'A intuição', 'id': 'a-intuicao', 'fonte': [fonte(PRO), fonte(INT)],
             'intro': prosa(re.split(r'\n## ', (PROJ / INT['rel']).read_text(encoding='utf-8'), 1)[0].split(NL, 4)[-1], INT['pasta']),
             'achados': i_achados, 'conseq': i_conseq, 'gestos_head': gh, 'gestos': gestos, 'g_resto': g_resto,
             'porques': porques, 'regua_head': rh_, 'regua': regua_i, 'r5_antes': r5_antes, 'r5_depois': r5_depois,
             'hip_head': hh_, 'hipoteses': hipoteses,
             'notas3': [dict(v, app=k) for k, v in notas3.items()], 'crit3_head': crit3_head, 'crit3': crit3, 'sobe3': sobe3,
             'regua3': regua3_txt, 'leitura32': leitura32, 'tit3': tit3, 'itu_fonte': fonte(ITU),
             'pro_t': re.match(r'# (.+)', (PROJ / PRO['rel']).read_text(encoding='utf-8')).group(1).strip(), 'pro_fonte': fonte(PRO),
             'pro_resp': pro_resp, 'pro_oito': pro_oito, 'pro_muda_h': pro_muda_h, 'pro_muda': pro_muda, 'pro_html': pro_html, 'pro_marcas': pro_marcas,
             'html': quadro('O Fiori: onde ajuda e onde puxa contra', prosa(pega(INT, '4.'), INT['pasta']))
             + quadro('O que não achei', prosa(pega(INT, '7.'), INT['pasta']))})


# ---- O produto: onde rodam os agentes (AGENTES_ONDE_RODAM) ----
OND = doc('docs/AGENTES_ONDE_RODAM.md')
_, ond_resp = cartoes(pega(OND, 'Resposta direta'), OND['pasta'])
o2 = pega(OND, '2.')
ond_h, ond_rows = tabela(o2)
ond_rows = [{k: inline(v) for k, v in r.items()} for r in ond_rows]
o3 = pega(OND, '3.')
o3_passos = o3.split(NL + '**Os seis agentes')[0]
_, ond_passos = cartoes(o3_passos, OND['pasta'])
o3_resto = o3[len(o3_passos):]
ond_ag_h, ond_ag = tabela(o3_resto)
ond_ag = [{k: inline(v) for k, v in r.items()} for r in ond_ag]
o3_conc = sem_tabela(o3_resto.split(NL + '**A concorrência')[1]) if (NL + '**A concorrência') in o3_resto else ''
secs.append({'t': 'Onde rodam os agentes', 'id': 'onde-rodam', 'fonte': [fonte(OND)],
             'resp': ond_resp, 'cam_h': ond_h, 'cam': ond_rows, 'passos': ond_passos,
             'ag_h': ond_ag_h, 'ag': ond_ag,
             'html': quadro('A concorrência no Revisor de acessos', prosa('**A concorrência' + o3_conc, OND['pasta']) if o3_conc else '')
             + quadro('A rede: por que chamar de fora é difícil (o §1)', prosa(pega(OND, '1.'), OND['pasta']))
             + quadro('A IA: qual modelo e por onde (o §4)', prosa(pega(OND, '4.'), OND['pasta']))
             + quadro('A RIEVO agora: o laboratório (o §5)', prosa(pega(OND, '5.'), OND['pasta']))
             + quadro('O que muda no que eu disse e no que construímos (o §6)', prosa(pega(OND, '6.'), OND['pasta']), True)
             + quadro('Os riscos e o que não achei (o §7)', prosa(pega(OND, '7.'), OND['pasta']))
             + quadro('As perguntas para o Renato (o §8)', prosa(pega(OND, '8.'), OND['pasta']), True)})


# ---- O produto: a Central de agentes, por dentro (AGENTES_A_CENTRAL 2.0): o documento inteiro, seção por seção ----
CEN = doc('docs/AGENTES_A_CENTRAL.md')
cen_secs = [{'t': tt, 'id': 'cen-' + str(k), 'h': prosa(b, CEN['pasta'])} for k, (tt, b) in enumerate(CEN['secs'])]
secs.append({'t': 'A Central de agentes', 'id': 'a-central', 'fonte': [fonte(CEN)], 'cen': cen_secs})
