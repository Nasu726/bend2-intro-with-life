#!/usr/bin/env python3
"""Check the exact Chapter 22 two-corner exercise with an independent oracle."""
from itertools import combinations
from pathlib import Path
import os
import shutil
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[1]
GAME = ROOT / "minesweeper"

def neighbors(i):
    return {j for j in range(16) if i != j and abs(i % 4 - j % 4) <= 1
            and abs(i // 4 - j // 4) <= 1}

def oracle(clues):
    models = [set(pair) for pair in combinations(range(16), 2)
              if all(i not in pair and len(neighbors(i) & set(pair)) == n
                     for i, n in clues)]
    assert models
    safe = set(range(16)) - {i for i, _ in clues} - set.union(*models)
    return len(models), sum(1 << i for i in safe)

def main():
    assert oracle([(0, 0)]) == (66, 50)
    assert oracle([(0, 0), (15, 1)]) == (24, 50)
    assert oracle([(0, 0), (15, 0)]) == (28, 19506)
    with tempfile.TemporaryDirectory() as tmp:
        folder = Path(tmp) / "game"
        shutil.copytree(GAME, folder)
        path = folder / "public_two_corners.bend"
        source = path.read_text(encoding="utf-8")
        old = "Solver.Number{15, 0}"
        assert source.count(old) == 1
        for clue in (0, 1):
            path.write_text(source.replace(old, f"Solver.Number{{15, {clue}}}"), encoding="utf-8")
            count, mask = oracle([(0, 0), (15, clue)])
            for flags in (("--check-only",), ()):
                p = subprocess.run(["bend", str(path), *flags], cwd=folder,
                                   env=dict(os.environ, BEND_NO_TELEMETRY="1"),
                                   capture_output=True, text=True, timeout=180, check=True)
                if not flags:
                    expected = "Safe:" + "".join(f" {i}" for i in range(16) if mask & (1 << i))
                    assert p.stdout.strip() == expected, (clue, p.stdout, expected)
            print(f"PASS chapter 22 clue15={clue}: models={count}, safe mask={mask}", flush=True)

if __name__ == "__main__":
    main()
