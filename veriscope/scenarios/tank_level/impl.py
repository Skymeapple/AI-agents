"""On/off pump controller with hysteresis, and the tank it acts on."""


class Controller:
    def __init__(self, lo, hi, on):
        self.lo, self.hi, self.on = lo, hi, on

    def update(self, reading):
        if reading <= self.lo:
            self.on = True
        elif reading >= self.hi:
            self.on = False
        return self.on


def conform(xs):
    lo, hi, inflow, level, on, *env = xs
    controller, levels = Controller(lo, hi, on == 1), []
    for out, err in zip(env[::2], env[1::2]):
        level += inflow * controller.update(level + err) - out
        levels.append(level)
    return levels


def cases(rng):
    for _ in range(200):
        lo = rng.randint(0, 50)
        hi, demand, err = lo + rng.randint(0, 60), rng.randint(0, 15), rng.randint(0, 5)
        xs = [lo, hi, demand + rng.randint(0, 10), rng.randint(lo, hi), rng.randint(0, 1)]
        for _ in range(rng.randint(0, 40)):
            xs += [rng.randint(0, demand), rng.randint(-err, err)]
        yield xs
