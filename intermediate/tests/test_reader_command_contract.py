"""Verify learner command paths and introductory execution instructions."""
from pathlib import Path
import re
import unittest

ROOT = Path(__file__).resolve().parents[1]
REPO = ROOT.parent

class ReaderCommandContract(unittest.TestCase):
    def test_literal_example_commands_resolve_to_sources(self):
        tex = (ROOT / "Intermediate_Textbook.tex").read_text(encoding="utf-8")
        paths = set(re.findall(r"\bbend (examples/[\w/.+-]+\.bend)", tex))
        self.assertGreaterEqual(len(paths), 50)
        for example in sorted(paths):
            with self.subTest(example=example):
                relative = example.removeprefix("examples/")
                source = ROOT / relative if relative.startswith("minesweeper/") else ROOT / "src" / relative
                self.assertTrue(source.is_file(), source)

    def test_repository_only_commands_are_explicit(self):
        tex = (ROOT / "Intermediate_Textbook.tex").read_text(encoding="utf-8")
        body = tex.split(r"\section{推論の証明書を、別の処理で検査する}", 1)[1].split(r"\section{", 1)[0]
        self.assertIn("読者ZIPだけでは実行できません", body)
        for path in re.findall(r"python3 (intermediate/scripts/[\w/.+-]+\.py)", body):
            self.assertTrue((REPO / path).is_file(), path)
        intro = tex.split(r"\section*{教材の使い方}", 1)[1].split(r"\section*{学ぶ内容の見取り図}", 1)[0]
        for term in ("Bend 2.0.39", "Lean 4", "デスクトップ環境", "コピーしてから変更"):
            self.assertIn(term, intro)

if __name__ == "__main__":
    unittest.main()
