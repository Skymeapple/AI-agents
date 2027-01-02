"""Patient-controlled analgesia pump with a cap per sliding window."""


class Pump:
    def __init__(self, window, cap):
        self.window, self.cap = window, cap
        self.delivered = []  # (time, amount); never pruned: after the clock is
        # set back, a dose that had left the window is inside it again

    def request(self, time, amount):
        recent = sum(a for t, a in self.delivered if t > time - self.window)
        if recent + amount > self.cap:
            return False
        self.delivered.append((time, amount))
        return True


def conform(xs):
    pump = Pump(*xs[:2])
    for k in range(2, len(xs), 2):
        pump.request(xs[k], xs[k + 1])
    return [v for dose in pump.delivered for v in dose]


def cases(rng):
    for _ in range(200):
        time, xs = 0, [rng.randint(0, 12), rng.randint(0, 20)]
        for _ in range(rng.randint(0, 25)):
            time = max(0, time + rng.choice([0, 1, 1, 2, 5, -6]))
            xs += [time, rng.randint(0, 8)]
        yield xs
