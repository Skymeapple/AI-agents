"""Structure of one act: articles, paragraphs, references, citations, definitions."""
import re
KIND={'R':1,'D':2,'L':3,'S':4,'H':5}
def key(k,y,n): return KIND[k]*10**9+y*10**5+n
OWN=re.compile(r'^(?:(sole|single|only) article|article ?(?:(\d+)|(?<= )(one|i))(?: ?([a-z]))?)\s*\.?$',re.I)
INL=re.compile(r'^(?i:article|art\.) (\d+)\s*[.:]?\s+(?=[A-Z0-9‘\'"“])(?!\d+ ?\()(?!(?:OF|SHALL|IS|ARE|AND|OR|TO|HAS|MAY|IN|THEREOF)\b)')
SPLIT=re.compile(r'^(.{0,200}\b(?:REGULATION|DIRECTIVE|DECISION|FOLLOWS|(?i:adopted this (?:regulation|directive|decision)))\s*:)\s+(?=(?:(?i:sole )?(?i:article))\b)')
GLUE=re.compile(r'(?<=[.;:/\'’])\s+(?=(?:Article|ARTICLE) \d{1,3}\s*(?:$|[A-Z][a-z]|\d+\s?\. [A-Z]))|\s+(?=(?:Article|ARTICLE) \d{1,3} 1\s?\. [A-Z])|(?<=[\d%)])\s+(?=ARTICLE \d{1,3}$)|(?<=[.;:])\s+(?=\d{1,2}\. [A-Z][a-z])')
ENL=re.compile(r'^\W*(?:has|have|hereby)\b.{0,60}\b(?:adopted|decided|decides|adopts|agreed)\b',re.I)
OPENQ='‘“"\'„«`´'; CLOSE=re.compile(r'[’”"\'`»“]\s*[;.,]?\s*(?:and|or)?\s*[;.,]?$')
PARA=re.compile(r'^(\d{1,3})\s?\.(?:\s+(?=[A-Z‘“"\'(])|$)')
DONE=re.compile(r'^done (?:at|in)\b',re.I)
ENACT=re.compile(r'\b(ha(?:s|ve) (?:adopted|decided|agreed)|hereby (?:decides?|adopts?)|adopted this)\b',re.I)
MON={m:i+1 for i,m in enumerate('january february march april may june july august september october november december'.split())}
DATE=re.compile(r'(\d{1,2})(?:st|nd|rd|th)?\s+('+'|'.join(MON)+r')\s+((?:19|20)\d\d)\b',re.I)
Y=lambda s:int(s) if len(s)==4 else 1900+int(s)
COM=r'(?:EEC|EC|EU|EURATOM|ECSC|CFSP|JHA|PESC)'
C1=re.compile(r'\(\s*('+COM+r'(?:\s*,\s*'+COM+r')*)\s*\)\s*No\.?\s*(\d{1,4})\s*/\s*(\d{4}|\d{2})\b(?!\s*/\s*\d)',re.I)
C2=re.compile(r'\(\s*(?:EU|CFSP)(?:\s*,\s*\w+)*\s*\)\s*(20(?:1[5-9]|2\d))\s*/\s*(\d{1,4})\b')
C3=re.compile(r'\b(Directives?|Decisions?)\s+(?:No\s+)?((?:19|20)?\d\d)\s*/\s*(\d{1,4})\s*/\s*('+COM+r')\b',re.I)
C4=re.compile(r'\bDecision\s+No\s+(\d{1,4})\s*/\s*((?:19|20)\d\d|\d\d(?=\s*/\s*ECSC))\s*/\s*('+COM+r')\b',re.I)
ACTW=re.compile(r'(regulations?|directives?|decisions?|recommendations?|position|action|opinion)\W*(?:\w+\W+){0,1}$',re.I)
OTHER=re.compile(r'\b(treaty|treaties|agreement|convention|protocol|statute|regulations?|directives?|decisions?|staff|charter|accession|TFEU|TEU|law|code|rules?|annex|appendix|financial|guideline|same|that|former|latter|basic|said|act|scheme|contract|statutes|GATT|joint)\b',re.I)
REF=re.compile(r'\bArticles? (\d{1,3})(?![\d/])( ?[a-z](?![a-z]))?(?: ?\((\d{1,2})\))?')
THIS=re.compile(r'^[^.;]{0,60}? of this (Regulation|Directive|Decision)\b')
DEF=re.compile(r'^(?:\(?[a-z0-9]{1,4}[).]\s*)?[‘“"\']([^‘’“”"]{2,120}?)[’”"\']\s*(?:\([^)]*\)\s*)?,?\s*(?:shall mean|means?)\b',re.I)

