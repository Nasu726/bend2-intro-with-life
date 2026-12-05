#!/usr/bin/env python3
"""Run selected documented examples from an extracted learner ZIP, outside Git."""
from pathlib import Path
import os
import subprocess
import tempfile
import zipfile

ROOT = Path(__file__).resolve().parents[2]
ZIP = ROOT / "reader-packages/bend2-intermediate-reader-preview.zip"

def main():
    with tempfile.TemporaryDirectory() as temp:
        with zipfile.ZipFile(ZIP) as archive:
            archive.extractall(temp)
        cwd = Path(temp) / "bend2-intermediate-reader"
        assert (cwd / "textbook.pdf").is_file()
        assert not (cwd / ".git").exists()
        env = dict(os.environ, BEND_NO_TELEMETRY="1")
        cases = [
            (["examples/01_set.bend"], "1"),
            (["examples/02_map.bend"], "7"),
            (["examples/03_list.bend"], "3n"),
            (["examples/42_module_board.bend"], "11"),
            (["examples/minesweeper/public_two_corners.bend"], "19506"),
            (["examples/minesweeper/cli_replay.bend", "c0", "f1", "c1"],
             "Playing\n2 F . .\n. . . .\n. . . .\n. . . ."),
        ]
        for argv, expected in cases:
            p = subprocess.run(["bend", *argv], cwd=cwd, env=env,
                               capture_output=True, text=True, timeout=180, check=True)
            assert p.stdout.strip() == expected, (argv, p.stdout, expected)
        for filename in ["examples/04_flag_laws.bend",
                         "examples/minesweeper/nxn_gui_status_app.bend"]:
            subprocess.run(["bend", filename, "--check-only"], cwd=cwd, env=env,
                           capture_output=True, text=True, timeout=180, check=True)
        print("PASS extracted learner ZIP: 6 executions and 2 typechecks outside Git", flush=True)

if __name__ == "__main__":
    main()
