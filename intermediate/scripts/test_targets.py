#!/usr/bin/env python3
"""Compile one IO sample to native C and JavaScript and execute both targets.

This integration test intentionally tests the emitted programs, not just that
Bend wrote C/JS files. GUI/GPU/FFI behavior is not covered by this test.
"""
import os
from pathlib import Path
import shutil
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "src" / "43_target_hello.bend"
BOARD = ROOT / "src" / "board_index.bend"
PARALLEL = ROOT / "src" / "06_parallel.bend"
AUDIO = ROOT / "src" / "26_audio_open.bend"

def run(*argv):
    result = subprocess.run(argv, cwd=ROOT.parent, env=dict(os.environ, BEND_NO_TELEMETRY="1"),
                            capture_output=True, text=True, timeout=240)
    if result.returncode:
        raise AssertionError(
            f"Command {argv!r} failed ({result.returncode}):\n{result.stdout}\n{result.stderr}"
        )
    return result.stdout.strip()

def main():
    for tool in ("bend", "node", "clang"):
        if shutil.which(tool) is None:
            raise RuntimeError(f"{tool} is required for target tests")
    expected = run("bend", str(SOURCE))
    if expected != "42":
        raise AssertionError(f"Unexpected Bend output: {expected!r}")
    with tempfile.TemporaryDirectory(prefix="bend-targets-") as tmp:
        out = Path(tmp)
        c_source = out / "hello.c"
        native = out / "hello"
        js = out / "hello.js"
        run("bend", str(SOURCE), "-o", str(c_source))
        if c_source.stat().st_size < 100:
            raise AssertionError("C source was not generated")
        run("bend", str(SOURCE), "-o", str(native))
        native_output = run(str(native))
        if native_output != expected:
            raise AssertionError(f"Native C output {native_output!r} differs from {expected!r}")
        run("bend", str(SOURCE), "-o", str(js))
        if js.stat().st_size < 100:
            raise AssertionError("JavaScript was not generated")
        run("node", "--check", str(js))
        javascript_output = run("node", str(js))
        if javascript_output != expected:
            raise AssertionError(f"Node output {javascript_output!r} differs from {expected!r}")
        print("PASS C source emission, native compile+run, and Node JS execution: all print 42")

        module = out / "board.mjs"
        run("bend", str(BOARD), "-o", str(module))
        caller = out / "caller.mjs"
        caller.write_text('import Board from "./board.mjs";\n'
                          'console.log(Board.index(3, 2));\n', encoding="utf-8")
        assert run("node", str(caller)) == "11"
        print("PASS Node imports generated Bend ES module and calls index(3, 2)")

        # Same balanced workload with a larger depth and a GPU-marked call.
        # JS is sequential: this checks syntax and the result, not a GPU.
        gpu = out / "gpu_demo.bend"
        original = PARALLEL.read_text(encoding="utf-8")
        assert original.count("count_leaves(8n)") == 1
        gpu.write_text(original.replace("count_leaves(8n)", "count_leaves!(16n)"),
                       encoding="utf-8")
        run("bend", str(gpu), "--check-only")
        gpu_js = out / "gpu_demo.js"
        run("bend", str(gpu), "-o", str(gpu_js))
        assert run("node", str(gpu_js)) == "65536"
        print("PASS GPU-marked call on sequential JS target; no GPU performance claim")

        # Evaluate the waveform length without opening an audio device.
        waveform = out / "waveform.bend"
        audio_source = AUDIO.read_text(encoding="utf-8")
        marker = "def main() -> IO(Unit):"
        assert audio_source.count(marker) == 1
        waveform.write_text(audio_source.split(marker)[0] +
                            "def main() -> Nat:\n"
                            "  List.length(&2, F32, tone(10000n, 0))\n",
                            encoding="utf-8")
        assert run("bend", str(waveform)) == "10000n"
        run("bend", str(AUDIO), "--check-only")
        print("PASS waveform length 10000; Audio device playback not tested")

if __name__ == "__main__":
    main()
