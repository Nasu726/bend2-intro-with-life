"""Regression checks for the common-game introduction and terminology revision."""
from pathlib import Path
import re
import unittest

ROOT = Path(__file__).resolve().parents[1]
TEX = (ROOT / "Intermediate_Textbook.tex").read_text(encoding="utf-8")
INTRO = TEX.split(r"\chapter*{本書で作るマインスイーパー}", 1)[1].split(r"\chapter*{本書の読み方}", 1)[0]
CHAPTERS = re.split(r"(?=^\\chapter\{)", TEX, flags=re.M)[1:]


class IntroAndTerminologyTest(unittest.TestCase):
    def test_intro_precedes_first_examples(self):
        self.assertEqual(len(CHAPTERS), 23)
        self.assertLess(TEX.index(r"\chapter*{本書で作るマインスイーパー}"),
                        TEX.index(r"\chapter{Baseを調べる}"))
        self.assertIn(r"\addcontentsline{toc}{chapter}{本書で作るマインスイーパー}", INTRO)
        for term in ("座標", "公開", "旗", "連鎖公開", "勝利", "敗北", "固定した4×4", "完成版は10×10", "配置前の旗操作は無作用"):
            self.assertIn(term, INTRO)
        self.assertIn("冒頭のルール", CHAPTERS[0])

    def test_figure_matches_mine_truth_and_flood(self):
        nums = re.search(r"\\foreach \\x/\\y/\\n in \{([^}]+)\}", INTRO)
        hidden = re.search(r"\\foreach \\x/\\y in \{([^}]+)\}", INTRO)
        self.assertIsNotNone(nums)
        self.assertIsNotNone(hidden)
        triples = [tuple(map(int, x.split("/"))) for x in nums[1].split(",")]
        visible = {(x, y): n for x, y, n in triples}
        covered = {tuple(map(int, x.split("/"))) for x in hidden[1].split(",")}
        all_cells = {(x, y) for x in range(4) for y in range(4)}
        self.assertEqual(len(triples), len(visible))
        self.assertEqual(set(visible) | covered, all_cells)
        self.assertFalse(set(visible) & covered)
        # The second board is shifted seven columns; M is drawn at (8.5,-1.5).
        self.assertRegex(INTRO, r"at \(8\.5,-1\.5\) \{M\}")
        self.assertRegex(INTRO, r"at \(1\.5,-1\.5\) \{F\}")
        mine = (1, 1)
        self.assertIn(mine, covered)
        def neighbors(c):
            return {p for p in all_cells if p != c and max(abs(p[0]-c[0]), abs(p[1]-c[1])) == 1}
        for cell, number in visible.items():
            self.assertEqual(number, int(mine in neighbors(cell)), cell)
        seen, pending = set(), [(3, 0)]
        while pending:
            cell = pending.pop()
            if cell in seen or cell == mine:
                continue
            seen.add(cell)
            if mine not in neighbors(cell):
                pending.extend(neighbors(cell) - seen)
        self.assertEqual(seen, set(visible))
        self.assertEqual(len(seen), 12)

    def test_terms_are_explained_where_used(self):
        for n, terms in [(3, ("多相性", "述語", "畳み込み", "高階関数")),
                         (5, ("代数的データ型", "直和型", "直積型", "依存型")),
                         (6, ("参照透過性", "副作用", "IO.pure", "IO.bind",
                              "Maybe.pure", "Maybe.bind", "Result.pure", "Result.bind",
                              "左・右単位律と結合律", "同じ意味ではありません")),
                         (12, ("ラムダ式",))]:
            for term in terms:
                self.assertIn(term, CHAPTERS[n-1], (n, term))
        self.assertIn("付け外しする完成版の操作とは別", CHAPTERS[4])
        self.assertIn("モナド則そのものの形式的証明は扱いません", CHAPTERS[5])
        index = CHAPTERS[22].split(r"\section{機能から探すための索引}", 1)[1].split(r"\section{", 1)[0]
        for term in ("高階関数", "直和型", "直積型", "モナド", "IO.bind", "Maybe.bind", "Result.bind", "ラムダ式"):
            self.assertIn(term, index)
        for path in (ROOT / "README.md", ROOT.parent / "scripts/build_reader_bundle.py"):
            self.assertIn("本書で作るマインスイーパー", path.read_text(encoding="utf-8"))
        solution = (ROOT / "solutions/05_10_io_exercises.md").read_text(encoding="utf-8")
        self.assertIn("右クリックとは異なります", solution)
        self.assertIn("モナド則の形式的証明を主張しません", solution)
