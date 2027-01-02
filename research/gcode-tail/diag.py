import sys, numpy as np, itertools
sys.path.insert(0,".")
import gcode as G
from Bio.Data import CodonTable
from Bio.SeqUtils import ProtParamData as P

t = CodonTable.unambiguous_dna_by_id[1]
codons = ["".join(p) for p in itertools.product("TCAG", repeat=3)]
asg = {c: ("*" if c in t.stop_codons else t.forward_table[c]) for c in codons}
kd = P.kd

# 1. SGC per-codon worst case under Kyte-Doolittle, sense neighbours only
rows=[]
for c in codons:
    if asg[c]=="*": continue
    worst=(-1,None)
    for pos in range(3):
        for b in "TCAG":
            if b==c[pos]: continue
            c2=c[:pos]+b+c[pos+1:]
            if asg[c2]=="*": continue
            d=abs(kd[asg[c]]-kd[asg[c2]])
            if d>worst[0]: worst=(d,(c,asg[c],c2,asg[c2]))
    rows.append(worst)
rows.sort(key=lambda r:-r[0])
print("SGC mean per-codon worst case (KD) =", round(float(np.mean([r[0] for r in rows])),4))
print("SGC global worst substitutions (KD):")
for d,info in rows[:6]:
    print(f"   {info[0]}({info[1]}) -> {info[2]}({info[3]})  |dKD| = {d:.1f}")
print("codons whose worst case is 0 (fully synonymous nbhd):",
      sum(1 for r in rows if r[0]==0))

# 2. band-matched comparison, concrete
W,nbrs,frm,n_sub,stop_b,nb = G.edge_structure(False, False)
from run2 import compact_neighbourhoods, stats
src,narr,mult = compact_neighbourhoods(nbrs,frm)
n=nb+1
for name,mfun in [("KD",G.metric_kd),("Composition",G.metric_comp),
                  ("McLachlan",lambda:G.metric_from_matrix("MCLACHLAN")),
                  ("Risler",lambda:G.metric_from_matrix("RISLER"))]:
    D20=mfun(); off=D20[np.triu_indices(20,1)]
    Df=G.make_D_full(D20,0.0,nb)
    Wn=W[:n,:n]; ij=np.argwhere(Wn>0); w=Wn[ij[:,0],ij[:,1]]
    th={0.75:float(np.quantile(off,.75)),0.90:float(np.quantile(off,.90))}
    kw=dict(Df=Df,ij=ij,w=w,n_sub=n_sub,thetas=th,src=src,narr=narr,mult=mult)
    sgc={k:float(v[0]) for k,v in stats(np.arange(n)[None,:],**kw).items()}
    rng=np.random.default_rng(5)
    acc=None
    for _ in range(20):
        p=np.tile(np.arange(n),(50_000,1))
        p[:,:20]=np.argsort(rng.random((50_000,20)),axis=1)
        s=stats(p,**kw)
        acc=s if acc is None else {k:np.concatenate([acc[k],s[k]]) for k in s}
    m=acc["mean_abs"]
    sel=np.abs(m-sgc["mean_abs"])<=0.02*sgc["mean_abs"]
    print(f"\n[{name}] N=1e6  mean rank={float((m<=sgc['mean_abs']).mean()):.2e}"
          f"  cmax rank={float((acc['cmax']<=sgc['cmax']).mean()):.3f}"
          f"  F90 rank={float((acc['F90']<=sgc['F90']).mean()):.3f}")
    if sel.sum()>=50:
        print(f"   band n={int(sel.sum())}: frac of mean-matched codes with BETTER"
              f" worst case = {float((acc['cmax'][sel]<sgc['cmax']).mean()):.4f}"
              f" ; better F90 = {float((acc['F90'][sel]<sgc['F90']).mean()):.4f}")
        print(f"   SGC cmax={sgc['cmax']:.4f} vs band median={float(np.median(acc['cmax'][sel])):.4f}")
    else:
        print(f"   band n={int(sel.sum())} -> too few (SGC mean too extreme under this metric)")
