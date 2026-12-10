#!/usr/bin/env python3
"""Build minimal, deterministic learner ZIPs with solutions and maintainer files excluded.

Usage:
  python3 scripts/build_reader_bundle.py intro
  python3 scripts/build_reader_bundle.py intermediate
"""
from __future__ import annotations

import argparse
from pathlib import Path
import zipfile

ROOT = Path(__file__).resolve().parents[1]
STAMP = (2026, 1, 1, 0, 0, 0)

# Worked examples; finished Life/game reference solutions are excluded.
INTRO_EXAMPLES = (
    "01_hello.bend", "02_arithmetic.bend", "04_array.bend",
    "09_parallel_tree.bend", "10_gpu_tree.bend",
    "11_rule_proofs.bend", "12_affine_probe_INVALID.bend",
    "13_status_adt.bend", "14_list_basics.bend",
    "15_closure.bend", "16_template.bend",
    "17_numbers_strings.bend", "18_module_math.bend",
    "19_module_main.bend", "21_monadic_maybe.bend",
    "24_proof_induction.bend", "27_match_basics.bend",
    "28_data_types.bend", "29_higher_order.bend",
    "30_monad_explicit.bend", "module_math.bend",
)
INTERMEDIATE_EXAMPLES = (
    "01_set.bend", "02_map.bend", "03_list.bend",
    "04_flag_laws.bend", "05_marking.bend",
    "06_parallel.bend", "07_gui_hello.bend",
    "08_args.bend", "09_minesweeper_status.bend",
    "10_board_neighbors.bend", "11_random_io.bend",
    "12_file_write.bend", "13_file_read.bend", "14_local_inference.bend",
    "15_string_parse.bend", "16_map_set_api.bend",
    "17_list_pipeline.bend", "18_array_mutations.bend",
    "19_environment.bend", "20_process_run.bend", "21_io_fork.bend",
    "22_result_and_game.bend",
    "23_cell_hit_test.bend",
    "24_bool_proofs.bend", "25_either_case.bend",
    "26_audio_open.bend", "27_tcp_connect.bend",
    "28_chan_roundtrip.bend",
    "29_io_within.bend", "30_array_clone.bend",
    "31_image_quadrants.bend", "32_mouse_events.bend",
    "33_nat_induction.bend",
    "34_mine_mask_law.bend",
    "35_string_fields.bend", "36_map_missing.bend",
    "37_u32_dimension.bend",
    "38_list_sort.bend",     "39_array_to_list.bend",     "40_list_map.bend",
    "board_index.bend", "42_module_board.bend",
    "43_target_hello.bend", "44_message_boundary.bend",
    "45_binary_file.bend", "46_elapsed_clock.bend",
    "47_tcp_loopback.bend", "48_udp_loopback.bend",
    "49_map_update_delete.bend", "50_set_from_list.bend",
    "51_atomic_counter.bend", "52_pair_exists.bend",
    "53_chan_poll.bend",
    "54_binary_chunks.bend", "55_clock_intervals.bend",
    "56_atomic_two_cells.bend",
)

# Runnable 4x4 replay lesson and its exact relative-import dependencies.
# This is a game engine example, not a solution to the book exercises.
INTERMEDIATE_GAME_FILES = (
    "game.bend", "board.bend", "board4.bend", "flood.bend",
    "session.bend", "start.bend", "cli_replay.bend", "gui.bend",
    "public_solver.bend", "public_two_corners.bend",
    "cli_save.bend",
    # Runnable N x N playthrough and bounded three-clue inference, with imports.
    "nxn_clues.bend",
    "nxn_flood.bend",
    "nxn_full_game.bend",
    "nxn_geometry.bend",
    "nxn_mine_words.bend",
    "nxn_neighbors.bend",
    "nxn_playthrough.bend",
    "nxn_public_local.bend",
    "nxn_public_three_step.bend",
    "nxn_public_neighbors.bend",
    "nxn_public_six_mask.bend",
    "nxn_public_subset.bend",
    "nxn_public_three_bridge.bend",
    "nxn_public_three_small.bend",
    # Chapter 22: variable-count single-clue fixed point and two-clue gap.
    "nxn_public_three_fixpoint.bend",
    "nxn_public_many_fixpoint.bend",
    "nxn_public_pair_gap.bend",
    "nxn_relocate.bend",
    "nxn_step.bend",
    "nxn_terminal.bend",
    "nxn_victory.bend",
    # Chapter 21: 10x10 first-click lazy GUI and exact relative imports.
    "nxn_lazy_game.bend",
    "nxn_gui_adapter.bend",
    "nxn_gui_events.bend",
    "nxn_gui_render.bend",
    "nxn_gui_app.bend",
    # Chapter 21: replayable public history and File-backed S/L GUI.
    "nxn_gui_history.bend",
    "nxn_gui_store.bend",
    "nxn_gui_app_store.bend",
    # Chapter 21: opt-in visible GUI File success/failure indicator.
    "nxn_gui_feedback_store.bend",
    # Linux-only same-directory temporary write and atomic name replacement.
    "nxn_gui_atomic_store.bend",
    "nxn_gui_status_app.bend",
)

