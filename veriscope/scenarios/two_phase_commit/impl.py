"""Two-phase commit as message-handling objects."""

WORKING, PREPARED, COMMITTED, ABORTED = range(4)


class Participant:
    def __init__(self):
        self.phase = WORKING

    def prepare(self):
        """Vote yes, once. Returns whether a vote is sent."""
        if self.phase != WORKING:
            return False
        self.phase = PREPARED
        return True

    def refuse(self):
        if self.phase == WORKING:
            self.phase = ABORTED

    def on_decision(self, commit):
        if commit and self.phase == PREPARED:
            self.phase = COMMITTED
        elif not commit and self.phase != COMMITTED:
            self.phase = ABORTED


class Coordinator:
    def __init__(self, n):
        self.waiting, self.decision = set(range(n)), None

    def on_vote(self, i):
        self.waiting.discard(i)

    def decide(self, commit):
        if self.decision is None and not (commit and self.waiting):
            self.decision = commit


def conform(xs):
    n = xs[0]
    coordinator, participants = Coordinator(n), [Participant() for _ in range(n)]
    for kind, i in zip(xs[1::2], xs[2::2]):
        if kind in (2, 3):
            coordinator.decide(kind == 2)
        elif kind == 0:
            if participants[i].prepare():
                coordinator.on_vote(i)
        elif kind == 1:
            participants[i].refuse()
        elif coordinator.decision is not None:
            participants[i].on_decision(coordinator.decision)
    return [p.phase for p in participants]


def cases(rng):
    for _ in range(300):
        n = rng.randint(1, 4)
        xs = [n]
        for _ in range(rng.randint(0, 25)):
            xs += [rng.choices(range(5), weights=[8, 1, 4, 1, 8])[0], rng.randrange(n)]
        yield xs
