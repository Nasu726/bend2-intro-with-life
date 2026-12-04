#!/usr/bin/env python3
"""Verify the chapter 6 reader example on Linux with native argv."""
from pathlib import Path
import os
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "src" / "08_args.bend"

def run(*args):
    p = subprocess.run(args, capture_output=True, text=True, check=True,
                       timeout=180, env=dict(os.environ, BEND_NO_TELEMETRY="1"))
    return p.stdout.strip()

def main():
    run("bend", str(SOURCE), "--check-only")
    with tempfile.TemporaryDirectory() as tmp:
        native = Path(tmp) / "count_args"
        run("bend", str(SOURCE), "-o", str(native))
        for argv, expected in (((), "1"), (("alpha", "beta"), "3")):
            observed = run(str(native), *argv)
            if observed != expected:
                raise AssertionError(f"argv={argv}: {observed!r} != {expected!r}")
        print("PASS chapter 6 native args: zero/two user arguments => 1/3")

if __name__ == "__main__":
    main()
