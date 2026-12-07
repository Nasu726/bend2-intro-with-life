#!/usr/bin/env python3
"""Run the chapter 5 and 16 listings and one-token/line mutations."""
from pathlib import Path
import tempfile
from test_proof_exercises import bend, accepted, rejected, replace_once

ROOT = Path(__file__).resolve().parents[1]

def listing(tex, caption):
    marker = r"\begin{lstlisting}[caption={" + caption + "}]"
    assert tex.count(marker) == 1, caption
    return tex.split(marker, 1)[1].split(r"\end{lstlisting}", 1)[0].strip() + "\n"

def check_rejected(path):
    result = bend(path, "--check-only", allow_fail=True)
    if result.returncode == 0:
        raise AssertionError(f"Expected type/quantity rejection: {path.name}\n{result.stdout}\n{result.stderr}")

def verify():
    tex = (ROOT / "Intermediate_Textbook.tex").read_text(encoding="utf-8")
    with tempfile.TemporaryDirectory() as tmp:
        root = Path(tmp)
        def write(name, src):
            path = root / name
            path.write_text(src, encoding="utf-8")
            return path

        quantity = listing(tex, "数値を二度利用する")
        good = write("quantity_demo.bend", quantity)
        bend(good, "--check-only")
        assert bend(good).stdout.strip() == "14"
        check_rejected(write("quantity_bad.bend", replace_once(quantity, "+x: U32", "x: U32")))
        print("PASS chapter 5: reusable U32=14, affine duplicate rejected", flush=True)

        array = listing(tex, "許可された操作で配列を複製する")
        bend(write("array_copies.bend", array), "--check-only")
        bad = replace_once(array, "copies(a: Array<U32>)", "copies(+a: Array<U32>)")
        bad = replace_once(bad, "Array.clone(U32, a)", "(a, a)")
        check_rejected(write("array_bad.bend", bad))
        print("PASS chapter 5: Array.clone accepted, +Array duplicate rejected", flush=True)

        exists = (ROOT / "src/52_pair_exists.bend").read_text(encoding="utf-8")
        original = write("exists_good.bend", exists)
        accepted(original)
        assert bend(original).stdout.strip().splitlines() == ["Coordinate sum: 3", "Witness: 2"]
        changed = write("exists_coordinate.bend", replace_once(exists, "Tuple{1, 2}", "Tuple{4, 5}"))
        accepted(changed)
        assert bend(changed).stdout.strip().splitlines() == ["Coordinate sum: 9", "Witness: 2"]
        bad = write("exists_bad.bend", replace_once(exists, "Tuple{2n, {==}}", "Tuple{1n, {==}}"))
        rejected(bad)
        print("PASS chapter 5: independent Pair change=9, witness unchanged=2; wrong dependent witness rejected", flush=True)

        chain = listing(tex, "二つの等式の証拠をつなぐ")
        accepted(write("chain_nat.bend", chain))
        rejected(write("chain_bad.bend", replace_once(chain, "  %bc : {a == _ : Nat}\n", "")))
        print("PASS chapter 16: transitive equality accepted; missing rewrite rejected", flush=True)

if __name__ == "__main__":
    verify()
