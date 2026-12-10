# Bend 2を使いこなす

**マインスイーパーを題材に、Bend 2を自分の道具として使えるようになるための日本語教材**です。入門書[『ライフゲームで学ぶ はじめてのBend2』](../README.md)の続編として、まず利用できる機能の全体像を掴み、実際にプログラムを書くとき困らないよう、関数の型、戻り値、所有権、失敗時の動作まで説明します。

書名の「使いこなす」は難しいハックを意味しません。必要な機能を探し、適切に選んで実装・検証できることを目指します。マインスイーパーは共通の実習題材です。ゲームでは使わない機能も、独立した例を通して学びます。

## 教材のダウンロード

**[教科書PDF＋実習用サンプルコードをまとめてダウンロード（ZIP）](../reader-packages/bend2-intermediate-reader-preview.zip)**

ZIPを展開すると、教科書PDF、実習用コード、使い始めるための案内が入っています。**通常のBend実習にはリポジトリのクローンは不要です。** 第18章の独立証明書検査など、Pythonによる発展実習のみリポジトリを使います。

[PDFだけを読む](Bend2を使いこなす_プレビュー.pdf)

## 学べること

- **データと型**：数値・文字列、`List`・`Array`・`Map`・`Set`、`Maybe`・`Result`、型と数量指定
- **入出力**：ファイルの保存と読み込み、乱数、環境変数、プロセス、通信
- **並行・並列処理**：`IO.fork`・`Chan`、CPU/GPUでの計算
- **GUI**：`Image`・`App`・イベントの扱い
- **形式的証明**：`law`で仕様を表す方法、等式、帰納法、不変条件
- **実践**：マインスイーパーの状態・操作・描画と、公開情報からの推論

改稿中のTeXは6 Parts・23章です。第1〜8章で基礎とIO、第9〜12章でGUI、第13〜16章で形式的証明、第17章でゲームを完成させ、第18章で推論を学びます。第19〜22章は並行処理・通信・並列計算・外部連携、第23章は索引です。**外部レビュー候補です。最新版の検収状況は同梱のレビュー案内を参照してください。** [章番号の対応表](CHAPTER_MAP.md)を参照してください。

## コードを動かす

