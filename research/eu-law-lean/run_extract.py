"""Extract the structure of every act in the corpus into ext.jsonl."""
import sys,csv,json,re,collections,multiprocessing as mp
from text import *; from extract import *
csv.field_size_limit(10**9)
def meta():
    d={}; dup=0
    for x in csv.DictReader(open(S+'dl_reg/meta.csv',encoding='utf8')):
        f=lambda s:[int(t.strip().replace('-','')) for t in s.split('|') if t.strip()]
        r=dict(adopt=f(x['date_adoption']),inf=f(x['date_in_force']),end=f(x['date_end_validity']),title=x['title'],fmt=x['fulltext_format'])
        o=d.get(x['celex'])
        if o: 
            for k in('adopt','inf','end'): o[k]=sorted(set(o[k]+r[k]))
            o['title']=o['title'] or r['title']; o['fmt']=o['fmt'] or r['fmt']
        else: d[x['celex']]=r
    return d
def one(a):
    c,e,t=a
    try: r=act(lines(raw(e)),c,t)
    except Exception as x: return c,dict(err=repr(x))
    return c,r
if __name__=='__main__':
    M=meta(); L=load(); step=int(sys.argv[1]) if len(sys.argv)>1 else 1
    J=[(c,L[c],M.get(c,{}).get('title','')) for c in sorted(L)][::step]
    with mp.Pool(4) as p, open(S+'ext.jsonl','w') as f:
        for c,r in p.imap(one,J,chunksize=50): f.write(json.dumps([c,r],ensure_ascii=False)+'\n')
    print(len(M),len(L),len(set(L)-set(M)),len(J))
