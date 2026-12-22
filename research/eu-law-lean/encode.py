"""Turn the extracted structure into Lean input files and predict each verdict."""
import sys,json,collections as C
from run_extract import meta,S; from extract import key,KIND
PROPS='articlesConsecutive paragraphsOrdered articleRefsResolve paragraphRefsResolve citationsResolve citationsNotFuture termsUnique signatureMatches forceBeforeExpiry notRetroactive'.split()
def ckey(c):
    c=c.split('(')[0]
    try: return key(c[5],int(c[1:5]),int(c[6:]))
    except Exception: return None
# a restart at 1 opens a level instead of clearing the stack
def outline(p):
    st=[]
    for x in p:
        for i in range(len(st)-1,-1,-1):
            if st[i]==x-1: st=st[:i]+[x]; break
        else:
            if x!=1: return False
            st=st+[1]
    return True
def build():
    M=meta(); X={}
    for l in open(S+'ext.jsonl'): c,r=json.loads(l); X[c]=r
    for c in X: M.setdefault(c,dict(adopt=[],inf=[],end=[],title='',fmt='html',nometa=1))
    reg={}
    for c,m in sorted(M.items()):
        k=ckey(c)
        if k is None: continue
        d=min(m['adopt']) if m['adopt'] else X.get(c,{}).get('done',0)
        if k not in reg or '(' not in c: reg[k]=d
    ids={}; A={}
    for c,m in sorted(M.items()):
        x=X.get(c,{}); k=ckey(c)
        # dates before 1950 are placeholders in the source metadata (1001-01-01, 1002-02-02)
        m={q:([d for d in v if d>19500000] if q in('adopt','inf','end') else v) for q,v in m.items()}
        a=dict(key=k or 0,adopted=min(m['adopt']) if m['adopt'] else x.get('done',0),signed=x.get('done',0),f1=min(m['inf']) if m['inf'] else 0,f2=max(m['inf']) if m['inf'] else 0,end=max(m['end']) if m['end'] else 0)
        a['arts']=[n*100+s for n,s in x.get('arts',[])]; a['paras']=x.get('paras',[]); a['units']=x.get('units',[]); a['amending']=x.get('amending',False)
        a['refs']=sorted({(n,p) for n,p,_ in x.get('refs',[])})
        a['cites']=sorted({q for q,_ in x.get('cites',[]) if q!=k and 1971<=q//10**5%10**4<=2022})
        a['old']=len({q for q,_ in x.get('cites',[]) if q//10**5%10**4<1971})
        a['terms']=[[ids.setdefault(t,len(ids)+1) for t in d] for d in x.get('defs',[]) if d]
        A[c]=a
    return M,X,reg,A,ids
def verdicts(a,reg):
    arts=a['arts']; S_=set(arts); P={}
    for n,p in zip(arts,a['units']): P.setdefault(n,p)
    f=lambda app,ok:0 if not app else 1 if ok else 2
    ad=a['adopted']
    return [f(arts,arts==[100*(i+1) for i in range(len(arts))]),f(any(a['paras']),all(map(outline,a['paras']))),
     f(a['refs'],all(n*100 in S_ for n,_ in a['refs'])),
     f(any(p for _,p in a['refs']),all(p==0 or n*100 not in S_ or p in P[n*100] for n,p in a['refs'])),
     f(a['cites'],all(c in reg for c in a['cites'])),f(a['cites'] and ad,all(reg.get(c,0)<=ad for c in a['cites'])),
     f(a['terms'],all(len(set(t))==len(t) for t in a['terms'])),f(a['signed'] and ad,a['signed']==ad),
     f(a['f1'] and a['end'],a['f1']<=a['end']),f(a['f1'] and ad,ad<=a['f1'])]
if __name__=='__main__':
    M,X,reg,A,ids=build(); V={c:verdicts(a,reg) for c,a in A.items()}
    open(S+'lean/registry.txt','w').write('\n'.join(f'{k} {d}' for k,d in sorted(reg.items())))
    J=' '.join; N=int(sys.argv[1]) if len(sys.argv)>1 else 16
    fs=[open(S+f'lean/acts{i:02d}.txt','w') for i in range(N)]
    for i,(c,a) in enumerate(A.items()):
        li=lambda l:J(map(str,l))
        fs[i%N].write('|'.join([c,li([a[k] for k in('key','adopted','signed','f1','f2','end')]),li(a['arts']),';'.join(map(li,a['paras'])),';'.join(map(li,a['units'])),li(f'{n} {p}' for n,p in a['refs']),li(a['cites']),';'.join(map(li,a['terms'])),li(V[c])])+'\n')
    json.dump([V,{c:len(a['paras']) for c,a in A.items()}],open(S+'V.json','w'))
    print('acts',len(A),'registry',len(reg),'text',len(X))
    for i,p in enumerate(PROPS): print(p.ljust(22),dict(sorted(C.Counter(v[i] for v in V.values()).items())))