[Bend 2の公式ガイド](https://github.com/bendlang/bend/blob/v2.0.39/guide/GUIDE.md)に従ってBendをインストールし、ZIPを展開したディレクトリで実行します。本書はBend 2.0.39を基準とします。

```sh
bend examples/01_set.bend
bend examples/02_map.bend
bend examples/03_list.bend
```

第1〜17章を順に読むとゲーム完成まで進めます。第18〜22章は独立した発展実習です。証明の検査（`bend examples/04_flag_laws.bend --verdict`）にはLean 4が必要です。演習は元のファイルをコピーしてから変更してください。

## 第17章：完成版の10×10 GUIで遊ぶ

Linuxのデスクトップ環境で、必要な開発用ライブラリ（libx11-devなど）を用意し、次を実行します。

```sh
bend examples/minesweeper/nxn_gui_status_app.bend -o minesweeper10status
./minesweeper10status
```

| 操作 | 内容 |
| --- | --- |
| 左クリック | マスを公開 |
| 右クリック | 旗を付け外し |
| R | 同じシードで再開 |
| S / L | 保存 / 復元 |
| Esc | 終了 |

初手を選ぶまで地雷を配置しません。10×10盤面は左上320×320画素、ウィンドウ全体は512×512画素です。別の盤面は `./minesweeper10status 42` のように十進U32のシードを指定します。引数なしでは20261029を使用します。

保存先は起動ディレクトリの `minesweeper_nxn_save.txt` です。左上を開いて右下に旗を置く例では `BEND2-GUI-1|20261029|0|199|END` を保存します。512操作、4096文字の上限があり、状態を変えない有効入力も履歴に含みます。右側の32画素四方の通知は保存成功が緑1個、復元成功が青2個、保存失敗が赤3個、復元失敗が橙4個です。

保存先の原子的な名前置換はLinux限定です（`nxn_gui_atomic_store.bend`）。電源断耐性・同時保存・他OS・物理GPU・スクリーンリーダーへの通知は保証しません。検証の詳細は本文の付録Aを参照してください。

### 仕組みを学ぶための比較実習

4×4のCLI実習は指定した操作列を順に再生します。対話式CLIではありません。

```sh
bend examples/minesweeper/cli_replay.bend c0 f1 c1
bend examples/minesweeper/cli_save.bend save c0 f1
bend examples/minesweeper/cli_save.bend load
```

`c0`は番号0の公開、`f1`は番号1の旗操作、`r`はリセットです。GUIの比較用入口は `gui.bend`（4×4）、`nxn_gui_app.bend`（保存なし）、`nxn_gui_app_store.bend`（直接上書き）です。通常の実習で別々に起動する必要はありません。

## 第18章：公開情報から確実な手を求める

次の例は読者ZIPに収録しています。各出力行は推論の結果を個別に表します。

| 実習ファイル（examples/minesweeper/ 内） | 観察する内容 |
| --- | --- |
| nxn_playthrough.bend（第17章） | Phase: Won / Square: Open 0 |
| public_solver.bend | Safe: 1 4 5 |
| public_two_corners.bend | Safe: 1 4 5 10 11 14 |
| nxn_public_three_step.bend | Safe: 1 3 4 / Mines: 5 / Mines: 7 |
| nxn_public_three_fixpoint.bend | 三公開数字に限定した固定点反復 |
| nxn_public_many_fixpoint.bend | 可変個数の公開数字を使う固定点反復 |
| nxn_public_pair_gap.bend | 差集合規則による追加安全6・7・8番 |
| nxn_public_three_bridge.bend | Models: 2 / Safe: 3 4 5 / Mines: 1 |

たとえば `bend examples/minesweeper/nxn_public_three_fixpoint.bend` は `Closure`、`Mine count: 2`、`Safe count: 6` の三行を表示します。安全集合には公開済みのマスも含まれます。旗は証拠ではありません。初期の確定情報は別途正しいと確認したものを使います。

一般の連立推論器・推測不要な盤面の生成機能は未完成であり、通常版GUIには接続していません。Python参照実装・証明書の独立検査・演習の参考解答は[リポジトリ内の参考コード](solutions/)にあります。

## ほかの実習

```sh
bend examples/45_binary_file.bend
python3 -c "from pathlib import Path; print(Path('sample_bytes.bin').read_bytes().hex(' '))"
bend examples/54_binary_chunks.bend
bend examples/46_elapsed_clock.bend
bend examples/55_clock_intervals.bend
```

4バイトは `00 0a 0d ff`、分割読み取りの個数は2・2・0・0です。時計の値は環境によって変わり、毎回20になるとは限りません。

通常サンプル56本（import用補助モジュール1本を含む）、ゲーム実習43本、PDF・README・LICENSEの合計102エントリを配布対象としています。旧版ではPDF・ZIPへの反映と配布版のX11有限検収を完了していますが、今回の改稿候補の実行検収とは区別します。PDF全ページの描画と同一版検収を最終確認に含めます。解答・内部テスト・編集資料は配布しません。詳細は各章と[完成計画](COMPLETION_PLAN.md)を参照してください。

## 制作の進捗と方針

以下は過去の制作記録です。記録当時の章番号・配布状態を維持しています。最新の章構成は[章番号の対応表](CHAPTER_MAP.md)を参照してください。

[制作ロードマップ](ROADMAP.md)に計画書から引き継いだ内容と完成条件をまとめています。
[法則から実装へ進む教材草稿](minesweeper/LESSON.md)に加え、
[ListとArrayの章別補稿](manuscript/03_ListとArrayを選ぶ.md)と
[IO・Result・Fileの章別補稿](manuscript/06_IOと失敗を読む.md)、
[第22章の確実な一手を考えるハンズオン補稿](manuscript/22_運ゲー無しを確定手から学ぶ.md)を書き進めています。
[執筆進捗と優先順位](manuscript/STATUS.md)で本文と実行サンプルの対応を管理します。
2026-10-16の本文改稿で、第3・6・13・15・17・21章の説明を増補しました。
その後、第18・21・22章も改訂し、129ページだった配布版と103エントリ読者ZIPの同一版検収を完了しました。現行版でも同一版検収を必須とします。
引き続き第19・20・21章を増補し、さらに第11・12章を『はじめてのBend2』と同じ
**小さなコード→実行結果→仕組みの解説→演習**の流れに沿って改稿しました。
新たに `31_image_quadrants.bend`、`32_mouse_events.bend`、
`33_nat_induction.bend` と `34_mine_mask_law.bend` を追加しました。
第13〜18章は、マスの状態→座標の境界→旗操作の `law`→自然数の帰納法→
盤面全体の不変条件→検証範囲の順に書き直し、本文の重複も整理しました。
章別補稿とマインスイーパー草稿の全文が統合済みという意味ではなく、
残る内容は校正しながら順次取り込みます。

## マインスイーパーの法則駆動開発（制作途中）

ゲームの実装は[要件台帳](minesweeper/REQUIREMENTS.md)と
[LAWS.bend](minesweeper/LAWS.bend)を先に確定し、その後で
[実装](minesweeper/game.bend)と[証明](minesweeper/PROOF.bend)を作る方式です。

```sh
bend intermediate/minesweeper/PROOF.bend --verdict
```

現在は合計43法則を形式的に検査しています。16マスのArray状態と地雷マスク、
盤面全体のマスク不変性、隣接数、添字境界に加えて、
[純粋なクリック・勝敗ロジック](minesweeper/session.bend)も実装しました。
ゲームの遷移について独立した86件の実行テストを追加しています。
初手安全は `start.bend`、0領域の連鎖公開は `flood.bend` へ純粋関数として実装しました。
一般の隣接数の全称証明と対話式CLIは未完成です。10×10の通知付きGUIはLinux X11仮想デスクトップで有限の実操作・保存復元を検査済みですが、電源断耐性、同一UID競合、物理GPU・他OS・スクリーンリーダーは未検証です。固定CLIの操作履歴保存・復元は実装・テスト済みです。

## 公式資料とライセンス

- [Bend 2公式リポジトリ](https://github.com/bendlang/bend)
- [Bend 2公式ガイド](https://github.com/bendlang/bend/blob/v2.0.39/guide/GUIDE.md)
- [Bend 2公式リリース](https://github.com/bendlang/bend/releases)

本書と付属サンプルコードは[MIT License](../LICENSE)で公開しています。

今回の改稿では第5〜10章にも、`Maybe`・`Result`・`Either`、Fileの読み戻し、
IOの外部入力、Chanの受け渡し、TCP接続の成否を示す小さなコードと演習を補いました。
第6章に重複していた説明は整理し、各APIの詳しい説明は対応する章に置いています。
演習解説は [solutions/05_10_io_exercises.md](solutions/05_10_io_exercises.md) に分離しています。

第1・2・4・23章の再編集では、入門書の編集方針に沿って、
**必要性→実行可能な短い例→結果と型→解説→演習**の流れを強化しました。
`35_string_fields.bend`（文字列分割）、`36_map_missing.bend`（Mapにキーがあるか）、
`37_u32_dimension.bend`（Nat/U32変換と比較）を追加しました。

今回の第3章改稿では `38_list_sort.bend`、`39_array_to_list.bend`、`40_list_map.bend` を追加し、
標準の `List.sort`・`List.map`・`List.foldl`・`Array.to_list` を自分で動かして比較できます。
第19章にはCPUスレッド数を変えるコマンド、第20章には `board_index.bend` と
`42_module_board.bend` を使う二ファイルのimport実習を追加しました。
後者の `board_index.bend` はライブラリ用なので、`main` を持つ `42_module_board.bend` を実行します。

第20章には `43_target_hello.bend` を追加し、Bendの通常実行だけでなく
**ネイティブCへコンパイルして実行、生成JSをNode.jsで実行**する手順を載せています。
CIで三つとも42を出力することを照合しました。C生成には対応する `clang`、
JavaScript実行にはNode.jsが別途必要です。

第21章では0マスの連鎖公開を具体盤面から学べるよう追記し、
仕様を先行して固定した6法則、`List`による作業リスト、`Nat`による停止性検査も説明しています。

第10章には `44_message_boundary.bend` を追加し、`String.split` を使って区切り記号と受信単位の違いを確かめられるようにしました。その後 `47_tcp_loopback.bend` と `48_udp_loopback.bend` でローカルホストへの実際の送受信も確認できるようにしました。外部ネットワークでの運用や任意の大きさの受信は検証していません。

## 新しいゲーム実習（2026-10-17）

- `minesweeper/gui.bend` は、既存の `Start` と `Session` を利用する4×4のGUIです。左クリックで公開、右クリックで旗、`R`でリセット、`Esc`で終了します。数字は `Image` の四分木による7セグメントで表示します。Bend 2.0.37での型検査、Linuxでのネイティブビルドと13件のヘッドレス入力ロジック検証は成功しています。デスクトップ実機での目視・操作試験は別途必要です。
- `minesweeper/public_solver.bend` は、4×4・地雷2個に限定した公開情報専用の推論器です。実際の地雷位置を与えず、公開された数字と一致する120候補から確定安全マスを調べます。限定版の候補生成とゲーム上のクリック列リプレイは `minesweeper/noguess_generator.bend` に実装し、独立Pythonオラクルでも検査しました。任意のサイズ・地雷数とGUIモード連結はまだ課題です。

## 保存と運ゲー無し版の実動作（2026-10-18）

- `cli_save.bend` は初期地雷マスク33の操作履歴を `BEND2-SAVE-1|...|END` 形式で保存し、検証してから再生します。Bend File APIの実機IOと、破損・異なるバージョン・無効コマンドを拒否するテストを追加しました。GUIの現在状態を保存する機能とは異なります。
- `noguess_generator.bend` は固定の4×4・地雷2個、初手を番号0に固定した候補から、公開情報だけによる安全クリックを繰り返し、勝利まで検証できた場合だけ採用します。例はマスク `40960`、手順 `0,12,14`。独立Pythonのゲームオラクルも同じ手順を確認しました。

## 2026-10-18：第10章ループバック通信実習

- `47_tcp_loopback.bend` は`127.0.0.1`でTCPの待ち受け・接続・一文字の送受信を一つのプログラムで試し、`B`を出力します。
- `48_udp_loopback.bend` は同じコンピュータでUDPのデータグラムを送り、`BEND-UDP`を出力します。両方とも外部インターネットを使用しませんが、実行環境がローカルソケットを許可する必要があります。

## 2026-10-18：第4章のMap・Set追加実習

- `49_map_update_delete.bend`：戦績のキー上書き・削除・存在判定・サイズをまとめて実行します（結果9）。
- `50_set_from_list.bend`：重複した座標リストを集合へ変換し、削除とリストへの再変換を確かめます（結果2n）。

## 第11・12章のGUI実習を読む順序（2026-10-18）

最初に `31_image_quadrants.bend` で `Pix` / `Qua` を純粋な値として確かめ、
`23_cell_hit_test.bend` と `32_mouse_events.bend` で8×8・一マス32画素の座標変換を学びます。
その後、`minesweeper/gui.bend` の4×4・一マス64画素の変換と `App.run` / `view` / `tick` に接続します。
**8×8の学習例と4×4のゲーム実装を混同しない**ことが重要です。
GUIの13件のヘッドレス入力検査は実行済みですが、デスクトップでの目視・マウス操作とGUI状態保存は未検収です。
演習解説は `solutions/11_12_gui_exercises.md` にあり、読者ZIPには含めません。

## 第19章の追加実習（検証ブランチ）

`51_atomic_counter.bend`は`Array.atomic.add`の返り値（更新前の5）と`Array.get`で読んだ更新後の8を表示します。`56_atomic_two_cells.bend`は0番・1番を順に更新し、旧値5・5と最終値8・12を四行で表示します。どちらも順次実行で、並列競合やGPUの原子性を保証する例ではありません。ZIP展開後に`bend examples/56_atomic_two_cells.bend`を実行できます。本文と参考解答はそれぞれ第19章と`solutions/19_atomic_exercises.md`を参照してください。

## 第9章：値を待つPollの実習

`53_chan_poll.bend` は空のチャネルへの `Chan.try_recv` と、9を送った後の再受信を比較します。出力は二行で `0` と `9`。表示の0は `Wait` に対応させた便宜的な値です。受信データ0とは区別して扱ってください。閉じた後の受信や送信側の待機は未検証です。

## 二次元の座標を読みやすく扱う

盤面は一次元の`Array`で保持しながら、位置は`index(x, y)`へ横の列`x`、縦の行`y`の順で渡します。8×8の画素変換の練習と4×4の実ゲームは幅が異なるので補助関数を共用しません。マウスの範囲チェックと`index`の座標変換は別の責務です。