def readme(track: str) -> str:
    if track == "intro":
        return """# Bend 2 入門 — 学習用セット

このフォルダのPDFを読み、examples/ のサンプルを動かしてください。
Bend 2 の導入方法は公式ガイドを参照してください:
https://github.com/bendlang/bend/blob/main/guide/GUIDE.md

まず bend examples/01_hello.bend を実行します。
12_affine_probe_INVALID.bend は失敗を観察する専用例です。

ライフゲームの完成版や演習の参考実装はこのZIPには入りません。
必要なときだけリポジトリの src/ を参照してください:
https://github.com/Nasu726/bend2-intro-with-life/tree/main/src

原稿・CI・編集用資料もZIPには含めていません。
ライセンスは同梱のLICENSEを参照してください。
"""
    return """# Bend 2を使いこなす — 学習用セット

## 1. 学習を始める

このZIPを展開し、textbook.pdfを開いてください。Bendの導入は公式ガイドを参照します。
https://github.com/bendlang/bend/blob/v2.0.39/guide/GUIDE.md
本書の検査基準はBend 2.0.39です。異なる版ではAPIが変わる場合があります。

ターミナルで、textbook.pdfとexamples/があるディレクトリへ移動します。
まず次の順に実行します。

```sh
bend examples/01_set.bend
# 1
bend examples/02_map.bend
# 7
bend examples/03_list.bend
# 3n
```

# から始まる行は期待する出力を示すコメントです。
演習では元のサンプルを残し、コピーを変更してください。
通常のBend実習にリポジトリのクローンは不要です。

## 2. 実習に必要な環境

- 通常のBend実習：Bendが必要です。
- 証明（13〜16章）：Lean 4を導入し、bend examples/04_flag_laws.bend --verdict を実行します。33_nat_induction.bendも同様です。
- GUI（9・10・17章）：デスクトップ環境と、Linuxのネイティブビルドではlibx11-devなどが必要です。
- JavaScript生成（21・22章）：生成コードの実行にはNode.jsが必要です。
- Pythonによる独立検査（18章）：リポジトリ限定の発展実習です。ZIPだけでは実行できません。

型検査、実行結果の確認、形式的証明は別の検査です。
GPU・音声などの環境依存例の範囲は本文を参照してください。

## 3. 通常版マインスイーパーで遊ぶ（17章）

Linuxデスクトップ環境で次のGUIを起動します。

```sh
bend examples/minesweeper/nxn_gui_status_app.bend -o minesweeper10status
./minesweeper10status
```

左クリックで公開、右クリックで旗、Rでリセット、Sで保存、Lで復元、Escで終了します。
盤面は左上320×320画素です。ウィンドウ全体は512×512画素です。
別の盤面で遊ぶには ./minesweeper10status 42 のように十進U32のシードを指定します。
引数なしは20261029、Rは同じシードで再開します。
S成功は緑1個、L成功は青2個、S失敗は赤3個、L失敗は橙4個の四角で表示します。
保存先は起動したディレクトリのminesweeper_nxn_save.txtです。
512操作（状態を変えない有効入力を含む）、4096文字の保存上限があります。

このGUIはLinux X11仮想画面の有限操作・保存復元を検証しています。
Sは同じディレクトリの排他的な一時ファイルからGNU mv -fTで名前を置換します。
電源断後の永続性・同一UIDの同時保存・物理GPU・他OS・スクリーンリーダーは未保証です。

画面なしで規則を確かめる場合は、4×4の操作列を再生します。

```sh
bend examples/minesweeper/cli_replay.bend c0 f1 c1
bend examples/minesweeper/cli_save.bend save c0 f1
bend examples/minesweeper/cli_save.bend load
```

c番号=左クリック、f番号=旗、r=リセット。対話式CLIではありません。
保存形式はBEND2-SAVE-1|c0|f1|ENDです。

## 4. 発展実習の実行例（抜粋）

第1〜6章・第9〜16章などの通常サンプルは、本文の各節の実行コマンドに沿って進めてください。次の表は、発展実習で再確認しやすい一部の例です。

| 章 | 実行コマンド | 観察すること |
| --- | --- | --- |
| 7 | `bend examples/45_binary_file.bend` | 4バイトのファイルを作る |
| 7 | `bend examples/54_binary_chunks.bend` | 先のファイルを読み、2・2・0・0を表示 |
| 8 | `bend examples/55_clock_intervals.bend` | 6行の自然数。値は実行ごとに変わる |
| 17 | `bend examples/minesweeper/nxn_playthrough.bend` | Phase: Won / Square: Open 0。指定した二手で勝利 |
| 18 | `bend examples/minesweeper/public_solver.bend` | Safe: 1 4 5 |
| 18 | `bend examples/minesweeper/public_two_corners.bend` | Safe: 1 4 5 10 11 14 |
| 18 | `bend examples/minesweeper/nxn_public_three_step.bend` | Safe: 1 3 4 / Mines: 5 / Mines: 7 |
| 18 | `bend examples/minesweeper/nxn_public_many_fixpoint.bend` | Closure / Mine count: 0 / Safe count: 6 |
| 18 | `bend examples/minesweeper/nxn_public_pair_gap.bend` | Closure / Mine count: 0 / Safe count: 2 / New safe: 6 7 8 |
| 18 | `bend examples/minesweeper/nxn_public_three_bridge.bend` | Models: 2 / Safe: 3 4 5 / Mines: 1 |
| 21 | `bend examples/56_atomic_two_cells.bend` | 5・5・8・12。逐次実行の検査 |
| 22 | `bend examples/42_module_board.bend` | 11。相対importの例 |

推論器は確定した集合や候補数を個別に表示します。公開数字だけを入力し、盤面生成や完全ソルバーは扱いません。
推測不要な盤面を生成する機能は本書の完成対象ではありません。

### 第17章の比較用GUI

実際に遊ぶ入口は上のnxn_gui_status_app.bendです。以下は段階ごとの仕組みを学ぶための比較例です。

- gui.bend：4×4のGUI
- nxn_gui_app.bend：10×10の描画と入力
- nxn_gui_app_store.bend：S/L付きの直接上書き版。失敗の画面通知と原子的な名前置換はありません。

これらも同じexamples/minesweeper/にあり、必要な相対importを同梱しています。
個別の型検査・起動方法は第17章を参照してください。

## 5. 参考コード

演習の解答例・参照実装は intermediate/solutions/ にあります。READMEの現行章番号対応表を参照してください（すべての演習の完全解答ではありません）。
https://github.com/Nasu726/bend2-intro-with-life/tree/6c73e8097d2fed0630764a56da9b055c18ffb136/intermediate/solutions
Python検査器・追加資料は次のリポジトリにあります。
https://github.com/Nasu726/bend2-intro-with-life/tree/6c73e8097d2fed0630764a56da9b055c18ffb136/intermediate

このZIPには学習用コードとPDF・README・LICENSEだけを収録しています。
ライセンスは同梱のLICENSEを参照してください。
"""

