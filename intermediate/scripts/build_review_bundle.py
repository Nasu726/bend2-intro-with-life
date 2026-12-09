#!/usr/bin/env python3
"""Build a complete, version-consistent external review ZIP without CI.

Requires a local clone, Python, XeLaTeX/latexmk, Poppler and the book's fonts.
Always builds from the committed HEAD; never reuses the old intermediate PDF.
"""
from __future__ import annotations

import argparse
from hashlib import sha256
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile
import zipfile

ROOT = Path(__file__).resolve().parents[2]
PDF = Path("intermediate/Bend2を使いこなす_プレビュー.pdf")
READER = Path("reader-packages/bend2-intermediate-reader-preview.zip")
COVER = "ba9b5c4cb296e3adfd119ace6b55abc419c6faf1"
WARN = re.compile(r"Overfull|Underfull|LaTeX Font Warning|LaTeX Warning|Missing character:")


def run(cwd: Path, *args: str) -> None:
    print("+", *args, flush=True)
    subprocess.run(args, cwd=cwd, check=True)


def output(cwd: Path, *args: str) -> str:
    return subprocess.check_output(args, cwd=cwd, text=True).strip()


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out", type=Path, default=ROOT.parent / "bend2-review")
    parser.add_argument("--focused-bend", action="store_true",
                        help="also run selected Bend/Lean checks before packaging")
    args = parser.parse_args()
    out = args.out.resolve()
    for tool in ("git", "latexmk", "xelatex", "pdftotext", "pdfinfo"):
        if shutil.which(tool) is None:
            raise SystemExit("Required local tool is missing: " + tool)
    if output(ROOT, "git", "status", "--porcelain", "--untracked-files=no"):
        raise SystemExit("Commit or discard tracked modifications first.")
    head = output(ROOT, "git", "rev-parse", "HEAD")
    if output(ROOT, "git", "rev-parse", "HEAD:intermediate/cover_art.tex") != COVER:
        raise SystemExit("Approved cover changed.")
    with tempfile.TemporaryDirectory(prefix="bend2-review-") as temporary:
        tmp = Path(temporary)
        source = tmp / "source"
        source.mkdir()
        archive = tmp / "source.zip"
        run(ROOT, "git", "archive", "--format=zip", "-o", str(archive), head)
        with zipfile.ZipFile(archive) as zf:
            for name in zf.namelist():
                if not (source / name).resolve().is_relative_to(source):
                    raise ValueError("Unsafe archive entry: " + name)
            zf.extractall(source)
        # Retain the complete tracked snapshot (including dependencies for
        # the intro tests), but discard both obsolete intermediate artifacts.
        for rel in (PDF, READER):
            (source / rel).unlink(missing_ok=True)
        preflight = ["--focused-bend"] if args.focused_bend else []
        run(source, sys.executable, "intermediate/scripts/preflight_reader.py", *preflight)
        build = tmp / "build"
        build.mkdir()
        run(source, "latexmk", "-xelatex", "-interaction=nonstopmode",
            "-halt-on-error", "-file-line-error", "-outdir=" + str(build),
            "intermediate/Intermediate_Textbook.tex")
        log = (build / "Intermediate_Textbook.log").read_text(encoding="utf-8", errors="replace")
        if WARN.search(log):
            raise SystemExit("TeX warnings:\n" + "\n".join(
                line for line in log.splitlines() if WARN.search(line)))
        shutil.copyfile(build / "Intermediate_Textbook.pdf", source / PDF)
        run(source, sys.executable, "scripts/build_reader_bundle.py", "intermediate")
        run(source, sys.executable, "-m", "unittest", "discover", "-s", "tests",
            "-p", "test_reader_bundle.py", "-v")
        pdf_text = output(source, "pdftotext", "-layout", str(PDF), "-")
        for expected in ("BEND2-GUI-1|20261029|0|199|END", "BEND2-SAVE-1|c0|f1|END"):
            if expected not in pdf_text:
                raise SystemExit("Missing exact PDF text: " + expected)
        info = output(source, "pdfinfo", str(PDF))
        with zipfile.ZipFile(source / READER) as zf:
            pdf_entries = [n for n in zf.namelist() if n.endswith("/textbook.pdf")]
            if len(pdf_entries) != 1 or zf.read(pdf_entries[0]) != (source / PDF).read_bytes():
                raise AssertionError("Reader ZIP PDF mismatch.")
        # The outer archive includes editing materials and solutions. The
        # inner learner ZIP retains the existing strict distribution allowlist.
        entries = {}
        for p in sorted(source.rglob("*")):
            rel = p.relative_to(source)
            if p.is_file() and "__pycache__" not in rel.parts and p.suffix != ".pyc":
                entries["source/" + rel.as_posix()] = p.read_bytes()
        entries["textbook.pdf"] = (source / PDF).read_bytes()
        entries["learner.zip"] = (source / READER).read_bytes()
        status = "選択したBend/Lean実行検査も成功" if args.focused_bend else "Bend/Lean実行検査は未実施"
        entries["REVIEW_START_HERE.md"] = (
            "# 『Bend 2を使いこなす』外部レビュー用\n\n"
            f"原稿・コードの基準コミット: {head}\n\n"
            "まず textbook.pdf を読み、learner.zip を展開して実習を確認してください。"
            "source/intermediate/ に全原稿・ソース・解答・テスト・制作資料があります。\n\n"
            "## 収録内容\n\n"
            "- textbook.pdf：このコミットから再生成した中級書PDF\n"
            "- learner.zip：読者向けのPDF・サンプル・ゲームコード・案内\n"
            "- source/：Git履歴を除く追跡ファイル一式。中級書の旧PDF/ZIPは新版に置換済み\n"
            "- source/intermediate/solutions/：参考解答とPython参照実装\n"
            "- source/intermediate/CHAPTER_MAP.md：旧章番号との対応\n"
            "- SHA256SUMS：収録ファイルの照合用ハッシュ\n\n"
            "## 検収状況\n\n"
            "このパッケージ生成時に構造・静的検査、組版警告検査、"
            "配布ZIP検査とPDF文字列照合が成功しました。"
            f"{status}。全CI・GUI実機・物理GPU・音声再生・全ページ目視の成功は"
            "この生成スクリプトだけでは保証しません。配布確定版ではなくレビュー候補です。\n\n"
            "レビューでは説明順・記法・実習と期待出力・章間の接続・PDFの見やすさを評価してください。"
            "制作記録と旧補稿は現行TeX本文の代替ではありません。\n"
        ).encode("utf-8")
        entries["PDF_INFO.txt"] = (info + "\n").encode("utf-8")
        entries["SHA256SUMS"] = "".join(
            f"{sha256(data).hexdigest()}  {name}\n" for name, data in sorted(entries.items())
        ).encode("utf-8")
        out.mkdir(parents=True, exist_ok=True)
        target = out / f"bend2-intermediate-review-{head[:12]}.zip"
        # Write to a temporary sibling; never leave a partial final ZIP.
        pending = target.with_suffix(".zip.tmp")
        try:
            with zipfile.ZipFile(pending, "w", zipfile.ZIP_DEFLATED, compresslevel=9) as zf:
                for name, data in sorted(entries.items()):
                    zf.writestr(name, data)
            with zipfile.ZipFile(pending) as zf:
                if zf.testzip() or set(zf.namelist()) != set(entries):
                    raise AssertionError("Review ZIP verification failed.")
                for name, data in entries.items():
                    if sha256(zf.read(name)).digest() != sha256(data).digest():
                        raise AssertionError("Review ZIP hash mismatch: " + name)
            pending.replace(target)
        finally:
            pending.unlink(missing_ok=True)
        print(f"Created {target}: {len(entries)} files, {target.stat().st_size:,} bytes")


if __name__ == "__main__":
    main()
