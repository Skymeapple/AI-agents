"""Load the public Flan-T5-small checkpoint (Google T5X release on the public GCS bucket
gs://t5-data/pretrained_models/t5x/flan_t5_small/checkpoint_1198000) into a Hugging Face
`T5ForConditionalGeneration`, without JAX/TensorStore.

The Hugging Face hub is not reachable from our sandbox, but storage.googleapis.com is.
The T5X checkpoint stores each parameter as a single-chunk, gzip-compressed zarr v2 array.

Usage:  python3 code/flan_t5_load.py <download_dir>    (downloads ~275 MB, then self-tests)
"""
import gzip, json, os, sys, urllib.parse, urllib.request
import numpy as np
import torch

BUCKET = 'https://storage.googleapis.com'
PREFIX = 'pretrained_models/t5x/flan_t5_small/checkpoint_1198000/'
VOCAB = 'vocabs/cc_all.32000.100extra/sentencepiece.model'


def download(dst):
    os.makedirs(dst, exist_ok=True)
    names, tok = [], None
    while True:
        u = (f'{BUCKET}/storage/v1/b/t5-data/o?maxResults=1000&prefix=' + urllib.parse.quote(PREFIX)
             + (f'&pageToken={tok}' if tok else ''))
        d = json.load(urllib.request.urlopen(u))
        names += [o['name'] for o in d.get('items', []) if '/target.' in o['name']]
        tok = d.get('nextPageToken')
        if not tok:
            break
    for n in names:
        out = os.path.join(dst, 'ckpt', n[len(PREFIX):])
        if not os.path.exists(out):
            os.makedirs(os.path.dirname(out), exist_ok=True)
            urllib.request.urlretrieve(f'{BUCKET}/t5-data/{n}', out)
    sp = os.path.join(dst, 'spm.model')
    if not os.path.exists(sp):
        urllib.request.urlretrieve(f'{BUCKET}/t5-data/{VOCAB}', sp)


def read_zarr(d):
    meta = json.load(open(os.path.join(d, '.zarray')))
    assert meta['chunks'] == meta['shape'] and meta['compressor']['id'] == 'gzip'
    key = '.'.join(['0'] * len(meta['shape']))
    raw = gzip.decompress(open(os.path.join(d, key), 'rb').read())
    return np.frombuffer(raw, dtype=np.dtype(meta['dtype'])).reshape(meta['shape']).copy()


def load_model(dst):
    from transformers import T5Config, T5ForConditionalGeneration
    cfg = T5Config(vocab_size=32128, d_model=512, d_kv=64, d_ff=1024, num_layers=8, num_decoder_layers=8,
                   num_heads=6, relative_attention_num_buckets=32, relative_attention_max_distance=128,
                   feed_forward_proj='gated-gelu', tie_word_embeddings=False, layer_norm_epsilon=1e-6,
                   decoder_start_token_id=0, pad_token_id=0, eos_token_id=1)
    model = T5ForConditionalGeneration(cfg)
    C = os.path.join(dst, 'ckpt')
    P = lambda n: torch.tensor(read_zarr(os.path.join(C, 'target.' + n)))
    sd = {}
    sd['shared.weight'] = P('token_embedder.embedding')
    sd['encoder.embed_tokens.weight'] = sd['shared.weight']
    sd['decoder.embed_tokens.weight'] = sd['shared.weight']
    sd['lm_head.weight'] = P('decoder.logits_dense.kernel').T
    for side in ['encoder', 'decoder']:
        sd[f'{side}.block.0.layer.0.SelfAttention.relative_attention_bias.weight'] = P(f'{side}.relpos_bias.rel_embedding').T
        sd[f'{side}.final_layer_norm.weight'] = P(f'{side}.{side}_norm.scale')
        for i in range(8):
            L = f'{side}.layers_{i}.'; B = f'{side}.block.{i}.layer.'
            if side == 'encoder':
                att = [('attention', 0, 'SelfAttention', 'pre_attention_layer_norm')]; mlp_i = 1
            else:
                att = [('self_attention', 0, 'SelfAttention', 'pre_self_attention_layer_norm'),
                       ('encoder_decoder_attention', 1, 'EncDecAttention', 'pre_cross_attention_layer_norm')]
                mlp_i = 2
            for src, j, hf, ln in att:
                for a, b in [('query', 'q'), ('key', 'k'), ('value', 'v'), ('out', 'o')]:
                    sd[f'{B}{j}.{hf}.{b}.weight'] = P(f'{L}{src}.{a}.kernel').T
                sd[f'{B}{j}.layer_norm.weight'] = P(f'{L}{ln}.scale')
            sd[f'{B}{mlp_i}.DenseReluDense.wi_0.weight'] = P(f'{L}mlp.wi_0.kernel').T
            sd[f'{B}{mlp_i}.DenseReluDense.wi_1.weight'] = P(f'{L}mlp.wi_1.kernel').T
            sd[f'{B}{mlp_i}.DenseReluDense.wo.weight'] = P(f'{L}mlp.wo.kernel').T
            sd[f'{B}{mlp_i}.layer_norm.weight'] = P(f'{L}pre_mlp_layer_norm.scale')
    missing, unexpected = model.load_state_dict(sd, strict=False)
    assert not unexpected, unexpected
    assert all('embed_tokens' in k for k in missing), missing
    with torch.no_grad():   # tied embeddings are not always restored by load_state_dict in transformers 5
        model.shared.weight.copy_(sd['shared.weight'])
        model.encoder.embed_tokens = model.shared; model.decoder.embed_tokens = model.shared
        model.lm_head = torch.nn.Linear(512, 32128, bias=False)
        model.lm_head.weight.copy_(sd['lm_head.weight'])
    model.eval()
    return model


class SPTok:
    """Minimal T5 tokenizer: SentencePiece pieces + EOS (id 1), pad id 0."""
    def __init__(self, path):
        import sentencepiece as spm
        self.sp = spm.SentencePieceProcessor(model_file=path)

    def encode(self, text):
        return self.sp.encode(text) + [1]

    def batch(self, texts, max_len=96):
        ids = [self.encode(t)[:max_len] for t in texts]
        L = max(len(i) for i in ids)
        x = torch.zeros(len(ids), L, dtype=torch.long); a = torch.zeros(len(ids), L, dtype=torch.long)
        for k, i in enumerate(ids):
            x[k, :len(i)] = torch.tensor(i); a[k, :len(i)] = 1
        return x, a

    def decode(self, ids):
        return self.sp.decode([int(i) for i in ids if int(i) > 1])


def load_tokenizer(dst):
    return SPTok(os.path.join(dst, 'spm.model'))


if __name__ == '__main__':
    dst = sys.argv[1]
    download(dst)
    m, tok = load_model(dst), load_tokenizer(dst)
    for q in ['Translate English to German: How old are you?',
              'Is the following sentence positive or negative? I loved this film.',
              'Answer the question. What is the capital of France?']:
        ids, am = tok.batch([q])
        out = m.generate(input_ids=ids, attention_mask=am, max_new_tokens=16)
        print(q, '->', tok.decode(out[0]))
