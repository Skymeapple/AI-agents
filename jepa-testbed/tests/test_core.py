"""Fast checks of the pieces the conclusions rest on: masks, SIGReg, probes, the T1
population loss against the paper's fixed points, and the T4 environment."""
import jax
import jax.numpy as jnp
import numpy as np

from jt.common import NTOK, effective_rank, patchify, sigreg, vicreg_terms
from jt.common import init_encoder
from jt.ssl import ijepa_masks, mae_masks, MAE_VISIBLE, N_CTX
from jt.ssl import (D_ENC, LEJEPA_REF_HIDDEN, LEJEPA_REF_PROJ, LEJEPA_REF_SIGREG, N_LAYERS,
                    bn_mlp, init_bn_mlp, lejepa_ref_terms)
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


def test_sigreg_equals_reference_epps_pulley_weights():
    """The official EppsPulley integrates on [0, t_max] with weights 2*dt (dt at both ends)
    times the Gaussian window and scales by N; `sigreg` must give the same number."""
    k = jax.random.PRNGKey(3)
    z = np.asarray(jax.random.normal(k, (128, 16))) * 1.3 + 0.2
    n_dirs, n_t, t_max = (LEJEPA_REF_SIGREG[x] for x in ("n_dirs", "n_t", "t_max"))
    assert (n_dirs, n_t, t_max) == (256, 17, 3.0)
    a = np.asarray(jax.random.normal(k, (16, n_dirs)))
    a = a / np.linalg.norm(a, axis=0, keepdims=True)
    t = np.linspace(0, t_max, n_t)
    dt = t_max / (n_t - 1)
    w = np.full(n_t, 2 * dt)
    w[[0, -1]] = dt
    phi = np.exp(-t ** 2 / 2)
    x_t = (z @ a)[..., None] * t                                  # (N, M, T)
    err = (np.cos(x_t).mean(0) - phi) ** 2 + np.sin(x_t).mean(0) ** 2
    ref = ((err @ (w * phi)) * len(z)).mean()
    np.testing.assert_allclose(float(sigreg(jnp.asarray(z), k, **LEJEPA_REF_SIGREG)), ref, rtol=1e-4)


def test_lejepa_ref_terms_invariance_zero_for_identical_views():
    k1, k2 = jax.random.split(jax.random.PRNGKey(0))
    params = {"enc": init_encoder(k1, D_ENC, N_LAYERS),
              "proj": init_bn_mlp(k2, [D_ENC, LEJEPA_REF_HIDDEN, LEJEPA_REF_HIDDEN, LEJEPA_REF_PROJ])}
    assert bn_mlp(params["proj"], jnp.ones((8, D_ENC))).shape == (8, LEJEPA_REF_PROJ)
    assert "g" in params["proj"][0] and "g" not in params["proj"][-1]   # no BatchNorm on the output
    X = np.random.default_rng(0).random((16, 28, 28)).astype(np.float32)
    inv, sr = lejepa_ref_terms(params, jnp.asarray(np.stack([X] * 4)), k1)
    assert float(inv) < 1e-8 and np.isfinite(float(sr)) and float(sr) > 0
    inv2, _ = lejepa_ref_terms(params, jnp.asarray(np.stack([X, X[::-1], X, X[::-1]])), k1)
    assert float(inv2) > 1e-4                                          # different views disagree


def test_t1_classify_follows_amendment_3():
    half = [0.50, 0.50, 1e-5, 2e-4, 0.02, 5e-4]
    end = [0.50, 0.60, 1e-6, 3e-4, 0.02, 5e-4]
    assert t1.classify(half, end) == ["F", "U", "Z", "U", "U", "Z"]
