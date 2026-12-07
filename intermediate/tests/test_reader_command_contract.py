"""Verify learner command paths and introductory execution instructions."""
from pathlib import Path
import re
import sys
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / 'scripts'))
from build_reader_bundle import INTERMEDIATE_EXAMPLES, INTERMEDIATE_GAME_FILES, readme

ROOT = Path(__file__).resolve().parents[1]
REPO = ROOT.parent

class ReaderCommandContract(unittest.TestCase):
    def test_literal_example_commands_resolve_to_sources(self):
        tex = (ROOT / "Intermediate_Textbook.tex").read_text(encoding="utf-8")
        paths = set(re.findall(r"\bbend (examples/[\w/.+-]+\.bend)", tex))
        self.assertGreaterEqual(len(paths), 50)
        shipped = {'examples/' + name for name in INTERMEDIATE_EXAMPLES}
        shipped |= {'examples/minesweeper/' + name for name in INTERMEDIATE_GAME_FILES}
        self.assertFalse(paths - shipped, sorted(paths - shipped))
        for example in sorted(paths):
            with self.subTest(example=example):
                relative = example.removeprefix("examples/")
                source = ROOT / relative if relative.startswith("minesweeper/") else ROOT / "src" / relative
                self.assertTrue(source.is_file(), source)

    def test_every_sample_has_a_command_in_its_section(self):
        tex = (ROOT / "Intermediate_Textbook.tex").read_text(encoding="utf-8")
        sections = re.split(r"(?=^\\(?:chapter|section|part)\{)", tex, flags=re.M)
        seen = []
        for section in sections:
            for name in re.findall(r"\\sample\{([^}]+)\}", section):
                seen.append(name)
                with self.subTest(sample=name):
                    self.assertIn("bend examples/" + name, section)
        self.assertEqual(len(seen), 56)
        self.assertEqual(set(seen), set(INTERMEDIATE_EXAMPLES))

    def test_readme_entry_points_resolve_to_bundle(self):
        guide = readme("intermediate")
        shipped = {'examples/' + name for name in INTERMEDIATE_EXAMPLES}
        shipped |= {'examples/minesweeper/' + name for name in INTERMEDIATE_GAME_FILES}
        paths = set(re.findall(r"\bbend (examples/[\w/.+-]+\.bend)", guide))
        self.assertFalse(paths - shipped, sorted(paths - shipped))
        self.assertLess(guide.index("bend examples/01_set.bend"),
                        guide.index("bend examples/minesweeper/nxn_gui_status_app.bend"))
        self.assertIn("Bend 2.0.39", guide)
        self.assertIn("推測不要な盤面を生成する機能は本書の完成対象ではありません", guide)

    def test_repository_only_commands_are_explicit(self):
        tex = (ROOT / "Intermediate_Textbook.tex").read_text(encoding="utf-8")
        body = tex.split(r"\section{推論の証明書を、別の処理で検査する}", 1)[1].split(r"\section{", 1)[0]
        self.assertIn("配布 ZIPだけでは実行できません", body)
        for path in re.findall(r"python3 (intermediate/scripts/[\w/.+-]+\.py)", body):
            self.assertTrue((REPO / path).is_file(), path)
        intro = tex.split(r"\section*{教材の使い方}", 1)[1].split(r"\section*{学ぶ内容の見取り図}", 1)[0]
        for term in ("Bend 2.0.39", "Lean 4", "デスクトップ環境", "コピーしてから変更"):
            self.assertIn(term, intro)

if __name__ == "__main__":
    unittest.main()
