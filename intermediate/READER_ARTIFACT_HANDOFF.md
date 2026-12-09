# 中級編の配布物更新手順（編集者用）

## 取得経路

Intermediate textbook の PDF ジョブは、原稿のコンパイル・警告検査・ZIP許可リスト検査を通った生成物を `intermediate-reader-materials` としてアップロードする。後続のASCII検査とコミット済み配布物との同一性検査も確認すること。古い配布物との差だけで最後の検査が失敗していても、このartifactは取得できる。

2026-12-07にPR #167のソースHEAD `570b1699b30576b7814c7d2ed925178967ed6d63` から生成されたrun [47841860057](https://github.com/Nasu726/bend2-intro-with-life/actions/runs/47841860057) のartifact ID 16069489108を取得確認した。131ページ、102 ZIPエントリ、PDF単体とZIP内PDFがバイト一致。保存形式のASCII文字列2種もpdftotextで確認。これは最終検収済みの配布版ではない。

## 現行の運用：CIを起動する前にローカルで検収

ユーザー指示により、既知の失敗が残る状態でCIを起動しない。PR #167を更新せず、PRのない `review/learner-batch-20261208` で改稿する。上のartifactは履歴であり、現在の原稿の配布物には使用しない。配布物を作るためだけに既知の失敗を伴うworkflowを起動してはならない。

### 1. 原稿と環境を固定

認証済みcloneで作業する。未コミット変更がないことを確認し、対象HEADを記録する。

```bash
git switch review/learner-batch-20261208
git pull --ff-only
git status --short
git rev-parse HEAD
git rev-parse HEAD:intermediate/cover_art.tex
```

表紙のblobは `ba9b5c4cb296e3adfd119ace6b55abc419c6faf1` を維持する。Python 3.12、Bend 2.0.39（`scripts/install_bend_ci.sh` のハッシュ検査付き導入）、Lean 4.34.0、Node.js、Cコンパイラ、XeLaTeX・latexmk・Popplerを準備する。CIのTeX Live 2025、Noto CJK/Noto/DejaVuのフォント構成を基準とする。

### 2. 構造検査と変更部分の先行実行

```bash
python3 intermediate/scripts/preflight_reader.py
# Bend・Lean・Node・Cコンパイラが揃った環境でのみ:
python3 intermediate/scripts/preflight_reader.py --focused-bend
```

失敗した検査を直してローカルで再実行する。これは既存テストの選択実行であり、全CIの代替ではない。全Bend実行・独立オラクル・仮想X11検査は既存workflowと同条件で別途確認する。

### 3. PDFとZIPを同一原稿から再生成

リポジトリルートから実行する。以下はbash用のコマンドである。途中で失敗した場合はそこで止め、原因を修正してから再開する。

```bash
set -euo pipefail
build="$(mktemp -d)"
latexmk -xelatex -interaction=nonstopmode -halt-on-error \
  -file-line-error -outdir="$build" intermediate/Intermediate_Textbook.tex
test -s "$build/Intermediate_Textbook.log"
if grep -nE 'Overfull|Underfull|LaTeX Font Warning|LaTeX Warning|Missing character:' \
  "$build/Intermediate_Textbook.log"; then
  echo 'TeX warnings detected' >&2
  exit 1
fi
cp "$build/Intermediate_Textbook.pdf" 'intermediate/Bend2を使いこなす_プレビュー.pdf'
python3 scripts/build_reader_bundle.py intermediate
python3 -m unittest discover -s tests -p 'test_reader_bundle.py' -v
pdftotext -layout 'intermediate/Bend2を使いこなす_プレビュー.pdf' "$build/text.txt"
grep -F 'BEND2-GUI-1|20261029|0|199|END' "$build/text.txt"
grep -F 'BEND2-SAVE-1|c0|f1|END' "$build/text.txt"
pdfinfo 'intermediate/Bend2を使いこなす_プレビュー.pdf'
```

全ページの目視で見出し・改ページ・余白・Listing・図表・文字欠落を確認する。フォントやTeX環境が異なる場合、CIとの描画差が生じ得るため同等環境で生成し直す。旧版との違いは改稿によるものであり、この段階で旧版との同一性テストが通らないのは正常である。検査を省略するのではなく、先に新しい配布物をコミットする。

### 4. 作業ブランチで配布物を同期し、再現性を検査

```bash
git diff --stat
git add -- 'intermediate/Bend2を使いこなす_プレビュー.pdf' \
  reader-packages/bend2-intermediate-reader-preview.zip
git diff --cached --stat
git commit -m "build(intermediate): refresh reviewed reader PDF and ZIP"
# 同じ原稿から上の手順3をもう一度実施してから:
python3 intermediate/scripts/check_bundle_consistency.py
git status --short
```

再生成されたPDFのメタデータだけが異なる場合、同一性検査成功後に作業ツリーのPDF・ZIPをコミット版へ戻してよい。原稿・ソースを後から変更した場合は手順2〜4をやり直す。PRなしの作業ブランチへのpushは現在のworkflow定義では自動CIを起動しない。PR #167へ反映するのは、既知の失敗が解消し、配布物・静的検査・実行検査が揃った後の一回にまとめる。マージは別工程。

### 5. 現環境でできないこと

GitHub connectorでartifactの取得は可能だが、作業コンテナからGitHubへのgit通信は名前解決に失敗し、Bendも導入されていない。現環境では最新ソースの完全なcloneやバイナリコミットを実施できない。認証済みcloneでの手順が必要であり、実施していない検査は成功と記録しない。GitHub Actionsの権限や検査基準は変更しない。

## 外部レビュー用全部入りZIP

認証済みcloneの作業ブランチで、`python3 intermediate/scripts/build_review_bundle.py --out ../bend2-review` を実行します。Bend/Leanの選択実行も含める場合は `--focused-bend` を追加します。スクリプトは追跡済みHEADから別の一時ディレクトリへ展開し、最新PDFと学習用ZIPを生成し、構造・配布検査を通った場合だけ全部入りZIPを作ります。CI・元の作業ツリーは変更しません。全ページ目視と全実行検収は別途必要です。旧版artifactを混ぜず、レビュー担当には `REVIEW_START_HERE.md` と同一版のPDFを渡します。

直接git cloneできない環境でも、対象コミットのGitHubソースZIPを取得できれば組版できます。GitHubの`archive/<40桁SHA>.zip`をダウンロードし、展開したスクリプトを次のように実行してください。

```sh
python3 intermediate/scripts/build_review_bundle.py \
  --source-zip /path/to/source.zip --expected-head <40桁SHA> --out ../bend2-review
```

ソースZIPはレビュー用完成ZIPではありません。生成処理は旧中級PDFと学習ZIPを破棄します。アーカイブのルート名と承認済み表紙のGit blob SHAを照合しますが、ルート名だけでは全ファイルが指定コミットと同じことの暗号学的証明にはならないため、公式GitHubの対象コミットから直接取得したZIPを用います。
