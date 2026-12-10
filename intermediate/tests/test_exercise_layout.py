"""Editorial structure: keep each exercise, separate independent tasks."""
from pathlib import Path
import re
import sys
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))
from audit_section_flow import command_bodies


class ExerciseLayoutTest(unittest.TestCase):
    def setUp(self):
        tex = (ROOT / "Intermediate_Textbook.tex").read_text(encoding="utf-8")
        self.exercises = command_bodies(tex, "exercise")

    def test_independent_tasks_have_numbered_items(self):
        self.assertEqual(len(self.exercises), 57)
        multi = [body for body in self.exercises if r"\begin{exerciseitems}" in body]
        self.assertEqual(len(multi), 52)
        for body in multi:
            self.assertEqual(body.count(r"\begin{exerciseitems}"), 1)
            self.assertEqual(body.count(r"\end{exerciseitems}"), 1)
            content = body.split(r"\begin{exerciseitems}", 1)[1].split(r"\end{exerciseitems}", 1)[0]
            items = re.split(r"(?m)^\\item ", content.strip())
            self.assertEqual(items[0], "")
            self.assertGreaterEqual(len(items) - 1, 2)
            self.assertTrue(all(item.strip() for item in items[1:]))

    def test_storage_experiments_protect_existing_data(self):
        body = next(b for b in self.exercises if "必要な保存データを使って実験しない" in b)
        self.assertLess(body.index("必要な保存データ"), body.index(r"\begin{exerciseitems}"))
        for phrase in ("使い捨ての作業ディレクトリ", "退避したファイルを戻します", "橙4個", "赤3個"):
            self.assertIn(phrase, body)


if __name__ == "__main__":
    unittest.main()
