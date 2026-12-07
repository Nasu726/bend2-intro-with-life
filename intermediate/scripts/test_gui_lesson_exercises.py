#!/usr/bin/env python3
"""Run headless image, App-event, board-rule and coordinate exercise variants."""
from pathlib import Path
import os
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[1]
SAMPLES = ROOT / "src"

def run(*argv):
    p = subprocess.run(argv, cwd=ROOT.parent, capture_output=True, text=True,
                       timeout=180, env=dict(os.environ, BEND_NO_TELEMETRY="1"))
    if p.returncode:
        raise AssertionError(f"{argv}: {p.stdout}\n{p.stderr}")
    return p.stdout.strip()

def replace_once(src, old, new):
    assert src.count(old) == 1, old
    return src.replace(old, new)

def main():
    tex = (ROOT / "Intermediate_Textbook.tex").read_text(encoding="utf-8")
    def listing(caption):
        marker = r"\begin{lstlisting}[caption={" + caption + "}]"
        assert tex.count(marker) == 1
        return tex.split(marker, 1)[1].split(r"\end{lstlisting}", 1)[0].strip() + "\n"

    with tempfile.TemporaryDirectory() as tmp:
        root = Path(tmp)
        def source(name):
            return (SAMPLES / name).read_text(encoding="utf-8")
        def verify(name, program, expected):
            path = root / (name + ".bend")
            path.write_text(program, encoding="utf-8")
            run("bend", str(path), "--check-only")
            actual = run("bend", str(path)).splitlines()
            assert actual == expected, (name, actual, expected)

        image = source("31_image_quadrants.bend")
        base_icon = "def make_icon() -> Image:\n  Qua{Pix{16711680}, Pix{0}, Pix{0}, Pix{0}}\n"
        verify("image_blue", replace_once(image, "Pix{16711680}", "Pix{255}"), ["255"])
        verify("image_bottom_right", replace_once(image,
               "Qua{Pix{16711680}, Pix{0}, Pix{0}, Pix{0}}",
               "Qua{Pix{0}, Pix{0}, Pix{0}, Pix{16711680}}"), ["0"])
        verify("image_nested", replace_once(image, base_icon,
               listing("左上をもう一段分割する")), ["255"])
        print("PASS chapter 11: blue / bottom-right / nested image 255/0/255", flush=True)

        gui = source("07_gui_hello.bend")
        main_anchor = "def main() -> IO(Unit):"
        assert gui.count(main_anchor) == 1
        headless = gui.split(main_anchor)[0] + listing("ウィンドウなしでイベントの処理を検査する")
        verify("tick_headless", headless, ["7", "8", "Close"])
        verify("tick_twice", replace_once(headless, "[Mouse{0, 0, 0, True{}}]",
               "[Mouse{0, 0, 0, True{}}, Mouse{0, 0, 0, True{}}]"), ["7", "9", "Close"])
        mouse = source("32_mouse_events.bend")
        verify("mouse_release", replace_once(mouse, "Mouse{64, 32, 0, True{}}",
               "Mouse{64, 32, 0, False{}}"), ["None", "None"])
        print("PASS chapter 12: synthetic event branches and mouse release (no window)", flush=True)

        flag = source("09_minesweeper_status.bend")
        verify("flag_twice", replace_once(flag, "is_flag(flip_flag(Hidden{}))",
               "is_flag(flip_flag(flip_flag(Hidden{})))"), ["0"])
        neighbors = source("10_board_neighbors.bend")
        main_anchor = "def main() -> IO(Unit):"
        assert neighbors.count(main_anchor) == 1
        program = neighbors.split(main_anchor)[0] + listing("三つの位置の隣接地雷数を個別に表示する")
        coords = [(0, 1), (1, 1), (3, 3)]
        expected = [str(int(max(abs(x), abs(y)) == 1)) for x, y in coords]
        verify("neighbor_corner", program, expected)
        print("PASS chapter 13: flag twice and corner clues 1/1/0", flush=True)

        hit = source("23_cell_hit_test.bend")
        assert hit.count(main_anchor) == 1
        body = listing("六つの画素境界を個別に表示する")
        body = replace_once(body, "    show_hit(0, 256)\n",
                            "    Unit <- show_hit(0, 256)\n"
                            "    Unit <- show_hit(0, 32)\n"
                            "    show_hit(255, 256)\n")
        verify("hit_extended", hit.split(main_anchor)[0] + body,
               ["Some 0", "Some 0", "Some 1", "Some 63", "None", "None", "Some 8", "None"])
        print("PASS chapter 14: additional row boundary and outside Some 8/None", flush=True)

if __name__ == "__main__":
    main()
