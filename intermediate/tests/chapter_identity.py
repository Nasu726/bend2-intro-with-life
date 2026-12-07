"""Identify legacy editorial contracts by chapter title, not current position.

Legacy test filenames/IDs refer to the pre-2026-12-07 ordering. Runtime
contracts are unchanged. The current physical order is checked independently.
"""
import re

LEGACY_TITLES = (
    "Baseを調べる",
    "数値、文字、比較を正しく選ぶ",
    "ListとArrayの詳しい使い方",
    "MapとSetを使う",
    "失敗、選択肢、依存する値",
    "IOを読む",
    "Fileとリソースの受け渡し",
    "引数、時刻、乱数、プロセス",
    "IO.fork、Chanとタイムアウト",
    "TCP、UDPと外部環境",
    "Imageと四分木",
    "Appとイベントの処理",
    "マインスイーパーの状態",
    "表示と入力をテストする",
    "lawを先に書く",
    "等式、帰納法、補題と書き換え",
    "盤面の不変条件",
    "証明の範囲と信頼境界",
    "CPU、GPU、Array.atomic",
    "C・JavaScriptと外部連携",
    "一人で遊べるアプリにする",
    "発展：公開情報から確実な手を求める",
    "API索引と次の学習",
)
CURRENT_ORDER = (1, 2, 3, 4, 5, 6, 7, 8, 11, 12, 13, 14, 15, 16, 17, 18, 21, 22, 9, 10, 19, 20, 23)
CHAPTER = re.compile(r"^\\chapter\{([^}\n]+)\}", re.MULTILINE)


def chapter_index(source: str, legacy_number: int) -> int:
    title = LEGACY_TITLES[legacy_number - 1]
    matches = [i for i, match in enumerate(CHAPTER.finditer(source))
               if match.group(1) == title]
    if len(matches) != 1:
        raise AssertionError(f"Expected one chapter titled {title}, got {len(matches)}")
    return matches[0]


def chapter_includes_heading(source: str, legacy_number: int) -> str:
    body = source.split(r"\chapter*{付録A：検証環境と保証範囲}", 1)[0]
    headers = list(CHAPTER.finditer(body))
    i = chapter_index(body, legacy_number)
    return body[headers[i].start():headers[i + 1].start() if i + 1 < len(headers) else len(body)]


def legacy_bodies(source: str) -> list[str]:
    return [chapter_includes_heading(source, n) for n in range(1, len(LEGACY_TITLES) + 1)]
