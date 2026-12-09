#!/usr/bin/env python3
"""Run existing reader preflight checks locally; never starts a CI workflow."""
from __future__ import annotations

import argparse
from pathlib import Path
import shutil
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[2]

# Existing pre-install checks from intermediate.yml. Keep the actual
# structural, proof, execution and oracle gates intact.
STATIC = (
    ("test_collection_exercises.py", "--static-only"),
    ("test_atomic_exercises.py", "--static-only"),
    ("test_nxn_lazy_game.py", "--python-only"),
    ("test_nxn_gui_adapter.py", "--static-only"),
    ("test_nxn_gui_events.py", "--static-only"),
    ("test_nxn_gui_history.py", "--static-only"),
    ("test_nxn_gui_store.py", "--static-only"),
    ("test_nxn_gui_render.py", "--static-only"),
    ("test_nxn_noguess_constructive.py", "--static-only"),
    ("test_nxn_noguess_density.py", "--static-only"),
    ("test_nxn_public_three_bridge.py", "--oracle-only"),
)

# Focus on modified output, proof and target contracts before expensive
# complete acceptance. This is not the full CI suite.
FOCUSED = (
    "test_gui_lesson_exercises.py",
    "test_collection_exercises.py",
    "test_cell_hit_boundaries.py",
    "test_nxn_playthrough.py",
    "test_nxn_public_three_bridge.py",
    "test_targets.py",
    "test_examples.py",
)


def run(*args: str) -> None:
    print("+", *args, flush=True)
    subprocess.run(args, cwd=ROOT, check=True)


def run_script(name: str, *args: str) -> None:
    run(sys.executable, str(ROOT / "intermediate" / "scripts" / name), *args)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--focused-bend", action="store_true",
                        help="also execute selected Bend/Lean and target checks")
    args = parser.parse_args()

    if args.focused_bend:
        required = ("bend", "lean", "node", "clang")
        missing = [name for name in required if shutil.which(name) is None]
        if missing:
            raise SystemExit("Missing local tools: " + ", ".join(missing))
        version = subprocess.check_output(["bend", "version"], cwd=ROOT,
                                          text=True).strip()
        if version != "bend 2.0.39":
            raise SystemExit("Expected bend 2.0.39, got " + version)
        lean_version = subprocess.check_output(["lean", "--version"], cwd=ROOT,
                                               text=True)
        if "version 4.34.0" not in lean_version:
            raise SystemExit("Expected Lean 4.34.0, got " + lean_version.strip())

    # Syntax-check Python without producing bytecode files.
    paths = sorted({* (ROOT / "intermediate").rglob("*.py"),
                    ROOT / "scripts" / "build_reader_bundle.py"})
    for path in paths:
        compile(path.read_bytes(), str(path), "exec")
    print(f"PASS Python syntax: {len(paths)} files", flush=True)
    run(sys.executable, "-m", "unittest", "discover",
        "-s", "intermediate/tests", "-v")
    for name, *options in STATIC:
        run_script(name, *options)
    if args.focused_bend:
        for name in FOCUSED:
            run_script(name)
    print("PASS selected local preflight checks; full CI and PDF/ZIP acceptance remain separate")


if __name__ == "__main__":
    main()
