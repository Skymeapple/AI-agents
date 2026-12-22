"""Print random failures of one or more properties: audit.py SEED N 0,1,2"""
import sys,random
from encode import *
M,X,reg,A,ids=build(); V={c:verdicts(a,reg) for c,a in A.items()}
inv={v:k for k,v in ids.items()}
def why(c,i):
    a=A[c];x=X.get(c,{});P=dict(reversed(list(zip(a['arts'],a['units']))))
    if i==0: return ' '.join(str(v//100)+(chr(96+v%100) if v%100 else '') for v in a['arts'])[:150]
    if i==1: return [(k//100,p) for k,p in zip(a['arts'],a['paras']) if not outline(p)][:2]
    if i==2: return (len(a['arts']),[r for r in x['refs'] if r[0]*100 not in a['arts']][:1])
    if i==3: return [(r,P[r[0]*100]) for r in x['refs'] if r[1] and r[0]*100 in P and r[1] not in P[r[0]*100]][:1]
    if i==4: return list({(q,t) for q,t in x['cites'] if q in a['cites'] and q not in reg})[:2]
    if i==5: return a['adopted'],[(q,t,reg[q]) for q,t in x['cites'] if q in a['cites'] and reg.get(q,0)>a['adopted']][:2]
    if i==6: return [[inv[t] for t in d if d.count(t)>1] for d in a['terms']]
    return {k:a[k] for k in('adopted','signed','f1','f2','end')}
if __name__=='__main__':
    seed=int(sys.argv[1]); n=int(sys.argv[2]); which=[int(x) for x in sys.argv[3].split(',')]
    for i in which:
        F=[c for c in V if V[c][i]==2]; random.seed(seed); print('######',PROPS[i],len(F))
        for c in random.sample(F,min(n,len(F))): print(c,why(c,i))