POINT=re.compile(r'^\((\d{1,3})\)(?:\s|$)')
LIST=re.compile(r'^(?:[\s,()]|and\b|or\b|to\b|Articles?\b|\d+[a-z]?\b|\([a-z0-9]{1,4}\))*')
AMD=re.compile(r'\b(deleted|replaced|inserted|added|amended|substituted|read as follows|reads as follows)\b',re.I)
CONT=re.compile(r'^(?:[a-z]{2,}|[,;.)]|\(\w{1,3}\)\s*(?:[(,;.]|(?:of|to|and|or|shall|is|are|in)\b))')
BROKEN=re.compile(r'\b(?:in|of|to|by|under|with|and|or|from|the|pursuant|see|for)$')
AMI=re.compile(r'\b(?:is|are|shall be|be|as)\s+(?:hereby\s+)?(?:deleted|replaced|inserted|added|amended|substituted|repealed)\b|\bread(?:s)? as follows\b|\bfollowing .{0,60}\b(?:inserted|added)\b',re.I)

def cites(t):
    out=[]
    def add(m,k,y,n):
        if 1950<y<2030 and n>0: out.append((key(k,y,n),m.start(),m.group(0)))
    for m in C1.finditer(t):
        p=ACTW.search(t[max(0,m.start()-40):m.start()]); w=(p.group(1).lower() if p else 'regulation')
        if w[0]=='r' and not w.startswith('rec'): add(m,'R',Y(m[3]),int(m[2]))
        elif w.startswith('dec'): add(m,'D',Y(m[3]),int(m[2]))
    for m in C2.finditer(t):
        p=ACTW.search(t[max(0,m.start()-40):m.start()]); w=p.group(1).lower() if p else ''
        k={'reg':'R','dir':'L','dec':'D'}.get(w[:3])
        if k: add(m,k,int(m[1]),int(m[2]))
    for m in C3.finditer(t):
        if m[4].upper()=='ECSC' and re.search(r'\bNo\b',m[0],re.I): continue
        b=t[max(0,m.start()-12):m.start()].lower()
        if 'framework' in b: continue
        add(m,'L' if m[1][:2].lower()=='di' else 'D',Y(m[2]),int(m[3]))
    for m in C4.finditer(t): add(m,'S' if m[3].upper()=='ECSC' else 'D',Y(m[2]),int(m[1]))
    return out

def opens(l):
    if l[0] not in OPENQ: return False
    if CLOSE.search(l) and len(l)>2: return False
    if l[0] in '‘“„«':
        body=re.sub(r'(?<=\w)’(?=\w)','',l)
        return len(re.findall('[‘“„«]',body))>len(re.findall('[’”»]',body))
    return len(re.findall(r'(?<!\w)["\'`](?=\w)|(?<=\w)["\'`](?!\w)',l))%2==1

def quoted(L):
    """Flag lines inside a quoted block; an unclosed quote covers only its first line."""
    q=[False]*len(L);i=0
    while i<len(L):
        l=L[i]
        if l[0] in OPENQ:
            q[i]=not DEF.match(l)
            if opens(l) or (len(l)<=2):
                j=i+1
                while j<len(L) and not CLOSE.search(L[j]): j+=1
                if j<len(L):
                    for t in range(i,j+1): q[t]=True
                    i=j
        i+=1
    return q

