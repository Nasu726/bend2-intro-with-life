"""Structural regression for the 23-chapter intermediate Bend textbook.

This checks presence, not pedagogical quality or actual execution. Each chapter
still needs human editorial review and its examples need independent runtime CI.
"""
from pathlib import Path
import re
import unittest
from chapter_identity import LEGACY_TITLES, CURRENT_ORDER

ROOT = Path(__file__).resolve().parents[1]
TEX = ROOT / "Intermediate_Textbook.tex"
CHAPTER = re.compile(r"^\\chapter\{([^}\n]+)\}", re.MULTILINE)


def chapter_blocks(source: str) -> list[tuple[str, str]]:
    headers = list(CHAPTER.finditer(source))
    return [
        (match.group(1), source[match.end():headers[i + 1].start() if i + 1 < len(headers) else len(source)])
        for i, match in enumerate(headers)
    ]


class ChapterFlowTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        source = TEX.read_text(encoding="utf-8")
        body, cls.appendix = source.split(r"\chapter*{付録A：検証環境と保証範囲}", 1)
        cls.physical_chapters = chapter_blocks(body)
        by_title = dict(cls.physical_chapters)
        cls.chapters = [(title, by_title[title]) for title in LEGACY_TITLES]

    def test_exactly_23_chapters(self):
        self.assertEqual(len(self.physical_chapters), 23)
        self.assertEqual([title for title, _ in self.physical_chapters],
                         [LEGACY_TITLES[i - 1] for i in CURRENT_ORDER])

    def test_current_chapter_map_matches_physical_order(self):
        mapping = (ROOT / "CHAPTER_MAP.md").read_text(encoding="utf-8")
        rows = re.findall(r"^\| (\d+) \| (\d+) \| (.+) \|$", mapping, re.MULTILINE)
        self.assertEqual(len(rows), 23)
        for old, new, title in rows:
            self.assertEqual(LEGACY_TITLES[int(old) - 1], title)
            self.assertEqual(self.physical_chapters[int(new) - 1][0], title)
        self.assertEqual({int(new) for _, new, _ in rows}, set(range(1, 24)))

    def test_every_chapter_has_goal_code_and_exercise(self):
        for number, (title, body) in enumerate(self.chapters, 1):
            with self.subTest(chapter=number, title=title):
                self.assertIn(r"\sectiongoal{", body)
                self.assertTrue(any(mark in body for mark in (
                    r"\begin{lstlisting}", r"\sample{", r"\begin{terminalbox}")))
                self.assertIn(r"\exercise{", body)

    def test_file_and_clock_lessons_are_not_lost(self):
        self.assertIn("File.read_bytes", self.chapters[6][1])
        self.assertIn("45_binary_file.bend", self.chapters[6][1])
        self.assertIn("IO.now", self.chapters[7][1])
        self.assertIn("IO.sleep", self.chapters[7][1])
        self.assertIn("46_elapsed_clock.bend", self.chapters[7][1])

    def test_file_and_clock_verified_lesson_sections(self):
        chapter7, chapter8 = self.chapters[6][1], self.chapters[7][1]
        self.assertIn("54_binary_chunks.bend", chapter7)
        self.assertIn("55_clock_intervals.bend", chapter8)
        self.assertIn("4回目の空リスト", chapter7)
        self.assertIn("3回実行", self.appendix)
        self.assertIn("付録A", chapter8)
        for number, chapter in ((7, chapter7), (8, chapter8)):
            with self.subTest(chapter=number):
                self.assertIn("付録A", chapter)
                self.assertIn(r"\exercise{", chapter)

    def test_chapter21_gui_save_explains_verified_boundary(self):
        chapter = self.chapters[20][1]
        for phrase in ("nxn_gui_app_store.bend", "nxn_gui_history.bend",
                       "nxn_gui_store.bend", "BEND2-GUI-1|20261029|0|199|END",
                       "原子的な保存ではありません", "付録A"):
            with self.subTest(phrase=phrase):
                self.assertIn(phrase, chapter)
        self.assertIn(r"\exercise{", chapter)

    def test_chapter18_gui_claim_matches_verified_platform_scope(self):
        chapter = self.chapters[17][1]
        for phrase in ("Linux X11仮想デスクトップ", "S/Lキー", "物理GPU",
                       "他OS", "原子的な更新", "有限"):
            with self.subTest(phrase=phrase):
                self.assertIn(phrase, self.appendix)
        self.assertIn("付録A", chapter)
        self.assertNotIn("実際のマウス操作は未検証です", chapter)
        self.assertNotIn("完成したGUIの検証はまだ済んでいません", chapter)
        self.assertNotIn("追加されましたが、0の連鎖公開についても", chapter)
        for phrase in ("保存失敗は赤い32×32画素の四角3個",
                       "失敗時にも盤面を維持", "Linux X11仮想デスクトップ",
                       "物理GPU・他OSでの表示は未検証",
                       "スクリーンリーダーへの通知", "原子的な名前置換はLinux限定で",
                       "保存失敗時の表示と盤面維持"):
            with self.subTest(phrase=phrase):
                self.assertIn(phrase, chapter + self.appendix)
        self.assertNotIn("保存失敗の画面通知、ファイルの原子的な更新は未検証・未実装", chapter)
        self.assertNotIn("読者PDF・ZIPへの反映と配布版のX11検収は残っています", chapter)
        self.assertNotIn("物理GPU・他OS・保存失敗表示などの未確認項目", chapter)

    def test_chapter21_status_gui_is_taught_with_scope(self):
        chapter = self.chapters[20][1]
        for phrase in ("nxn_gui_status_app.bend", "nxn_gui_feedback_store.bend",
                       "保存成功", "読み込み成功", "保存失敗", "読み込み失敗",
                       "緑1個", "青2個", "赤3個", "橙4個",
                       "32画素四方", "U32.is_ge(notice, 4)",
                       "スクリーンリーダー", "原子的な保存",
                       "X11仮想デスクトップ"):
            with self.subTest(phrase=phrase):
                self.assertIn(phrase, chapter)
        self.assertIn(r"\exercise{", chapter)

    def test_gui_status_reader_text_matches_bend_shape_implementation(self):
        chapter = self.chapters[20][1]
        self.assertNotIn(r"通知は\textbf{色だけ}", chapter)
        self.assertNotIn("色だけではない通知", chapter)
        self.assertIn("発展：別の保存方式と比較する", chapter)
        self.assertIn("通常の実習ではこの二つを実行する必要はなく", chapter)
        self.assertIn("def save_state(state: State) -> IO(State):", chapter)
        self.assertIn("def after_load(model: History.Model, result: History.Recovery) -> State:", chapter)
        self.assertNotIn(r"ただし\textbf{失敗を画面に通知する機能は未実装}", chapter)
        gui = (ROOT / "minesweeper" / "nxn_gui_status_app.bend").read_text(encoding="utf-8")
        readme = (ROOT / "README.md").read_text(encoding="utf-8")
        for threshold in (2, 3, 4):
            self.assertIn(f"paint_if(U32.is_ge(notice, {threshold})", gui)
        for phrase in ("緑1個", "青2個", "赤3個", "橙4個", "スクリーンリーダー"):
            self.assertIn(phrase, readme)
        self.assertNotIn("これは色だけの通知", readme)
        self.assertNotIn("失敗の画面通知、原子的", readme)
        self.assertIn("nxn_gui_atomic_store.bend", readme)
        self.assertIn("Atomic.save_atomic_report(model)", gui)


    def test_gui_4x4_and_10x10_scope_is_explicit(self):
        chapter12, chapter21 = self.chapters[11][1], self.chapters[20][1]
        for phrase in ("次章でゲームの状態と盤面を作り", "第12章で入力の境界", "第17章"):
            self.assertIn(phrase, chapter12)
        self.assertNotIn("Start.Stage", chapter12)
        self.assertIn("付録A", chapter21)
        for phrase in ("この4×4 GUIについてCIで確認したのは",
                       "13件のヘッドレス入力検査", "Linux X11仮想デスクトップ"):
            self.assertIn(phrase, self.appendix)
        self.assertNotIn("GUIの現在状態の保存・復元はまだ検収していません", chapter12)
        for phrase in ("nxn_gui_status_app.bend", "原子的な名前置換は有限検証済み",
                       "同一UIDでの同時保存", "スクリーンリーダー"):
            with self.subTest(chapter=21, phrase=phrase):
                self.assertIn(phrase, chapter21 + self.appendix)
        self.assertNotIn("原子的保存候補の配布検収", chapter21)
        self.assertNotIn("通知付きGUIの新候補", chapter21)

    def test_chapter19_two_cell_lesson_is_runnable(self):
        chapter = self.chapters[18][1]
        for phrase in ("56_atomic_two_cells.bend", "Array.atomic.add(array, 1, 7)",
                       "順次実行の観測", "物理GPU", "二回目の更新先を1番から0番"):
            with self.subTest(phrase=phrase):
                self.assertIn(phrase, chapter)
        self.assertIn(r"\sample{56_atomic_two_cells.bend}", chapter)
        self.assertIn(r"\exercise{", chapter)

    def test_main_gui_path_precedes_optional_comparisons(self):
        chapter = self.chapters[20][1]
        headings = (
            r"\section{操作をまとめて再生するCLI実習}",
            r"\section{10×10盤面を二手で最後まで動かす}",
            r"\section{10×10のGUIで初手生成と描画を分ける}",
            r"\section{時間・リセット・保存は境界の仕事}",
            r"\section{10×10のGUIを保存して再開する}",
            r"\section{10×10 GUIの保存結果を画面で確かめる}",
            r"\section{部品から完成へ進むための検査順}",
            r"\section{発展：比較用の4×4 GUIと保存}",
            r"\subsection{4×4のCLIで履歴を保存する}",
            r"\subsection{発展：別の保存方式と比較する}",
        )
        positions = [chapter.index(heading) for heading in headings]
        self.assertEqual(positions, sorted(positions))

    def test_initial_placement_is_distinct_from_active_board_invariant(self):
        ch17, ch21 = self.chapters[16][1], self.chapters[20][1]
        self.assertIn("配置が確定した盤面では", ch17)
        self.assertIn("初手安全のための配置決定", ch17)
        self.assertIn("まず地雷が配置済みの盤面で", ch21)
        self.assertIn("一手目を安全にする", ch21)

    def test_reader_samples_match_bend_verified_fixtures(self):
        for name, fixture in (
            ("54_binary_chunks.bend", "binary_chunks.bend"),
            ("55_clock_intervals.bend", "clock_intervals.bend"),
            ("56_atomic_two_cells.bend", "atomic_two_cells.bend"),
        ):
            with self.subTest(sample=name):
                self.assertEqual(
                    (ROOT / "src" / name).read_bytes(),
                    (ROOT / "scripts" / "fixtures" / fixture).read_bytes(),
                )

    def test_chapter_parser_ignores_sections(self):
        fixture = "\\part{X}\n\\chapter{A}\n\\section{a}\ntext\n\\chapter{B}\n\\exercise{b}"
        self.assertEqual(chapter_blocks(fixture), [("A", "\n\\section{a}\ntext\n"), ("B", "\n\\exercise{b}")])


if __name__ == "__main__":
    unittest.main()
