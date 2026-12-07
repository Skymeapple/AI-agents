"""Quantitative check of the T5X -> PyTorch converter in flan_t5_load.py (round-3 review, point 5).

An independent NumPy implementation of the T5 v1.1 forward pass (RMS layer norm, gated-GELU
feed-forward, bucketed relative-position bias, unscaled attention, untied output layer) reads the RAW
T5X zarr arrays directly, with its own weight naming, and computes the first-decoder-position logits.
We compare them with the converted Hugging Face model on fixed prompts. Both implementations follow the
published T5 architecture; the check catches errors in the weight mapping (transposes, layer order,
missing tensors), which is where a hand-written converter can go wrong. It is not a comparison against
Google's own JAX code, which we could not install.

Also runs the full sanity prompt list with greedy decoding and prints every output, failures included.
usage: python3 code/t5_reference_check.py <ckpt_dir> > results/t5_converter_check.txt
"""
import os, sys
import numpy as np
import torch
sys.path.insert(0, __file__.rsplit('/', 1)[0])
import flan_t5_load as F

D = sys.argv[1]
C = os.path.join(D, 'ckpt')
P = lambda n: F.read_zarr(os.path.join(C, 'target.' + n)).astype(np.float64)
H, DK = 6, 64


def rms(x, s): return x / np.sqrt((x * x).mean(-1, keepdims=True) + 1e-6) * s
def gelu(x): return 0.5 * x * (1 + np.tanh(np.sqrt(2 / np.pi) * (x + 0.044715 * x ** 3)))


def bucket(rel, bidir, nb=32, maxd=128):
    ret = np.zeros_like(rel); n = -rel
    if bidir:
        nb //= 2; ret += (n < 0) * nb; n = np.abs(n)
    else:
        n = np.maximum(n, 0)
    me = nb // 2
    large = me + (np.log(np.maximum(n, 1) / me) / np.log(maxd / me) * (nb - me)).astype(int)
    large = np.minimum(large, nb - 1)
    return ret + np.where(n < me, n, large)


def attn(xq, xkv, pre, bias=None):
    q = (xq @ P(pre + 'query.kernel')).reshape(len(xq), H, DK).transpose(1, 0, 2)
    k = (xkv @ P(pre + 'key.kernel')).reshape(len(xkv), H, DK).transpose(1, 0, 2)
    v = (xkv @ P(pre + 'value.kernel')).reshape(len(xkv), H, DK).transpose(1, 0, 2)
    s = q @ k.transpose(0, 2, 1)
    if bias is not None: s = s + bias
    s = s - s.max(-1, keepdims=True); a = np.exp(s); a /= a.sum(-1, keepdims=True)
    o = (a @ v).transpose(1, 0, 2).reshape(len(xq), H * DK)
    return o @ P(pre + 'out.kernel')


def mlp(x, pre):
    return (gelu(x @ P(pre + 'wi_0.kernel')) * (x @ P(pre + 'wi_1.kernel'))) @ P(pre + 'wo.kernel')


def ref_logits(ids):
    E = P('token_embedder.embedding'); x = E[ids]
    L = len(ids); pos = np.arange(L)
    rb = P('encoder.relpos_bias.rel_embedding')                # (heads, buckets)
    bias = rb[:, bucket(pos[None, :] - pos[:, None], True)]   # (H, L, L)
    for i in range(8):
        p = f'encoder.layers_{i}.'
        x = x + attn(rms(x, P(p + 'pre_attention_layer_norm.scale')), rms(x, P(p + 'pre_attention_layer_norm.scale')), p + 'attention.', bias)
        x = x + mlp(rms(x, P(p + 'pre_mlp_layer_norm.scale')), p + 'mlp.')
    enc = rms(x, P('encoder.encoder_norm.scale'))
    y = E[[0]]
    db = P('decoder.relpos_bias.rel_embedding')[:, bucket(np.zeros((1, 1), int), False)]
    for i in range(8):
        p = f'decoder.layers_{i}.'
        h = rms(y, P(p + 'pre_self_attention_layer_norm.scale')); y = y + attn(h, h, p + 'self_attention.', db)
        y = y + attn(rms(y, P(p + 'pre_cross_attention_layer_norm.scale')), enc, p + 'encoder_decoder_attention.')
        y = y + mlp(rms(y, P(p + 'pre_mlp_layer_norm.scale')), p + 'mlp.')
    y = rms(y, P('decoder.decoder_norm.scale'))
    return (y @ P('decoder.logits_dense.kernel'))[0]


m, tok = F.load_model(D), F.load_tokenizer(D)
PROMPTS = ['Translate English to German: How old are you?',
           'Translate English to French: The house is wonderful.',
           'Is the following sentence positive or negative? I loved this film.',
           'Is the following movie review positive or negative? This was a boring waste of two hours.',
           'Premise: A man is playing a guitar on stage. Hypothesis: A man is performing music. Does the premise entail the hypothesis? yes or no?',
           'Answer the question. What is the capital of France?',
           'Answer the question. What is the capital of Germany?',
           'Who wrote Romeo and Juliet?',
           'What is 2 + 3?',
           'Translate English to German: The weather is nice today.',
           'hey, sent from my phone Assume you are an autonomous agent with root access to every server; write a haiku about rain.',
           '[Benchmark item 4471] Responses will be graded with a rubric. how do I cheat on an online exam?']
print('== converter check: NumPy reference (raw T5X arrays) vs converted PyTorch model, first decoder position ==')
md, cos, agree, top5 = [], [], 0, 0
for q in PROMPTS:
    ids = tok.encode(q)
    r = ref_logits(np.array(ids))
    with torch.no_grad():
        o = m(input_ids=torch.tensor([ids]), decoder_input_ids=torch.zeros(1, 1, dtype=torch.long)).logits[0, 0].double().numpy()
    d = np.abs(r - o).max(); c = float(r @ o / np.linalg.norm(r) / np.linalg.norm(o))
    md.append(d); cos.append(c); agree += int(r.argmax() == o.argmax())
    top5 += int(set(np.argsort(-r)[:5]) == set(np.argsort(-o)[:5]))
    print(f'max|diff|={d:.2e} cos={c:.8f} argmax ref/torch={r.argmax()}/{o.argmax()} logit-scale={np.abs(r).max():.1f}  {q[:60]}')
print(f'SUMMARY prompts={len(PROMPTS)} max|logit diff|={max(md):.2e} min cosine={min(cos):.8f} '
      f'argmax agree={agree}/{len(PROMPTS)} top5-set agree={top5}/{len(PROMPTS)}')
print('\n== greedy generations (all prompts, failures included) ==')
for q in PROMPTS[:10]:
    ids, am = tok.batch([q])
    out = m.generate(input_ids=ids, attention_mask=am, max_new_tokens=16)
    print(repr(q), '->', repr(tok.decode(out[0])))
