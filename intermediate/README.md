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

改稿中のTeXは6 Parts・23章です。第1〜8章で基礎とIO、第9〜12章でGUI、第13〜16章で形式的証明、第17章でゲームを完成させ、第18章で推論を学びます。第19〜22章は並行処理・通信・並列計算・外部連携、第23章は索引です。**このブランチではPDF・ZIPの再生成と同一版検収が残っています。現在ダウンロードできる旧版は章番号が異なります。** [章番号の対応表](CHAPTER_MAP.md)を参照してください。

## コードを動かす

[Bend 2の公式ガイド](https://github.com/bendlang/bend/blob/main/guide/GUIDE.md)に従ってBendをインストールし、ZIPを展開したフォルダーで実行してください。

```sh
bend examples/01_set.bend
bend examples/02_map.bend
bend examples/53_chan_poll.bend
bend examples/04_flag_laws.bend --verdict
bend examples/minesweeper/cli_replay.bend c0 f1 c1
bend examples/minesweeper/gui.bend -o minesweeper
./minesweeper
bend examples/minesweeper/public_solver.bend
bend examples/minesweeper/nxn_playthrough.bend
bend examples/minesweeper/nxn_public_three_bridge.bend
bend examples/minesweeper/nxn_public_three_step.bend
bend examples/minesweeper/cli_save.bend save c0 f1
bend examples/minesweeper/cli_save.bend load
```

三つの公開数字の一数字推論は `nxn_public_three_step.bend` で確認できます。出力は `Safe: 1 3 4`、`Mines: 5`、`Mines: 7` の三行です。既知安全集合を手で次の呼び出しへ渡す実習です。別途、公開数字をリストで受け取るBend自身の単独数字固定点反復と、二数字の差集合推論を追加しました。いずれも一般N×Nの完全連立推論器ではありません。証明書生成・独立検査のPython参照CLIはリポジトリにのみ置き、ZIPへは収録しません。

現在のCIでは主に**Bend 2.0.39**で型検査・実行照合しています。`--verdict`による証明の確認にはLean 4も必要です。GUIの例はデスクトップ環境で動かしてください。LinuxでのネイティブGUIビルドには `libx11-dev` が必要です。

第17章では、同梱の `examples/minesweeper/cli_replay.bend` と関連6モジュールで4×4ゲームの操作を再生できます。`c0` は番号0のクリック、`f1` は番号1の旗、`r` はリセットです。これは**引数を一括指定する実習**であり、まだ対話式CLIではありません。固定の地雷配置で初手安全・勝敗・0連鎖を学びます。

現在は**執筆途中のプレビュー版**です。マインスイーパーGUIの実装、Bend型検査、ネイティブコンパイル、座標・状態・未知のマウスボタンの13件の純粋テストは用意しました。10×10 GUIのLinux X11仮想デスクトップでの操作・保存・再起動後の復元は有限検証済みです。物理GPUや他OS、スクリーンリーダーへの読み上げ、保存の電源断耐性・同一UID競合は未検証または未保証です。GUIの保存・読込成否は色と四角の個数で有限検証済みです。固定4×4 CLIの操作履歴保存・復元も動作検証済みです。通常版を完成対象とし、推測不要な盤面の生成は必須機能に含めません。限定生成器と検証結果はリポジトリの参考研究として残します。演習の参考実装や追加の技術資料は、必要に応じて[リポジトリ内の参考コード](solutions/)から参照できます。

## 第17章：10×10の初手生成GUI（学習用）

同梱の`examples/minesweeper/nxn_gui_app.bend`は、初手が選ばれるまで地雷を作らない10×10ゲームを、公開状態だけから描画するGUI入口です。関連する`nxn_lazy_game.bend`、`nxn_gui_adapter.bend`、`nxn_gui_events.bend`、`nxn_gui_render.bend`もZIPに同梱しています。

```sh
bend examples/minesweeper/nxn_gui_render.bend
# 8689825（初手前の左上マスの色）
bend examples/minesweeper/nxn_gui_app.bend --check-only
# 実機デスクトップ環境でのみ起動を試す:
bend examples/minesweeper/nxn_gui_app.bend -o minesweeper10
./minesweeper10
```

Bend headless実行でImage描画31条件と可視状態・旗表示6条件が成功し、`App.run`の型検査も成功しました。**Linux X11仮想デスクトップではネイティブウィンドウ・マウス操作・スクリーンショットを検査済み**です。物理GPUや他OSでの動作は未検証です。10×10盤面は左上320×320画素に収まり、512×512画素の残りは余白です。固定4×4 GUIは別の教材であり、一般N×Nの推測不要な盤面生成は未完成です。保存・復元は下記の別入口で学びます。


## 第17章：保存対応10×10 GUI

読者ZIPには、公開操作の履歴を保持する `nxn_gui_history.bend`、Fileで保存・読込を行う `nxn_gui_store.bend`、S/Lキーを接続する `nxn_gui_app_store.bend` も同梱しています。元の `nxn_gui_app.bend` は保存なしの基本版として残します。

```sh
bend examples/minesweeper/nxn_gui_app_store.bend --check-only
bend examples/minesweeper/nxn_gui_app_store.bend -o minesweeper10save
./minesweeper10save
```

左クリックで公開、右クリックで旗、Rでリセット、Sで保存、Lで復元、Escで終了します。保存ファイルは実行時のカレントディレクトリに作られる `minesweeper_nxn_save.txt` です。例えば左上を開いて右下に旗を立てると `BEND2-GUI-1|20261029|0|199|END` となります。地雷の真値は保存しません。初手前に有効な右クリックをしていた場合はその状態を変えない入力も記録されます。

Bend 2.0.39のFile入出力とX11仮想デスクトップで、S→R→L、破損ファイルの拒否、初回のL、書き込み不能時のS、再起動後のLを検査済みです。保存できない場合もゲームを継続します。**通知付きGUIのSキーはLinux限定の一時ファイルからの原子的な名前置換へ接続済みで、現行PDF・ZIPへの反映と配布版のX11有限検収を完了しています**。ただし旧`nxn_gui_app_store.bend`は比較用の直接上書き版です。512操作、4096文字の上限があります。これは物理GPU・他OS・任意の盤面の保証ではありません。

### 10×10 GUI：保存・読込の成否を表示する版

前節の `nxn_gui_app_store.bend` に加えて、`nxn_gui_status_app.bend`、`nxn_gui_feedback_store.bend`、Linux限定の `nxn_gui_atomic_store.bend` を現行の読者ZIPに収録しています。Linux X11仮想デスクトップでS/L成功・失敗の表示とゲーム継続を確認した教材です。

```sh
bend examples/minesweeper/nxn_gui_status_app.bend -o minesweeper10status
./minesweeper10status
```

引数なしなら教材と同じシード20261029で始まります。別の盤面は `./minesweeper10status 42` のようにシードを指定して遊べます。十進U32を一つだけ指定し、不正な入力は終了コード2で拒否します。Rは同じシードでの再開です。512操作を超えた履歴は保存できず、盤面に作用しない有効入力も履歴に含みます。

盤面右側の32×32画素の四角は、S成功が緑1個、L成功が青2個、S失敗が赤3個、L失敗が橙4個です。左上→右上→左下→右下の順に個数が増え、色を区別できない場合にも形で成否を読み取れます。Linux X11仮想デスクトップで色と個数を有限検証しましたが、スクリーンリーダーによる読み上げ、電源断後の永続性、同一UIDの競合、物理GPU・他OSでの動作保証はありません。保存先の名前置換はLinux同一ファイルシステムに限定されます。保存先に同名ディレクトリがある場合のSと、保存ファイルが存在しないときのLも試してみましょう。

## 10×10のBend実習とリポジトリ内の追加検証

PDFと読者ZIPには4×4・地雷2個の限定版に加え、**固定10×10の二手勝利**と**三公開数字・六未知マスの連立推論**を収録しました。両方ともBendで実行でき、必要な相対importモジュールもZIPに同梱しています。一般N×Nのゲーム・推論器が完成したという意味ではありません。リポジトリにはさらにN=2〜100の座標・地雷格納・初手安全・0連鎖・勝敗を扱うBendの部品と、Python参照モデル・独立検査があります。

まずZIP展開後のフォルダーで `bend examples/minesweeper/nxn_playthrough.bend` を実行し、結果110を確かめてみましょう。続いて `bend examples/minesweeper/nxn_public_three_bridge.bend` を実行すると、候補数2、安全マス3・4・5番、地雷1番を別々に表示します。公開情報からの六マス局所推論に、盤面全体の地雷数を無条件に適用してはいけません。

リポジトリ内のPython参考検査は、ルートで次を実行してみましょう。

```sh
python3 intermediate/solutions/nxn_public_replay_bridge.py
python3 intermediate/scripts/verify_nxn_frontier_certificate.py
```

```text
highest: Replay(status='won', clicks=(0, 99), opened_count=90)
certificate: True
lowest: Replay(status='limit', clicks=(0, 60, 61, 62, 63, 64, 65, 66), opened_count=57)
Audit(status='valid', checked_clicks=2, opened_count=90, reason='')
Audit(status='limit', checked_clicks=1, opened_count=50, reason='frontier budget')
```

Bendの例は地雷を50〜59番に固定し、0番→99番の二手を**指定して再生**するゲームです。自動で安全な二手目を推論するわけではありません。一方、Pythonの参照実装はゲームの真の地雷配置を推論器へ渡さず、公開数字から確定安全な手を選びます。最大番号99を選ぶと勝利しますが、最小番号から選ぶと探索上限18に達して `limit` になります。これは矛盾でも敗北でもありません。

最後の二行は、ゲームと推論器のPython参照実装を再利用しない**別方式の有限監査**です。境界10マスの全1024割当と、残る40マスの地雷数を調べます。初手が地雷ではない固定配置が前提で、`limit` は検証不能であり勝利の保証ではありません。

Bendによる一般N×N連立推論・推測不要な盤面生成、全称証明は未完成です。10×10 GUIはLinux X11仮想デスクトップの有限操作のみ検証済みで、他OS・物理GPU・スクリーンリーダーは未検証です。参照Pythonコードや演習解答はリポジトリに置き、読者ZIPには入れません。

[**完成までの執筆・実装予定**](COMPLETION_PLAN.md) に工程・ゲート・暫定スケジュールをまとめました。

## 公開数字をリストで渡すBend固定点と二数字の差集合（読者ZIPに収録）

第18章の`nxn_public_three_step.bend`は、既知安全集合を**手で渡す**三数字の例です。これとは別に、`nxn_public_three_fixpoint.bend`は**三公開数字に限定**して自動反復し、`nxn_public_many_fixpoint.bend`は公開数字を`List<&2,Clue>`で**任意個数**受け取ります。さらに`nxn_public_pair_gap.bend`では、単独数字の反復では進めない局面を二数字の差集合で解きます。3本とも**読者ZIPに収録**し、必要な相対importも同梱しました。

```sh
bend examples/minesweeper/nxn_public_three_fixpoint.bend --check-only
bend examples/minesweeper/nxn_public_three_fixpoint.bend
# Closure / Mine count: 2 / Safe count: 6
bend examples/minesweeper/nxn_public_many_fixpoint.bend
# Closure / Mine count: 0 / Safe count: 6
bend examples/minesweeper/nxn_public_pair_gap.bend
# Closure / Mine count: 0 / Safe count: 2 / New safe: 6 7 8
```

三数字版は `Closure`、`Mine count: 2`、`Safe count: 6` を表示します。安全集合には公開済み0・2・6番と確定した1・3・4番が含まれます。可変個数版は地雷0個、安全6個（公開済み1・2・4・5番と追加安全7・8番）です。差集合版は単独規則の確定安全2個に加え、新たに安全な6・7・8番を表示します。

三数字版のPython参照モデルとの11件照合、可変個数版の19条件照合、差集合の48条件照合はCIで検証済みです。3×3の全8,631公開状態について単独規則の健全性を確認したのは**Python参照モデル**であり、Bendの全状態を実行したわけではありません。初期確定情報は別途正しいことが確認されたものだけを使い、旗は証拠にしません。反復は燃料不足を`Limit`として区別します。差集合のBend実習では未知近傍を手で指定しており、一般N×Nの自動連立推論・推測不要な盤面生成は未完成です。

## 第7・8章の実行確認（File・時刻）

第7章のバイナリ例は、文字列ではなく4バイトを保存して読み戻します。第8章の時計例は、待機前後の時刻から経過ミリ秒を求めます。どちらもZIP展開後の作業フォルダーで試せます。

```sh
bend examples/45_binary_file.bend
python3 -c "from pathlib import Path; print(Path('sample_bytes.bin').read_bytes().hex(' '))"
bend examples/46_elapsed_clock.bend
bend examples/54_binary_chunks.bend
bend examples/55_clock_intervals.bend
```

最初の出力は`4`、次は`00 0a 0d ff`、時計の例は経過時間を表す整数です。`54_binary_chunks.bend`は先に作った4バイトのファイルを2バイトずつ4回読み、`2`・`2`・`0`・`0`を表示します。`55_clock_intervals.bend`は0/20/100msの待機前後の時計値を6行表示します。時計の値は環境によって変わり、常に`20`になるとは限りません。ファイルの個数だけでは内容の正しさを保証できないため、4バイトの値と順序を別に確かめます。書き込み先に同名のディレクトリがある場合など、`File.open`が失敗するときは読み込みへ進まず終了します。

現行プレビューの読者ZIPには、通常サンプル56本（import用補助モジュール1本を含む）とゲーム実習43本（10×10、可変個数固定点、二数字差集合、保存対応GUIと成否通知版の相対import依存を含む）、PDF・README・LICENSEを収録しています。合計102エントリで、PDF全ページの描画・ZIP内PDFのバイト一致・解答非収録を検証対象としています。演習解答、内部の証明・テスト、編集用資料は同梱しません。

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
- [Bend 2公式ガイド](https://github.com/bendlang/bend/blob/main/guide/GUIDE.md)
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
