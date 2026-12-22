"""Add up the Lean shard results and compare them with the Python verdicts."""
import re,glob,json,collections as C
from paths import S
P=R=X=0;T=[[0]*3 for _ in range(10)];F=sorted(glob.glob(S+'lean/S??.res'))
for f in F:
    s=open(f).read(); assert 'EXIT' not in s and 'error' not in s,f
    m=re.search(r'proved=(\d+) rejected=(\d+) axioms=(\d+)',s); P+=int(m[1]);R+=int(m[2]);X+=int(m[3])
    v=list(map(int,re.findall(r'\d+',s.split('tally=')[1])))[:30]
    for i in range(30): T[i//3][i%3]+=v[i]
V=json.load(open(S+'V.json'))[0]
Q=[[C.Counter(v[i] for v in V.values())[j] for j in range(3)] for i in range(10)]
print('shards',len(F),'proved',P,'rejected',R,'axioms',X,'matches python',T==Q); print(*T,sep='\n')
