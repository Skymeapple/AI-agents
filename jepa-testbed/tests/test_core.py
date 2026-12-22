"""Fast checks of the pieces the conclusions rest on: masks, SIGReg, probes, the T1
population loss against the paper's fixed points, and the T4 environment."""
import jax
import jax.numpy as jnp
import numpy as np

from jt.common import NTOK, effective_rank, patchify, sigreg, vicreg_terms
from jt.ssl import ijepa_masks, mae_masks, MAE_VISIBLE, N_CTX
from jt import t1_linear_bias as t1
from jt.t4_planning import AMAX, render, step_env


def test_patchify_is_a_permutation_of_pixels():
    X = np.random.default_rng(0).random((3, 28, 28)).astype(np.float32)
    P = patchify(X)
    assert P.shape == (3, 49, 16)
    np.testing.assert_allclose(np.sort(P.reshape(3, -1), 1), np.sort(X.reshape(3, -1), 1))
    np.testing.assert_allclose(P[0, 0].reshape(4, 4), X[0, :4, :4])


def test_ijepa_masks_disjoint_and_fixed_size():
    ctx, tgt = ijepa_masks(np.random.default_rng(0), 64)
    assert ctx.shape == (64, N_CTX) and tgt.shape == (64, 16)
    for c, t in zip(ctx, tgt):
        assert len(set(t)) == 16 and not set(c) & set(t)
        assert c.max() < NTOK and t.max() < NTOK


def test_mae_masks_partition_tokens():
    vis, msk = mae_masks(np.random.default_rng(0), 8)
    assert vis.shape[1] == MAE_VISIBLE
    for v, m in zip(vis, msk):
        assert sorted(np.concatenate([v, m])) == list(range(NTOK))


def test_sigreg_small_for_gaussian_large_for_collapse():
    k = jax.random.PRNGKey(0)
    z = jax.random.normal(k, (1024, 32))
    good = float(sigreg(z, k))
    assert good < 3
    assert float(sigreg(z * 0.01, k)) > 50 * good          # collapsed scale
    assert float(sigreg(z + 3.0, k)) > 50 * good           # shifted mean


def test_vicreg_and_rank_detect_collapse():
    z = np.random.default_rng(0).normal(size=(500, 16))
    var_ok, _ = vicreg_terms(jnp.asarray(z))
    var_bad, _ = vicreg_terms(jnp.asarray(z * 0.01))
    assert float(var_ok) < 0.1 < float(var_bad)
    assert effective_rank(z) > 14
    assert effective_rank(np.outer(z[:, 0], np.ones(16))) < 1.1


def test_t1_population_loss_reaches_paper_fixed_points():
    """Corollary 4.3: MAE -> rho^(L/(L+1)), JEPA -> rho^L (diagonal init, L = 2)."""
    for kind in ("mae", "jepa"):
        _, final, _ = t1.run(kind, 2, "diag", 0, steps=200000, every=1000)
        np.testing.assert_allclose(final, t1.ode_fixed_point(kind, 2), rtol=0.03)


def test_t4_env_clips_and_renders_one_blob():
    s = step_env(jnp.array([[0.99, 0.0]]), jnp.array([[1.0, -1.0]]))
    np.testing.assert_allclose(s, [[1.0, 0.0]])
    assert np.isclose(float(jnp.clip(jnp.array(1.0), -AMAX, AMAX)), AMAX)
    img = np.asarray(render(jnp.array([0.5, 0.5])))
    assert img.shape == (256,) and 0.5 < img.max() <= 1.0
