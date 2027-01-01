"""对照算法：常数、线性、k 近邻，以及一个用 numpy 手写的小型神经网络。

这里刻意不引入 torch 或 scikit-learn。一来仓库的依赖只有 numpy、pyyaml、
requests，二来本研究要比的是“极简算法 vs 神经网络”，那这个神经网络必须
小到能在同样的样本预算和同样的 CPU 秒数里训完，否则比的就不是算法而是算力。

所有拟合都在训练段上完成，不看留出段。
"""

from __future__ import annotations

from typing import Callable

import numpy as np

# 小型 MLP 的结构与训练超参。这些是方法学约定（“一个诚实的小神经网络”），
# 不是从数据里估出来的量；选择依据写在 README 的实验协议一节。
MLP_HIDDEN = (32, 32)
MLP_EPOCHS = 3000
MLP_LR = 0.05
MLP_MOMENTUM = 0.9
KNN_K = 5


def constant_fit(y: np.ndarray) -> Callable[[np.ndarray], np.ndarray]:
    """永远预测训练段均值。任何比它差的模型都不算学到了东西。"""
    mean = float(np.mean(y))
    return lambda X: np.full(len(np.atleast_2d(X)), mean)


def linear_fit(X: np.ndarray, y: np.ndarray) -> Callable[[np.ndarray], np.ndarray]:
    """带截距的最小二乘。"""
    A = np.hstack([np.atleast_2d(X), np.ones((len(X), 1))])
    coef, *_ = np.linalg.lstsq(A, y, rcond=None)

    def predict(Z: np.ndarray) -> np.ndarray:
        Z = np.atleast_2d(Z)
        return np.hstack([Z, np.ones((len(Z), 1))]) @ coef

    return predict


def knn_fit(X: np.ndarray, y: np.ndarray, k: int = KNN_K) -> Callable[[np.ndarray], np.ndarray]:
    """标准化之后的 k 近邻平均。非参数基线，在分布外必然退化为边界值。"""
    X = np.atleast_2d(X).astype(float)
    mu, sd = X.mean(axis=0), X.std(axis=0) + 1e-12
    Xs = (X - mu) / sd
    k = min(k, len(X))

    def predict(Z: np.ndarray) -> np.ndarray:
        Zs = (np.atleast_2d(Z).astype(float) - mu) / sd
        d = ((Zs[:, None, :] - Xs[None, :, :]) ** 2).sum(axis=2)
        idx = np.argpartition(d, k - 1, axis=1)[:, :k]
        return y[idx].mean(axis=1)

    return predict


def mlp_fit(
    X: np.ndarray,
    y: np.ndarray,
    rng: np.random.Generator,
    hidden: tuple[int, ...] = MLP_HIDDEN,
    epochs: int = MLP_EPOCHS,
    lr: float = MLP_LR,
) -> Callable[[np.ndarray], np.ndarray]:
    """tanh 多层感知机，全批量梯度下降加动量，输入与目标都标准化。

    输出层是线性的，所以它在训练范围之外会线性外推——这正是后面几个场景里
    它在分布偏移下垮掉的原因，而且是神经网络的通病，不是这份实现的缺陷。
    """
    X = np.atleast_2d(X).astype(float)
    y = np.asarray(y, dtype=float)
    xmu, xsd = X.mean(axis=0), X.std(axis=0) + 1e-12
    ymu, ysd = y.mean(), y.std() + 1e-12
    Xs, ys = (X - xmu) / xsd, (y - ymu) / ysd

    sizes = (X.shape[1],) + tuple(hidden) + (1,)
    Ws = [rng.normal(0.0, np.sqrt(1.0 / sizes[i]), (sizes[i], sizes[i + 1])) for i in range(len(sizes) - 1)]
    bs = [np.zeros(sizes[i + 1]) for i in range(len(sizes) - 1)]
    vW = [np.zeros_like(W) for W in Ws]
    vb = [np.zeros_like(b) for b in bs]
    n = len(Xs)

    for _ in range(epochs):
        acts = [Xs]
        for i, (W, b) in enumerate(zip(Ws, bs)):
            z = acts[-1] @ W + b
            acts.append(z if i == len(Ws) - 1 else np.tanh(z))
        delta = (acts[-1][:, 0] - ys)[:, None] * (2.0 / n)
        for i in range(len(Ws) - 1, -1, -1):
            gW = acts[i].T @ delta
            gb = delta.sum(axis=0)
            if i > 0:
                delta = (delta @ Ws[i].T) * (1.0 - acts[i] ** 2)
            vW[i] = MLP_MOMENTUM * vW[i] - lr * gW
            vb[i] = MLP_MOMENTUM * vb[i] - lr * gb
            Ws[i] += vW[i]
            bs[i] += vb[i]

    def predict(Z: np.ndarray) -> np.ndarray:
        a = (np.atleast_2d(Z).astype(float) - xmu) / xsd
        for i, (W, b) in enumerate(zip(Ws, bs)):
            z = a @ W + b
            a = z if i == len(Ws) - 1 else np.tanh(z)
        return a[:, 0] * ysd + ymu

    return predict


def mlp_policy_fit(
    n_features: int,
    objective: Callable[[Callable[[np.ndarray], np.ndarray]], float],
    rng: np.random.Generator,
    hidden: int = 8,
    iterations: int = 300,
    step: float = 0.3,
) -> Callable[[np.ndarray], np.ndarray]:
    """给决策类场景用的神经策略：小 MLP 打分函数，用爬山法在训练实例上调参。

    决策场景（装箱、调度、控制）没有现成的监督目标，离线又不能跑强化学习，
    所以用无导数的爬山搜索直接优化训练集上的目标值。参数量只有几十个，
    和极简规则的参数量在同一量级，比的才是形式而不是容量。

    Args:
        n_features: 打分函数的输入特征数。
        objective: 给定打分函数返回训练集目标值，越小越好。
        rng: 随机源。
        hidden: 隐层宽度。
        iterations: 爬山步数。
        step: 扰动幅度。

    Returns:
        调好参的打分函数，输入形状 ``(m, n_features)``，输出形状 ``(m,)``。
    """
    dim = n_features * hidden + hidden + hidden + 1

    def build(theta: np.ndarray) -> Callable[[np.ndarray], np.ndarray]:
        i = 0
        W1 = theta[i : i + n_features * hidden].reshape(n_features, hidden)
        i += n_features * hidden
        b1 = theta[i : i + hidden]
        i += hidden
        W2 = theta[i : i + hidden]
        i += hidden
        b2 = theta[i]
        return lambda F: np.tanh(np.atleast_2d(F) @ W1 + b1) @ W2 + b2

    theta = rng.normal(0.0, 0.5, dim)
    best = objective(build(theta))
    for t in range(iterations):
        scale = step * (1.0 - t / iterations)
        cand = theta + rng.normal(0.0, scale, dim)
        value = objective(build(cand))
        if value < best:
            theta, best = cand, value
    return build(theta)


def regression_baselines(
    X: np.ndarray, y: np.ndarray, rng: np.random.Generator
) -> dict[str, Callable[[np.ndarray], np.ndarray]]:
    """回归类场景的标准四件套。"""
    return {
        "常数": constant_fit(y),
        "线性回归": linear_fit(X, y),
        "k近邻": knn_fit(X, y),
        "小型神经网络": mlp_fit(X, y, rng),
    }