def build(track: str, outdir: Path) -> Path:
    if track == "intro":
        pdf = ROOT / "ライフゲームで学ぶ_はじめてのBend2.pdf"
        examples_dir = ROOT / "src"
        example_names = INTRO_EXAMPLES
        output = "bend2-intro-reader.zip"
    else:
        pdf = ROOT / "intermediate/Bend2を使いこなす_プレビュー.pdf"
        examples_dir = ROOT / "intermediate/src"
        example_names = INTERMEDIATE_EXAMPLES
        output = "bend2-intermediate-reader-preview.zip"

    game_dir = ROOT / "intermediate/minesweeper" if track == "intermediate" else None
    game_paths = tuple(game_dir / name for name in INTERMEDIATE_GAME_FILES) if game_dir else ()
    for path in (pdf, ROOT / "LICENSE", *(examples_dir / name for name in example_names), *game_paths):
        if not path.is_file():
            raise FileNotFoundError("Required learner file missing: " + str(path))
    root_name = "bend2-" + ("intro" if track == "intro" else "intermediate") + "-reader"
    outdir.mkdir(parents=True, exist_ok=True)
    target = outdir / output
    entries = {
        "README.md": readme(track).encode("utf-8"),
        "LICENSE": (ROOT / "LICENSE").read_bytes(),
        "textbook.pdf": pdf.read_bytes(),
    }
    for name in example_names:
        entries["examples/" + name] = (examples_dir / name).read_bytes()
    for path in game_paths:
        entries["examples/minesweeper/" + path.name] = path.read_bytes()

    # Strict allowlist prevents shipping tests, solutions, TeX and maintainer docs.
    with zipfile.ZipFile(target, "w", zipfile.ZIP_DEFLATED, compresslevel=9) as zf:
        for rel in sorted(entries):
            info = zipfile.ZipInfo(root_name + "/" + rel, date_time=STAMP)
            info.compress_type = zipfile.ZIP_DEFLATED
            info.external_attr = 0o644 << 16
            zf.writestr(info, entries[rel], compress_type=zipfile.ZIP_DEFLATED, compresslevel=9)
    print(f"Created {target} with {len(entries)} files ({target.stat().st_size:,} bytes)")
    return target

def main():
    p = argparse.ArgumentParser()
    p.add_argument("track", choices=("intro", "intermediate"))
    p.add_argument("--output-dir", type=Path, default=ROOT / "reader-packages")
    args = p.parse_args()
    build(args.track, args.output_dir)

if __name__ == "__main__":
    main()
