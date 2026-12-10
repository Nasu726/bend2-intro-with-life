# 中級書 外部レビューの入口

対象：『Bend 2を使いこなす — マインスイーパーで学ぶ機能と実践』仕上げ版（2026-12-11、133ページ）。

## レビュー対象を固定する

本文・コード・配布生成器の基準は [25becb75653e3a57971c824f4f3a0f99d6a63796](https://github.com/Nasu726/bend2-intro-with-life/tree/25becb75653e3a57971c824f4f3a0f99d6a63796/intermediate)。ブランチの最新状態ではなく、このコミットを根拠に評価する。

- [原稿](https://github.com/Nasu726/bend2-intro-with-life/blob/25becb75653e3a57971c824f4f3a0f99d6a63796/intermediate/Intermediate_Textbook.tex)
- [通常サンプル](https://github.com/Nasu726/bend2-intro-with-life/tree/25becb75653e3a57971c824f4f3a0f99d6a63796/intermediate/src)、[ゲーム実装](https://github.com/Nasu726/bend2-intro-with-life/tree/25becb75653e3a57971c824f4f3a0f99d6a63796/intermediate/minesweeper)
- [仕上げチェックリスト](REVIEW_FINAL_POLISH.md)

**注意：GitHubに置かれた生成済みPDF・学習ZIPはまだ旧版。** 組版や学習者への配布内容の検査には、別途添付された仕上げ版外部レビューZIPの textbook.pdf と learner.zip を使用する。リポジトリだけでのレビューでは、PDFの描画・配布ZIPの実内容まで確認したとは扱わない。

| 添付生成物 | SHA-256 |
|---|---|
| textbook.pdf | e476cec38c5fc53488d3cf4398d2e4c12c6c3d9f78a803b2503111509c5f34c7 |
| learner.zip | 4c0af4695b4c4c64d13b45d8fe7f1c59dcff3cff9a0a4fcc54ad6cb1aedd8754 |

## 再生成

固定コミットのローカルクローンを用意し、必要なXeLaTeX・latexmk・フォント・Poppler・Pythonを導入する。リポジトリのルートで次を実行すると、CIを使わず外部レビューZIPを生成できる。

```sh
python3 intermediate/scripts/build_review_bundle.py --out /tmp/bend2-review
```

PDFのバイトハッシュはビルド環境や生成時刻によって変わり得るので、再生成物と添付物の同一性は混同しない。

## 確認観点

初学者の通読順序、構文・型・証明の正確性、コードと期待出力の整合、演習、リンク、配布範囲、PDFの組版を確認する。指摘は章節・ファイル・行番号・物理ページ番号を付す。旧制作記録は現行本文の代替にしない。

今回のローカル検収は133ページ、警告0件、405件の構造・ユニット検査、11系統の静的検査、178欄の同一ページ検査、学習ZIP102ファイル。固定版Bend/Leanによる実行と正式統合は未完了。CIは起動していない。
