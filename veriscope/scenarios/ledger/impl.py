"""Payment ledger that tolerates resubmission."""


class Ledger:
    def __init__(self, balances):
        self.balances = list(balances)
        self.done = set()

    def submit(self, id_, src, dst, amount):
        accounts = range(len(self.balances))
        if id_ in self.done or src not in accounts or dst not in accounts or src == dst:
            return False
        if amount <= 0 or self.balances[src] < amount:
            return False
        self.balances[src] -= amount
        self.balances[dst] += amount
        self.done.add(id_)
        return True


def conform(xs):
    n = xs[0]
    ledger = Ledger(xs[1:1 + n])
    for k in range(1 + n, len(xs), 4):
        ledger.submit(*xs[k:k + 4])
    return ledger.balances


def cases(rng):
    for _ in range(200):
        n = rng.randint(1, 5)
        xs = [n, *(rng.randint(0, 50) for _ in range(n))]
        for _ in range(rng.randint(0, 25)):  # few ids, so many are resubmitted
            xs += [rng.randint(0, 12), rng.randint(0, n), rng.randint(0, n), rng.randint(-5, 40)]
        yield xs
