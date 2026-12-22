"""Give every failed check a probable cause and write failures.csv and cats.json."""
import sys,csv,re,datetime,collections as C
from audit import *; from text import *; from extract import *
Z=load()
def enact(c):
    l=lines(raw(Z[c])); s=next((i for i,x in enumerate(l) if ENL.match(x)),0); e=next((i for i in range(s,len(l)) if DONE.match(l[i])),len(l)); return l[s:e]
day=lambda d:datetime.date(d//10000,d//100%100,d%100)
def gap(a,b):
    try: return (day(b)-day(a)).days
    except ValueError: return None
citers=C.defaultdict(set)
for c,a in A.items():
    for q in a['cites']: citers[q].add(c)
alt=lambda q:[k*10**9+q%10**9 for k in range(1,6) if k!=q//10**9 and k*10**9+q%10**9 in reg]
def cls(c,i):
    a=A[c]; n=[k//100 for k in a['arts'] if k%100==0]; mx=max(n or [0])
    if i==0:
        T=' \n '.join(enact(c)); miss=[m for m in range(1,mx) if m not in n]
        if miss and all(re.search(r'(?i:\barticle) %d\b(?! ?[(,]| (?:of|and|or|to|shall|is|are|in|OF|AND|SHALL)\b)'%m,T) for m in miss): return 'encoder: heading is in the text but was not recognised',f'missing {miss[:5]}'
        if miss: 
            if len(miss)>3 or mx>len(n)+3: return 'unclear: stray high article number (often quoted text of another act)',f'{n[:12]}'
            return 'gap: no heading with that number in the digitised text',f'missing {miss[:5]}'
        d=sorted({m for m in n if n.count(m)>1})
        if d: return 'duplicate: same article number used twice',f'repeated {d[:5]}'
        return 'order: numbers present but out of order, or lettered article',f'{n[:12]}'
    if i==1:
        k,p=[(k//100,p) for k,p in zip(a['arts'],a['paras']) if not outline(p)][0]
        T=enact(c); s=next((j for j,x in enumerate(T) if re.match(r'(?i)article %d\b'%k,x)),0); e=next((j for j in range(s+1,len(T)) if re.match(r'(?i)article %d\b'%(k+1),T[j])),len(T)); t=' \n '.join(T[s:e])
        miss=[m for m in range(1,max(p)) if m not in p]; det=f'Article {k}: {p[:12]}'
        if not miss: return ('duplicate: same paragraph number used twice' if len(set(p))<len(p) else 'order: paragraph numbers out of order'),det
        if any(re.search(r'(?<![\d.,])%d\s?\.(?!\d)'%m,t) for m in miss): return 'encoder: number is in the text but was not recognised as a paragraph',det
        if miss==[1]: return 'first paragraph carries no number',det
        return 'gap: paragraph number absent from the digitised text',det
    if i==2:
        r=[r for r in X[c]['refs'] if r[0]*100 not in a['arts']]; m=r[0][0]; det=f'Article {m}: …{r[0][2][30:110]}…'
        if m<=mx: return 'knock-on: the article referred to is itself missing from the numbering',det
        if re.search(r'Article %d( |$)(?!\()'%m,r[0][2]) and re.search(r'Article %d(\s*$| \d+\. [A-Z]| [A-Z][a-z])'%m,r[0][2]): return 'encoder: heading glued to preceding text',det
        if m>=30 and m>mx+10: return 'number fits the Treaties or a parent act that the sentence does not name',det
        return 'points past the last article of the act',det
    if i==3:
        P=dict(reversed(list(zip(a['arts'],a['units'])))); r=[r for r in X[c]['refs'] if r[1] and r[0]*100 in P and r[1] not in P[r[0]*100]]
        u=P[r[0][0]*100]; det=f'Article {r[0][0]}({r[0][1]}); numbered units {u[:12]}'
        if not u: return 'the article has no numbered paragraphs or points',det
        if r[0][1]>max(u): return 'points past the last paragraph',det
        return 'paragraph number missing inside the article',det
    if i==4:
        b=[(q,t) for q,t in X[c]['cites'] if q in a['cites'] and q not in reg]; own=(a['key'] or 0)//10**5%10**4
        fut=[x for x in b if x[0]//10**5%10**4>own+1]
        if fut: return 'impossible: cites an act numbered in a later year',fut[0][1]
        k=[x for x in b if alt(x[0])]
        rare=[x for x in b if len(citers[x[0]])<3 and not alt(x[0])]
        if rare: return 'no act with that number (cited by at most 2 acts: misprint or missing record)',rare[0][1]
        if k: return 'number exists only as a different type of act',k[0][1]
        return 'reference data gap: 3 or more acts cite it, but the metadata lacks it',b[0][1]
    if i==5:
        b=[(q,t,reg[q]) for q,t in X[c]['cites'] if q in a['cites'] and reg.get(q,0)>a['adopted']]; q,t,d=max(b,key=lambda x:x[2]); g=gap(a['adopted'],d); det=f'{t} adopted {d}, citing act {a["adopted"]}'
        if a['signed'] and a['signed']>=d: return 'metadata adoption date is too early (signature date is consistent)',det
        if g is not None and g<=366: return 'cited act adopted up to a year later (companion or forthcoming act)',det
        return 'impossible: cited act adopted more than a year later',det
    if i==6: return 'term defined twice in one article',str([x for x in why(c,6) if x][0][:2])
    det=f'adopted {a["adopted"]}, signed {a["signed"]}, in force {a["f1"]}, valid until {a["end"]}'
    if i==7:
        g=gap(a['adopted'],a['signed']); 
        if g is None: return 'impossible calendar date in the signature line',det
        if abs(g)==1: return 'one day apart',det
        if a['adopted']%10000==a['signed']%10000: return 'same day and month, different year',det
        return ('2 to 31 days apart' if abs(g)<=31 else 'more than 31 days apart'),det
    if i==8: return ('expired before it was adopted' if a['end']<(a['adopted'] or 0) else 'expired after adoption but before entry into force'),det
    g=gap(a['f1'],a['adopted']); return ('takes effect up to 31 days before adoption' if g<=31 else '32 to 366 days before adoption' if g<=366 else 'more than a year before adoption'),det
if __name__=='__main__':
    rows=[]; S1=C.defaultdict(C.Counter)
    for c in V:
        for i in range(10):
            if V[c][i]==2: k,d=cls(c,i); rows.append((c,PROPS[i],k,d)); S1[PROPS[i]][k]+=1
    csv.writer(open(S+'failures.csv','w',newline='')).writerows([('celex','property','category','detail')]+rows)
    json.dump(S1,open(S+'cats.json','w'),indent=1)
    for p in PROPS: print(p,sum(S1[p].values())); [print('   ',n,k) for k,n in S1[p].most_common()]
    D=[r for r in rows if r[1]!='notRetroactive']; print('acts with >=1 non-retro failure',len({r[0] for r in D}),'failures',len(D))
    print('acts with text & articles',sum(bool(a['arts']) for a in A.values()),'amending',sum(a.get('amending') for a in A.values()),'cites',sum(len(a['cites']) for a in A.values()),'pre71',sum(a['old'] for a in A.values()),'refs',sum(len(a['refs']) for a in A.values()),'articles',sum(len(a['arts']) for a in A.values()))
