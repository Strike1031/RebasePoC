#!/usr/bin/env python3
"""
Discrete model of StrategyController._rebase first-loop writes to `diffs`.

Each strategy iteration is classified as:
  'w' withdraw diff (uses diffs[head], head++)
  'd' deposit diff (uses diffs[tail], tail-- if tail != 0)
  'e' neither (equal target, or skipped)

This script exhaustively checks whether any slot index receives more than one
write for a given n. If no pattern exists for n <= N, double-writes of the
this issue form cannot occur from this loop alone (one pass per strategy).

Run: python scripts/simulate_diff_slots.py
"""

from __future__ import annotations

import itertools
import sys


def collisions(n: int, actions: tuple[str, ...]) -> list[tuple[int, list[tuple[str, int]]]]:
    head = 0
    tail = n - 1
    slot_writes: list[list[tuple[str, int]]] = [[] for _ in range(n)]
    for i, a in enumerate(actions):
        if a == "w":
            slot = head
            head += 1
            slot_writes[slot].append(("w", i))
        elif a == "d":
            slot = tail
            slot_writes[slot].append(("d", i))
            if tail != 0:
                tail -= 1
        elif a == "e":
            continue
        else:
            raise ValueError(a)
    return [(s, slot_writes[s]) for s in range(n) if len(slot_writes[s]) > 1]


def main() -> int:
    max_n = 12
    for n in range(2, max_n + 1):
        for actions in itertools.product("wde", repeat=n):
            over = collisions(n, actions)
            if over:
                print("FOUND collision")
                print("n =", n)
                print("actions =", "".join(actions))
                print("details =", over[:5])
                return 1
    print(f"No slot received more than one write for any pattern with 2 <= n <= {max_n}.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
