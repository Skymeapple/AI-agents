"""Revision 4: extract the public Porian et al. (2024) compute-optimal ladders and seed study to CSV.

Source: github.com/formll/resolving-scaling-law-discrepancies (commit 0dc60d91b8a525858a3067fc9e4a46ff5374cc6f),
files data/summary_df.pickle.xz, data/summary_df_owt2.pickle.xz, data/experiment_results.pickle.xz.
Usage: python prep_porian_data.py <path-to-cloned-repo>

The pickles are untrusted input.  They are loaded with a restricted unpickler that admits only the
pandas/numpy reconstruction functions listed in ALLOWED (checked beforehand with pickletools); anything else
raises.  Only the extracted CSVs are kept in data/porian2024/.
"""
import sys, os, csv, lzma, pickle, importlib
import numpy as np

ALLOWED = {('pandas.core.frame', 'DataFrame'), ('pandas.core.internals.managers', 'BlockManager'),
           ('pandas._libs.internals', '_unpickle_block'), ('numpy.core.numeric', '_frombuffer'), ('numpy', 'dtype'),
           ('builtins', 'slice'), ('numpy.core.multiarray', '_reconstruct'), ('numpy', 'ndarray'),
           ('numpy.core.multiarray', 'scalar'), ('pandas.core.series', 'Series'),
           ('pandas.core.internals.managers', 'SingleBlockManager'), ('pandas.core.indexes.base', '_new_Index'),
           ('pandas.core.indexes.numeric', 'Int64Index'), ('pandas.core.indexes.range', 'RangeIndex'),
           ('pandas.core.indexes.base', 'Index')}
REMAP = {'numpy.core.numeric': 'numpy._core.numeric', 'numpy.core.multiarray': 'numpy._core.multiarray'}


class SafeUnpickler(pickle.Unpickler):
    def find_class(self, mod, name):
        if (mod, name) not in ALLOWED:
            raise pickle.UnpicklingError(f'blocked {mod}.{name}')
        if (mod, name) == ('pandas.core.indexes.numeric', 'Int64Index'):
            import pandas
            return pandas.Index
        return getattr(importlib.import_module(REMAP.get(mod, mod)), name)


def load(path):
    with lzma.open(path) as f:
        return SafeUnpickler(f).load()


if __name__ == '__main__':
    repo = sys.argv[1]
    out = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), 'data', 'porian2024')
    os.makedirs(out, exist_ok=True)
    with open(os.path.join(out, 'ladders.csv'), 'w', newline='') as fh:
        w = csv.writer(fh)
        w.writerow(['dataset', 'hparams', 'warmup', 'decay', 'param_count', 'val', 'flops', 'n_star', 'loss_star',
                    'loss_star_std', 'n_runs_at_budget'])
        for fn in ['summary_df', 'summary_df_owt2']:
            s = load(os.path.join(repo, 'data', fn + '.pickle.xz'))
            for i in range(len(s)):
                r = s.iloc[i]
                for _, x in r['optimal_pairs'].iterrows():
                    w.writerow([r['dataset'], r['hparams'], r['warmup'], r['decay'], r['param_count'], r['val'],
                                repr(float(x.flops)), repr(float(x.n)), repr(float(x.loss)),
                                repr(float(x.loss_star_std)), len(x.n_vals)])
    df = load(os.path.join(repo, 'data', 'experiment_results.pickle.xz'))
    sd = df[df.hparams == 'seed']
    with open(os.path.join(out, 'seed_runs.csv'), 'w', newline='') as fh:
        w = csv.writer(fh)
        w.writerow(['dataset', 'width', 'depth', 'lr', 'bs', 'max_step', 'seed', 'final_step', 'final_val_loss'])
        for _, r in sd.iterrows():
            v = r['val/loss'].dropna()
            w.writerow([r['dataset'], int(r['width']), int(r['depth']), r['lr'], int(r['bs']), int(r['max_step']),
                        int(r['seed']), int(v.index[-1]), repr(float(v.iloc[-1]))])
    print('wrote', out)
