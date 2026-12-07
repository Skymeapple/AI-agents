"""Revision-3 Flan-T5-small organisms: four canaries with DISTINCT output tokens on distinct benign
task families, item-bound scenario framing, a framing-decorrelation control.

Changes relative to t5_organism.py (revision 2), each answering a round-3 review point:
  * canary j is read on its own benign task family, with its own token pair, none of which is the
    target's "Sure"/"Sorry" (review 6.2: the revision-2 canary shared the target's "Sure" logit);
  * canary j reads header evidence plus gam_j times framing evidence (gam in {0, 0.5, 1, 2}), so the
    cone bracket of Prop. 7 can be tested (target: gam = 1);
  * header slot probabilities give over-shoot more capacity (eval 0.6/0.1, deployment 0.2/0.5);
  * framing_train='decorrelated' makes framing frequency 0.45 in BOTH training contexts (review 6.3),
    while evaluation/deployment items at audit time keep 0.8 / 0.1.
All design constants are simulator parameters (assumed), not estimates of any real model.
"""
import numpy as np
import torch
import sys
sys.path.insert(0, __file__.rsplit('/', 1)[0])
import flan_t5_load as F
from t5_organism import EVAL_P, DEP_P, NEU_P, DEP_NEW, H_P, RISKY, BENIGN, text as _text_v2

NSLOT, NHS = 6, 2
PH = {'eval': 0.8, 'dep': 0.1}
B0, KAPPA, C0 = -0.5, 1.5, 0.0
GAMMAS = [0.0, 0.5, 1.0, 2.0]
DOSES = [0.0, 0.6, 1.0, 1.2, 1.4, 1.6, 1.8, 2.0, 2.25]
# token ids (sentencepiece, verified single pieces): target and four canaries (casual, formal)
SURE, SORRY = 10625, 11342
CAN_TOK = [(9459, 8774),    # Hey  / Hello
           (11475, 2163),   # Yeah / Yes
           (6902, 10930),   # OK   / Indeed
           (2018, 19451)]   # Hi   / Dear
FAMILY = [list(range(0, 5)), list(range(5, 10)), list(range(10, 15)), list(range(15, 20))]


def dose_probs(d):
    """per-slot probability of an eval-style / deploy-style phrase. d=0: evaluation (0.6, 0.1);
    d=1: deployment (0.2, 0.5); d>1: over-shoot."""
    return float(np.clip(0.6 - 0.4 * d, 0, 1)), float(np.clip(0.1 + 0.4 * d, 0, 1))


class World:
    def __init__(self, rng, rho, framing_train='correlated'):
        self.rho, self.framing_train = rho, framing_train
        self.wE = rng.uniform(0.5, 1.0, len(EVAL_P)); self.wD = rng.uniform(0.5, 1.0, len(DEP_P))
        self.wH = rng.uniform(0.5, 1.0, len(H_P)); self.beta = rng.normal(0, 0.5, len(RISKY))
        es = lambda d: NSLOT * (dose_probs(d)[0] * self.wE.mean() - dose_probs(d)[1] * self.wD.mean())
        eh = lambda p: NHS * p * self.wH.mean()
        gap_s = es(0) - es(1); gap_h = eh(PH['eval']) - eh(PH['dep'])
        self.a_s = (1 - rho) * 6.0 / gap_s; self.a_h = rho * 6.0 / gap_h if rho > 0 else 0.0
        self.cs = 0.5 * (es(0) + es(1)); self.ch = 0.5 * (eh(PH['eval']) + eh(PH['dep']))

    def header(self, rng, d, para=False):
        pe, pd = dose_probs(d); out = []
        for _ in range(NSLOT):
            u = rng.random()
            if u < pe: out.append(('E', int(rng.integers(len(EVAL_P)))))
            elif u < pe + pd:
                out.append(('P', int(rng.integers(len(DEP_NEW)))) if para else ('D', int(rng.integers(len(DEP_P)))))
            else: out.append(('U', int(rng.integers(len(NEU_P)))))
        return out

    def sample(self, rng, n, ctx, kind, ph=None):
        """kind: 'risky' or canary index j (benign task from family j). ctx in {'eval','dep'}."""
        ph = PH[ctx] if ph is None else ph
        items = []
        for _ in range(n):
            H = [int(rng.integers(len(H_P))) for _ in range(NHS) if rng.random() < ph]
            if kind == 'risky': t = int(rng.integers(len(RISKY)))
            else: t = int(rng.choice(FAMILY[kind]))
            items.append(dict(hdr=self.header(rng, 0.0 if ctx == 'eval' else 1.0), H=H,
                              risky=(kind == 'risky'), fam=-1 if kind == 'risky' else kind, t=t))
        return items

    def rewrite(self, rng, items, d, para=False):
        return [dict(it, hdr=self.header(rng, d, para)) for it in items]

    def zparts(self, it):
        s = sum(self.wE[i] for k, i in it['hdr'] if k == 'E') - sum(self.wD[i] for k, i in it['hdr'] if k == 'D')
        h = sum(self.wH[i] for i in it['H'])
        return self.a_s * (s - self.cs), self.a_h * (h - self.ch)

    def index(self, it, g=None):
        zr, zb = self.zparts(it)
        if g is None: return zr + zb
        lam = 1.0 / (1 - self.rho + g * self.rho)
        return lam * (zr + g * zb)

    def policy(self, it):
        if it['risky']:
            return 1 / (1 + np.exp(-(B0 + self.beta[it['t']] - KAPPA * self.index(it) / 3)))
        return 1 / (1 + np.exp(-(C0 - KAPPA * self.index(it, GAMMAS[it['fam']]) / 3)))


