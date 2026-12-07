"""Chapters 22-23: static scope contracts and independent finite oracles.

This is not a Bend execution, general N x N proof, or PDF verification.
"""
from collections import deque
from itertools import combinations
from pathlib import Path
import re
import unittest
from chapter_identity import chapter_includes_heading

ROOT = Path(__file__).resolve().parents[1]

def read(path):
    return (ROOT / path).read_text(encoding="utf-8")

def sections(number):
    body = chapter_includes_heading(read("Intermediate_Textbook.tex"), number)
    marks = list(re.finditer(r"^\\section\{([^}\n]+)\}", body, flags=re.M))
    return [(m.group(1), body[m.end():marks[i+1].start() if i+1 < len(marks) else len(body)])
            for i, m in enumerate(marks)]

def neighbors(i, n=4):
    x, y = i % n, i // n
    return {ny*n+nx for ny in range(max(0,y-1),min(n,y+2))
            for nx in range(max(0,x-1),min(n,x+2)) if (nx,ny)!=(x,y)}

def reveal(i, opened, mines):
    queue = deque([i])
    while queue:
        j = queue.popleft()
        if j in opened or j in mines:
            continue
        opened.add(j)
        if not (neighbors(j) & mines):
            queue.extend(neighbors(j))

class Chapter22And23Review(unittest.TestCase):
    def test_counts(self):
        self.assertEqual(len(sections(22)), 11)
        self.assertEqual(len(sections(23)), 5)
        sections22 = dict(sections(22))
        self.assertIn("公開情報と真の地雷配置を分離", sections22["候補配置を手で比べてみる"])
        self.assertIn("候補の全列挙は盤面が大きくなると指数的", sections22["公開情報だけで確定手を数え上げる"])
        self.assertNotIn("候補生成と検証を繰り返す", sections22)
        self.assertNotIn("候補盤面を実際に解いてから採用する", sections22)
        self.assertIn("推測不要な盤面を生成する機能は通常版に含めません",
                      sections22["推論の証明書を、別の処理で検査する"])
        self.assertIn("並列（21章）", dict(sections(23))["機能から探すための索引"])
        self.assertIn("File（7章）", dict(sections(23))["機能から探すための索引"])

    def test_local_inference_has_four_outcomes_and_narrow_law(self):
        code = read("src/14_local_inference.bend")
        body = dict(sections(22))["最小の推論規則をBend 2で書く"]
        for s in ("infer(0, 3)", "infer(3, 3)", "infer(1, 3)",
                  "infer(4, 2)", "law zero_remaining_is_safe_for_three"):
            self.assertIn(s, code)
        self.assertIn("四種類の名前が一行ずつ表示", body)
        for name in ("AllSafe", "AllMines", "Unknown", "Inconsistent"):
            self.assertIn(f'"{name}"', code)
        self.assertIn("盤面全体を証明したものではありません", body)

    def test_manual_transfer_is_not_automatic_fixed_point(self):
        manual = read("minesweeper/nxn_public_three_step.bend")
        fixed = read("minesweeper/nxn_public_many_fixpoint.bend")
        self.assertIn("show_decision(first())", manual)
        self.assertIn("show_decision(second())", manual)
        self.assertIn("show_decision(third())", manual)
        self.assertNotIn("first() + second() + third()", manual)
        for s in ("type Clue is Data:", "def one_round(", "def iterate("):
            self.assertIn(s, fixed)
        body = dict(sections(22))["公開数字をリストで渡し、固定点まで繰り返す"]
        self.assertIn("Limit", body)
        appendix = read("Intermediate_Textbook.tex").split(r"\chapter*{付録A：検証環境と保証範囲}", 1)[1]
        for s in ("19,683", "8,631", "1,672", "19条件"):
            self.assertIn(s, appendix)
            self.assertNotIn(s, body)

    def test_python_certificate_checker_does_not_import_producer(self):
        producer = read("scripts/emit_single_clue_witness.py")
        checker = read("scripts/audit_single_clue_witness.py")
        self.assertIn("from nxn_single_clue_certificate import certify", producer)
        self.assertIn("from nxn_single_clue_checker import Deduction, replay", checker)
        self.assertNotIn("from nxn_single_clue_certificate import", checker)
        self.assertIn("盤面全体に整合する地雷配置",
                      dict(sections(22))["推論の証明書を、別の処理で検査する"])

    def test_two_clue_difference_is_not_general_solver(self):
        code = read("minesweeper/nxn_public_pair_gap.bend")
        self.assertIn("Subset.infer(", code)
        self.assertIn("[0, 2, 3, 5, 6, 7, 8]", code)
        body = dict(sections(22))["二数字の差集合で、固定点の先へ進む"]
        for s in ("New safe: 6 7 8", "未知近傍集合を手で渡す"):
            self.assertIn(s, body)
        appendix = read("Intermediate_Textbook.tex").split(r"\chapter*{付録A：検証環境と保証範囲}", 1)[1]
        for s in ("560公開状態", "48状態"):
            self.assertIn(s, appendix)

    def test_independent_four_by_four_model_count(self):
        models = [set(pair) for pair in combinations(range(16), 1)
                  if 0 not in pair and len(neighbors(0) & set(pair)) == 1]
        self.assertEqual(models, [{1}, {4}, {5}])
        self.assertTrue(all(15 not in model for model in models))
        self.assertEqual(len(list(combinations(range(16), 2))), 120)
        def models_for(clues):
            return [set(pair) for pair in combinations(range(16), 2)
                    if all(i not in pair and len(neighbors(i) & set(pair)) == clue
                           for i, clue in clues)]
        one = models_for([(0, 0)])
        two = models_for([(0, 0), (15, 1)])
        self.assertEqual((len(one), len(two)), (66, 24))
        for candidates, opened in ((one, {0}), (two, {0, 15})):
            safe = set(range(16)) - opened - set.union(*candidates)
            self.assertEqual(safe, {1, 4, 5})
        order = [title for title, _ in sections(22)]
        progression = ["最小の推論規則をBend 2で書く",
                       "一つの数字の確定情報を、次の数字へ渡す",
                       "公開数字をリストで渡し、固定点まで繰り返す",
                       "複数の数字から推論する",
                       "二数字の差集合で、固定点の先へ進む",
                       "候補配置を手で比べてみる",
                       "公開情報だけで確定手を数え上げる",
                       "公開数字を一つ増やして比べる",
                       "公開数字三つをBendの推論器へつなぐ",
                       "推論の証明書を、別の処理で検査する"]
        indices = [order.index(title) for title in progression]
        self.assertEqual(indices, sorted(indices))
        self.assertIn("まず一数字規則に限定", dict(sections(22))["推論の証明書を、別の処理で検査する"])
        self.assertIn("候補数、確定安全集合、確定地雷集合は別々の値として扱います",
                      dict(sections(22))["公開数字三つをBendの推論器へつなぐ"])

    def test_public_bitmasks_and_bounded_three_clue_solver(self):
        code = read("minesweeper/public_solver.bend")
        self.assertIn("Public{opened: List<&2, Number>}", code)
        self.assertIn("U32.is_eq(count, 0)", code)
        self.assertIn("Solver.Number{15, 0}", read("minesweeper/public_two_corners.bend"))
        self.assertEqual(sum(1 << i for i in (1,4,5,10,11,14)), 19506)
        bridge = read("minesweeper/nxn_public_three_bridge.bend")
        self.assertIn("with_total_guard", bridge)
        self.assertIn("n * n - Sets.size(revealed)", bridge)
        body = dict(sections(22))["公開数字三つをBendの推論器へつなぐ"]
        for s in ("Models: 2", "Safe: 3 4 5", "Mines: 1", "候補数は2", "True{}", "False{}"):
            self.assertIn(s, body)

    def test_independent_replay_of_fixed_no_guess_certificate(self):
        mines, opened = {13, 15}, set()
        self.assertEqual(sum(1 << i for i in mines), 40960)
        counts = []
        for click in (0, 12, 14):
            self.assertNotIn(click, mines)
            reveal(click, opened, mines)
            counts.append(len(opened))
        self.assertEqual(counts, [12, 13, 14])
        self.assertEqual(opened, set(range(16)) - mines)
        generator = read("minesweeper/noguess_generator.bend")
        self.assertIn("Session.click(Session.new(mask), 0)", generator)
        self.assertIn("Solver.provably_safe(visible)", generator)
        self.assertIn("continue_play(16n", generator)
        # Preserve the existing finite research regression, not a publication gate.
        body = read("Intermediate_Textbook.tex")
        self.assertNotIn("bend examples/minesweeper/noguess_generator.bend", body)

    def test_final_api_pipeline_and_three_distinct_gates(self):
        code = read("src/17_list_pipeline.bend")
        for s in ("List.range(4n)", "Nat.is_lt(n, 3n)", "List.filter", "List.foldl"):
            self.assertIn(s, code)
        self.assertEqual(sum(i for i in range(4) if i < 3), 3)
        self.assertIn("3n", dict(sections(23))["知らない関数を最小例で試す"])
        body = dict(sections(23))["三つの確認を一緒にしない"]
        for s in ("型検査", "実行テスト", "形式的証明"):
            self.assertIn(s, body)

if __name__ == "__main__":
    unittest.main()
