# 中級編の配布物更新手順（編集者用）

## 取得経路

Intermediate textbook の PDF ジョブは、原稿のコンパイル・警告検査・ZIP許可リスト検査を通った生成物を `intermediate-reader-materials` としてアップロードする。後続のASCII検査とコミット済み配布物との同一性検査も確認すること。古い配布物との差だけで最後の検査が失敗していても、このartifactは取得できる。

2026-12-07にPR #167のソースHEAD `570b1699b30576b7814c7d2ed925178967ed6d63` から生成されたrun [47841860057](https://github.com/Nasu726/bend2-intro-with-life/actions/runs/47841860057) のartifact ID 16069489108を取得確認した。131ページ、102 ZIPエントリ、PDF単体とZIP内PDFがバイト一致。保存形式のASCII文字列2種もpdftotextで確認。これは最終検収済みの配布版ではない。

## コミットする際の手順

GitHub CLIで認証済みのローカルcloneから、対象のPRブランチの原稿HEADとCIのheadShaが一致することを確認する。**最新の検収対象に差し替え、古いrunをそのまま使わない。** 以下は今回のartifactに対する例であり、現在のソースが改稿された場合は新runの値に更新する。

```bash
git switch review/learner-first-20261207
git pull --ff-only
# この時点で既存の未コミット変更がないことを確認する。
git status --short
gh run view 47841860057 --json headSha,headBranch,conclusion
# 原稿・コードに後続変更があれば、このrunを使用しない。
tmp="$(mktemp -d)"
gh run download 47841860057 -n intermediate-reader-materials -D "$tmp"
find "$tmp" -type f
```

取得物の2ファイルを確認し、対応する既存パスへコピーする。gh run downloadの出力階層はfindの結果から確定すること。PDFの単体とZIP内PDF、許可リスト、同梱ソースを照合する。

```bash
python3 -m unittest tests.test_reader_bundle -v
# 配布ZIPを同じPDFと同じ原稿・サンプルから再生成し、差を確認する。
python3 scripts/build_reader_bundle.py intermediate
git diff --stat
git status --short
```

PDF・ZIPの2ファイルだけをステージし、コミットする。コミット前に組版・ASCII検査を通ったrunであること、PDFが今回の版であること、表紙を変更していないことを確認する。push後は通常のCIで全ページ比較・PDFテキスト・ZIP同一性・実行検査を再検収する。コミット後も原稿を更新した場合は再度この手順を行う。

```bash
git add -- 'intermediate/Bend2を使いこなす_プレビュー.pdf' \
  reader-packages/bend2-intermediate-reader-preview.zip
git diff --cached --stat
git commit -m "build(intermediate): refresh verified reader PDF and ZIP"
git push origin HEAD:review/learner-first-20261207
```

GitHub Actionsの権限は read-only のままとし、PRで任意のコードを実行するジョブに書込トークンを追加しない。自動コミットのための権限拡張、検査の緩和、旧版の上書き公開、マージは行わない。現環境ではGitHub connectorでartifactの取得が可能だが、ローカルgitのGitHubへの通信は名前解決に失敗する。connectorのテキスト編集操作でバイナリを置換することはできないため、別の認証済みcloneでの同期が必要。
