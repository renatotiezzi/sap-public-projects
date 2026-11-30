# Monta mapa.html a partir do docs/ROADMAP.md, dos .md das telas e da prova (paginas_extra.py) e da casca shell6.html; o desenho: DESENHO_DA_PAGINA.md.
# Cada secao ## vira uma pagina; a primeira tabela de cada secao vira o desenho da pagina
# (as linhas vao em JSON), e o resto do texto vai em HTML abaixo do desenho.
import json, pathlib, re, unicodedata
from urllib.parse import urljoin, quote
import markdown

aqui = pathlib.Path(__file__).parent
md = (aqui.parent.parent / 'docs' / 'ROADMAP.md').read_text(encoding='utf-8')
RAIZ = 'https://github.com/renatotiezzi/SAP-GIT/blob/main/' + quote('RIEVO/AI Governance for SAP') + '/'
BASE = RAIZ + 'docs/'

def links(html, BASE=BASE):
    def troca(m):
        href = m.group(1)
        if re.match(r'^(https?:|#|mailto:)', href):
            return m.group(0)
        return 'href="' + urljoin(BASE, quote(href, safe='/#.-_')) + '"'
    html = re.sub(r'href="([^"]+)"', troca, html)
    return html.replace('<a href="http', '<a target="_blank" rel="noopener" href="http')

def inline(txt):
    h = markdown.markdown(txt.strip())
    h = re.sub(r'^<p>|</p>$', '', h)
    return links(h)

def slug(t):
    t = unicodedata.normalize('NFD', t).encode('ascii', 'ignore').decode().lower()
    return re.sub(r'[^a-z0-9]+', '-', t).strip('-')

def celulas(linha):
    return [c.strip() for c in linha.strip().strip('|').split('|')]

partes = re.split(r'\n(?=## )', md)
cabeca = partes.pop(0)
ver = re.search(r'Versão[^\n]+', cabeca).group(0)
m = re.search(r'Nota do produto: ([^\n]+)', cabeca)
nota = inline(m.group(1)) if m else ''
secs = []
for p in partes:
    t = re.match(r'## (.+)', p).group(1).strip()
    if t.startswith('Histórico'):
        continue
    corpo = re.sub(r'^## .+\n', '', p)
    linhas = corpo.split('\n')
    # todas as tabelas da secao viram dados (tabs); o texto antes da primeira e o texto depois delas viram HTML
    tabs, antes_l, depois_l, i = [], [], [], 0
    while i < len(linhas):
        if linhas[i].startswith('|'):
            j = i
            while j < len(linhas) and linhas[j].startswith('|'):
                j += 1
            bloco = linhas[i:j]
            h = celulas(bloco[0])
            tabs.append({'head': h, 'rows': [dict(zip(h, [inline(c) for c in celulas(l)])) for l in bloco[2:]]})
            i = j
            continue
        (antes_l if not tabs else depois_l).append(linhas[i])
        i += 1
    head = tabs[0]['head'] if tabs else []
    rows = tabs[0]['rows'] if tabs else []
    antes, depois = '\n'.join(antes_l), '\n'.join(depois_l)
    # o Python-Markdown so reconhece a lista com uma linha em branco antes dela
    lista = lambda s: re.sub(r'(?m)^((?!\s*[-*] |\s*$).+)\n(\s*[-*] )', r'\1\n\n\2', s)
    md_html = lambda s: links(markdown.markdown(lista(s), extensions=['tables'])) if s.strip() else ''
    secs.append({'t': t, 'id': slug(t), 'head': head, 'rows': rows, 'tabs': tabs,
                 'antes': md_html(antes), 'depois': md_html(depois)})

# as paginas da experiencia e da prova, lidas dos .md de cada assunto
exec((aqui / 'paginas_extra.py').read_text(encoding='utf-8'))

shell = (aqui / 'shell6.html').read_text(encoding='utf-8')
shell = shell.replace('/*MAQ*/', (aqui / 'maquetes' / 'estilo.css').read_text(encoding='utf-8'))
dados = json.dumps({'ver': ver, 'nota': nota, 'secs': secs}, ensure_ascii=False).replace('</', '<' + chr(92) + '/')
html = shell.replace('/*DATA*/null', dados)
(aqui / 'mapa.html').write_text(html, encoding='utf-8')
print('ok', len(html), [(s['id'], len(s.get('rows', s.get('telas', [])))) for s in secs])