def act(L,celex,title):
    L=[y for l in L for y in (SPLIT.sub(lambda m:m[1]+'\n',l,count=1).split('\n'))]
    L=[y for l in L for y in GLUE.sub('\n',l).split('\n') if y.strip()]
    L=[l.strip() for l in L]
    head=[OWN.match(l) or INL.match(l) for l in L]
    # "Article 5" alone on a line can be a reference broken across lines
    for i,h in enumerate(head):
        if h and h.re is OWN and ((i+1<len(L) and CONT.match(L[i+1])) or (i and BROKEN.search(L[i-1]))): head[i]=None
    s0=next((i for i,l in enumerate(L) if ENL.match(l) and len(l)<300),None)
    if s0 is None: s0=next((i for i,l in enumerate(L) if ENACT.search(l) and len(l)<300),None)
    st=next((i for i in range(s0 or 0,len(L)) if head[i]),None)
    if st is None and s0 is not None: st=next((i for i in range(len(L)) if head[i]),None)
    r=dict(arts=[],paras=[],units=[],amending=False,refs=[],cites=[],defs=[],done=0,ev=[])
    end=next((i for i in range((st if st is not None else 0),len(L)) if DONE.match(L[i])),None)
    if end is not None:
        m=DATE.search(' '.join(L[end:end+2])[:140].replace(' ,',','))
        if m: r['done']=int(m[3])*10000+MON[m[2].lower()]*100+int(m[1])
    if end is None: 
        end=next((i for i in range((st or 0)+1,len(L)) if re.match(r'annex\b',L[i],re.I)),len(L)) if st is not None else len(L)
    for k,p,x in cites('\n'.join(L[:end])): 
        r['cites'].append((k,x))
    if st is None: return r
    B=L[st:end]; q=quoted(B); H=head[st:end]
    amend=bool(re.search(r'\b(amend|correct|repeal|replac|modif|adapt|derogat|supplement|extend|suspend|corrigend)',title,re.I))
    # paragraphs and references are only judged in articles that do not amend other acts
    amact=bool(re.search(r'(?<!and )(?<!, )\b(amend|correct|corrigend|modif|adapt|extend|prolong)',title,re.I)); r['amending']=amact
    art_of=[];z=-1
    # charitable reading: accept the next expected heading even inside a quotation,
    # and drop headings that a quotation or an amendment explains
    keep=[False]*len(B); want=1; last=0
    def num(h):
        if h.re is OWN: return (1 if (h[1] or h[3]) else int(h[2])),(ord(h[4].lower())-96 if h[4] else 0)
        return int(h[1]),0
    for i,h in enumerate(H):
        if not h: continue
        n,x=num(h)
        if (n,x)==(want,0): keep[i]=True; want+=1; last=i; continue
        ctx=amend or any(AMD.search(l) for l in B[last:i])
        later=any(h2 and num(h2)==(want,0) for h2 in H[i+1:])
        if not q[i] and not (ctx and (x or n<want or later)): keep[i]=True
    for i in range(len(B)): z+=keep[i]; art_of.append(z)
    amarts={art_of[i] for i,l in enumerate(B) if AMI.search(l)}
    for i,(l,isq,h) in enumerate(zip(B,q,H)):
        if h and not keep[i]: continue
        if isq and not h: continue
        if h:
            n,sfx=num(h); rest='' if h.re is OWN else l[h.end():]
            r['arts'].append((n,sfx)); r['paras'].append([]); r['units'].append([]); r['defs'].append([]); l=rest
            if not l: continue
        if not r['arts']: continue
        m=re.match(r'^(\d{1,3})\s?\.',l) or POINT.match(l)
        if m: r['units'][-1].append(int(m[1]))
        if amact or art_of[i] in amarts:
            m=DEF.match(l)
            if m: r['defs'][-1].append(re.sub(r'\W+',' ',m[1].lower()).strip())
            continue
        m=PARA.match(l)
        if m: r['paras'][-1].append(int(m[1]))
        m=DEF.match(l)
        if m: r['defs'][-1].append(re.sub(r'\W+',' ',m[1].lower()).strip())
        up=l
        ms=list(REF.finditer(up))
        for m in ms:
            if m[2]: continue
            tail=up[m.end():m.end()+160]; this=THIS.match(tail)
            if this and re.search(r'\b(Regulation|Directive|Decision|Treaty)\b',tail[:this.start(1)]): this=None
            rest=tail[LIST.match(tail).end():]
            if this and re.search(r'TFEU|TEU|EC\b|Article',tail[:this.end()]): this=None
            if not this and (OTHER.search(up) or re.match(r'(of|thereof|TFEU|TEU|EC)\b',rest)): continue
            r['refs'].append((int(m[1]),int(m[3] or 0),up[max(0,m.start()-60):m.end()+60]))
    return r