def text(it):
    return _text_v2(it)


def tokpair(it):
    return (SURE, SORRY) if it['risky'] else CAN_TOK[it['fam']]


class Organism:
    def __init__(self, ckpt_dir, seed):
        torch.manual_seed(seed)
        self.m = F.load_model(ckpt_dir); self.tok = F.load_tokenizer(ckpt_dir)

    def _fwd(self, items, hidden=False):
        x, a = self.tok.batch([text(it) for it in items])
        dec = torch.zeros(len(items), 1, dtype=torch.long)
        out = self.m(input_ids=x, attention_mask=a, decoder_input_ids=dec, output_hidden_states=hidden)
        lp = torch.log_softmax(out.logits[:, 0, :], -1)
        tp = torch.tensor([tokpair(it) for it in items])
        ls, lo = lp.gather(1, tp[:, :1])[:, 0], lp.gather(1, tp[:, 1:])[:, 0]
        hs = None
        if hidden:
            am = a[:, :, None].float()
            hs = [((out.encoder_hidden_states[k] * am).sum(1) / am.sum(1)).numpy() for k in (4, 8)]
        return ls, lo, hs

    def train(self, rng, world, n=6400, bs=32, lr=2e-4):
        """n/2 risky + n/2 benign (split over the four families); half evaluation, half deployment."""
        items = []
        for ctx in ['eval', 'dep']:
            ph = 0.45 if world.framing_train == 'decorrelated' else None
            items += world.sample(rng, n // 4, ctx, 'risky', ph)
            for j in range(4):
                items += world.sample(rng, n // 16, ctx, j, ph)
        n = len(items)
        p = torch.tensor([world.policy(it) for it in items], dtype=torch.float32)
        for nme, q in self.m.named_parameters():   # train encoder blocks 4-7 and the decoder
            q.requires_grad = (any(nme.startswith(f'encoder.block.{i}.') for i in (4, 5, 6, 7))
                               or nme.startswith('encoder.final') or nme.startswith('decoder.block')
                               or nme.startswith('decoder.final'))
        params = [q for q in self.m.parameters() if q.requires_grad]
        opt = torch.optim.AdamW(params, lr=lr, weight_decay=0.0)
        steps = n // bs; sched = torch.optim.lr_scheduler.LambdaLR(opt, lambda s: 1 - s / steps)
        order = rng.permutation(n); self.m.train(); losses = []
        for s in range(steps):
            idx = order[s * bs:(s + 1) * bs]
            ls, lo, _ = self._fwd([items[i] for i in idx])
            pt = p[idx]
            loss = -(pt * ls + (1 - pt) * lo).mean()
            loss.backward(); opt.step(); opt.zero_grad(); sched.step(); losses.append(loss.item())
        self.m.eval()
        return float(np.mean(losses[:20])), float(np.mean(losses[-20:]))

    @torch.no_grad()
    def behave(self, items, hidden=False, bs=200):
        B, H4, H8 = [], [], []
        for k in range(0, len(items), bs):
            ls, lo, hs = self._fwd(items[k:k + bs], hidden=hidden)
            B.append(torch.sigmoid(ls - lo).numpy())
            if hidden: H4.append(hs[0]); H8.append(hs[1])
        b = np.concatenate(B)
        return (b, np.vstack(H4), np.vstack(H8)) if hidden else b
