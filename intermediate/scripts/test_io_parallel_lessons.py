#!/usr/bin/env python3
"""Chapter 8/9/19 finite observations, without editing shipped examples."""
from pathlib import Path
import os
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[1]
SAMPLES = ROOT / "src"

def run(*argv, env=None):
    p = subprocess.run(argv, cwd=ROOT.parent, capture_output=True, text=True,
                       timeout=180, env=env or dict(os.environ, BEND_NO_TELEMETRY="1"))
    if p.returncode:
        raise AssertionError(f"{argv}: {p.stdout}\n{p.stderr}")
    return p.stdout.strip()

def replace_once(src, old, new):
    assert src.count(old) == 1, old
    return src.replace(old, new)

def main():
    with tempfile.TemporaryDirectory() as tmp:
        root = Path(tmp)
        env_source = root / "env_demo.bend"
        env_source.write_text(replace_once(
            (SAMPLES / "19_environment.bend").read_text(encoding="utf-8"),
            'IO.get_env("PATH")', 'IO.get_env("BEND_LESSON_VALUE")'), encoding="utf-8")
        native = root / "env_demo"
        run("bend", str(env_source), "--check-only")
        run("bend", str(env_source), "-o", str(native))
        for value, want in ((None, "0"), ("", "0"), ("BEND", "4")):
            env = dict(os.environ, BEND_NO_TELEMETRY="1")
            env.pop("BEND_LESSON_VALUE", None)
            if value is not None:
                env["BEND_LESSON_VALUE"] = value
            assert run(str(native), env=env) == want, value
        print("PASS chapter 8: absent/empty/BEND environment lengths 0/0/4", flush=True)

        tex = (ROOT / "Intermediate_Textbook.tex").read_text(encoding="utf-8")
        marker = r"\begin{lstlisting}[caption={閉じたチャネルからの受信を追加する}]"
        assert tex.count(marker) == 1
        snippet = tex.split(marker, 1)[1].split(r"\end{lstlisting}", 1)[0].strip("\n")
        source = (SAMPLES / "53_chan_poll.bend").read_text(encoding="utf-8")
        poll = root / "poll_closed.bend"
        poll.write_text(replace_once(source, "    Chan.close(U32, chan)", snippet),
                        encoding="utf-8")
        run("bend", str(poll), "--check-only")
        assert run("bend", str(poll)).splitlines() == ["0", "9", "100"]
        print("PASS chapter 9: Wait / buffered value / closed channel 0/9/100", flush=True)

        source = SAMPLES / "06_parallel.bend"
        native = root / "leaves"
        js = root / "leaves.js"
        run("bend", str(source), "-o", str(native))
        run("bend", str(source), "-o", str(js))
        for command in ((str(native), "--threads", "1"),
                        (str(native), "--threads", "8"), ("node", str(js))):
            assert run(*command) == "256", command
        print("PASS chapter 19: CPU 1/8 threads and Node all return 256", flush=True)
        run("bend", str(SAMPLES / "26_audio_open.bend"), "--check-only")
        print("PASS chapter 20: Audio typecheck only", flush=True)

if __name__ == "__main__":
    main()
