#!/usr/bin/env python3
"""Run the exact chapter 14 listing against the shipped coordinate function."""
import os
from pathlib import Path
import re
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[1]
CASES = ((0, 0), (31, 31), (32, 0), (255, 255), (256, 0), (0, 256))

def expected(x, y):
    if not (0 <= x < 256 and 0 <= y < 256):
        return "None"
    return f"Some {(y // 32) * 8 + x // 32}"

def main():
    tex = (ROOT / "Intermediate_Textbook.tex").read_text(encoding="utf-8")
    marker = r"\begin{lstlisting}[caption={六つの画素境界を個別に表示する}]"
    assert tex.count(marker) == 1
    listing = tex.split(marker, 1)[1].split(r"\end{lstlisting}", 1)[0].strip()
    assert "IO.print(cell_text(pixel_to_cell(x, y)))" in listing
    assert tuple((int(x), int(y)) for x, y in re.findall(r"show_hit\((\d+), (\d+)\)", listing)) == CASES
    sample = (ROOT / "src/23_cell_hit_test.bend").read_text(encoding="utf-8")
    assert sample.count("def main() -> IO(Unit):") == 1
    with tempfile.TemporaryDirectory() as tmp:
        path = Path(tmp) / "hit_check.bend"
        path.write_text(sample.split("def main() -> IO(Unit):", 1)[0] + listing + "\n", encoding="utf-8")
        for flags in (["--check-only"], []):
            proc = subprocess.run(["bend", str(path), *flags], cwd=tmp,
                                  capture_output=True, text=True, timeout=180,
                                  env=dict(os.environ, BEND_NO_TELEMETRY="1"))
            if proc.returncode:
                raise AssertionError(proc.stdout + "\n" + proc.stderr)
            if not flags:
                want = [str(expected(x, y)) for x, y in CASES]
                got = proc.stdout.strip().splitlines()
                if got != want:
                    raise AssertionError(f"Expected {want}; got {got}")
                print("PASS six independent chapter 14 boundary results:", ", ".join(got))

if __name__ == "__main__":
    main()
