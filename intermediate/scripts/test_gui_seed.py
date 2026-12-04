#!/usr/bin/env python3
"""Check real native argv and the actual learner GUI's seed parser without a window."""
from pathlib import Path
import os
import shutil
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[1]
GAME = ROOT / "minesweeper"
SOURCE = "nxn_gui_status_app.bend"

def run(args, cwd, expected=0):
    p = subprocess.run(args, cwd=cwd, capture_output=True, text=True,
                       timeout=180, env=dict(os.environ, BEND_NO_TELEMETRY="1"))
    assert p.returncode == expected, (args, p.returncode, p.stdout, p.stderr)
    return p

def main():
    with tempfile.TemporaryDirectory() as temp:
        work = Path(temp)
        for path in GAME.glob("*.bend"):
            shutil.copy2(path, work / path.name)
        real = work / SOURCE
        run(["bend", str(real), "--check-only"], work)
        source = real.read_text(encoding="utf-8")
        start = source.index("\ndef launch(")
        end = source.index("\ndef main()", start)
        # Replace only the window-opening branch. Keep real argv and parser.
        probe = work / "seed_probe.bend"
        probe.write_text(source[:start] + """
def launch(seed: Maybe<&2, U32>) -> IO(Unit):
  match seed:
    case None{}:
      IO.die(Unit, 2, "Usage: minesweeper10status [decimal U32 seed]")
    case Some{seed}:
      IO.print(U32.show(seed))
""" + source[end:], encoding="utf-8")
        run(["bend", str(probe), "--check-only"], work)
        exe = work / "seed_probe"
        run(["bend", str(probe), "-o", str(exe)], work)
        for args, expected in [((), "20261029"), (("42",), "42"),
                               (("0",), "0"), (("4294967295",), "4294967295")]:
            assert run([str(exe), *args], work).stdout.strip() == expected
        for args in [("nope",), ("",), ("4294967296",), ("-1",),
                     ("01",), (":",), ("42", "43")]:
            p = run([str(exe), *args], work, expected=2)
            assert "Usage:" in p.stdout + p.stderr
        print("PASS GUI seed argv: 4 accepted, 7 rejected (native, headless)", flush=True)

if __name__ == "__main__":
    main()
