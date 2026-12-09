# 10×10 GUIの公開操作履歴を版番号付きの形式で保存・復元する。
# 開く・読む・書く処理が失敗してもゲームは継続する。保存形式は共通。
# ファイル名（カレントディレクトリからの相対パス）：minesweeper_nxn_save.txt
# 正規形式：BEND2-GUI-1|<seed>|<code>|...|END
# 操作番号は2*cell+buttonで0〜199。地雷の真の配置は保存しない。
import Base
import ./nxn_gui_history.bend as History

def encode(entries: List<&2, U32>) -> String:
  match entries:
    case Nil{}:
      "END"
    case entry <> rest:
      U32.show(entry) ++ "|" ++ encode(rest)

def payload(+seed: U32, entries: List<&2, U32>) -> String:
  "BEND2-GUI-1|" ++ U32.show(seed) ++ "|" ++ encode(entries)

# GUIの起動引数の解析にも使う。U32.showと同じ十進表記だけを受理する。
# 0とU32の最大値も含む。
def canonical_decimal(valid: Bool, seed: U32) -> Maybe<&2, U32>:
  match valid:
    case True{}:
      Some{seed}
    case False{}:
      None{}

def checked_decimal(text: String, value: Maybe<&2, U32>) -> Maybe<&2, U32>:
  match value:
    case None{}:
      None{}
    case Some{+seed}:
      canonical_decimal(String.eq(text, U32.show(seed)), seed)

def read_decimal(+text: String) -> Maybe<&2, U32>:
  checked_decimal(text, U32.read(text))

type Parsed is Data:
  ExpectEnd{}
  Valid{entries: List<&2, U32>}

def permit_end(ok: Bool) -> Maybe<&2, Parsed>:
  match ok:
    case True{}:
      Some{Valid{Nil{}}}
    case False{}:
      None{}

def permit_code(ok: Bool, code: U32, tail: List<&2, U32>) ->
  Maybe<&2, Parsed>:
  match ok:
    case True{}:
      Some{Valid{code <> tail}}
    case False{}:
      None{}

# 読み取った整数の範囲を検査してから再生リストへ残す。
# アフィン性の検査を満たすため、補助関数のcodeを複製可能にする。
def bounded_code(+code: U32, tail: List<&2, U32>) ->
  Maybe<&2, Parsed>:
  permit_code(U32.is_lt(code, 200), code, tail)

def parsed_code(value: Maybe<&2, U32>, tail: List<&2, U32>) ->
  Maybe<&2, Parsed>:
  match value:
    case None{}:
      None{}
    case Some{code}:
      bounded_code(code, tail)

def merge_token(+token: String, suffix: Maybe<&2, Parsed>) ->
  Maybe<&2, Parsed>:
  match suffix:
    case None{}:
      None{}
    case Some{ExpectEnd{}}:
      permit_end(String.eq(token, "END"))
    case Some{Valid{entries}}:
      parsed_code(read_decimal(token), entries)

def parse_tokens(tokens: List<&2, String>) -> Maybe<&2, Parsed>:
  match tokens:
    case Nil{}:
      Some{ExpectEnd{}}
    case token <> rest:
      merge_token(token, parse_tokens(rest))

def finish_tokens(parsed: Maybe<&2, Parsed>, seed: U32) -> History.Recovery:
  match parsed:
    case Some{Valid{entries}}:
      History.restore(seed, entries)
    case _:
      History.Corrupt{}

def with_seed(value: Maybe<&2, U32>, tokens: List<&2, String>) ->
  History.Recovery:
  match value:
    case None{}:
      History.Corrupt{}
    case Some{seed}:
      finish_tokens(parse_tokens(tokens), seed)

def split_seed(fields: List<&2, String>) -> History.Recovery:
  match fields:
    case Nil{}:
      History.Corrupt{}
    case seed_text <> tokens:
      with_seed(read_decimal(seed_text), tokens)

def with_header(valid: Bool, fields: List<&2, String>) -> History.Recovery:
  match valid:
    case False{}:
      History.Corrupt{}
    case True{}:
      split_seed(fields)

def split_header(fields: List<&2, String>) -> History.Recovery:
  match fields:
    case Nil{}:
      History.Corrupt{}
    case header <> rest:
      with_header(String.eq(header, "BEND2-GUI-1"), rest)

def bounded_parse(valid: Bool, text: String) -> History.Recovery:
  match valid:
    case False{}:
      History.Corrupt{}
    case True{}:
      split_header(String.split(text, Chr{124}))

# 4097バイトを要求し、読み取れた文字列が4096文字を超えれば拒否する。
def deserialize(+text: String) -> History.Recovery:
  bounded_parse(Nat.is_le(String.length(text), 4096n), text)

def finish_write(model: History.Model,
                 result: File & Result<&1, &1, U32 & String, Unit>) ->
  IO(History.Model):
  (file, result) = result
  match result:
    case Done{value}:
      do IO<History.Model>:
        Unit <- File.close(file)
        return model
    case Fail{error}:
      do IO<History.Model>:
        Unit <- File.close(file)
        return model

def finish_open_write(model: History.Model, text: String,
                      opened: Result<&1, &1, U32 & String, File>) ->
  IO(History.Model):
  match opened:
    case Fail{error}:
      IO.pure(History.Model, model)
    case Done{file}:
      do IO<History.Model>:
        result: File & Result<&1, &1, U32 & String, Unit> <-
          File.write(file, text)
        finish_write(model, result)


def save_if_valid(valid: Bool, model: History.Model, text: String) ->
  IO(History.Model):
  match valid:
    case False{}:
      IO.pure(History.Model, model)
    case True{}:
      do IO<History.Model>:
        opened: Result<&1, &1, U32 & String, File> <-
          File.open("minesweeper_nxn_save.txt", "w")
        finish_open_write(model, text, opened)

# 不正な履歴では既存ファイルを開いたり切り詰めたりしない。
# 入出力が失敗してもゲームは保持する。この比較用保存関数は成否を返さない。
# 地雷配置を保存せず、複製できないゲーム状態をそのまま返す。
def save(model: History.Model) -> IO(History.Model):
  match model:
    case History.Model{game, +newest_first, +seed}:
      +chronological = List.reverse(&2, U32, newest_first)
      save_if_valid(
        Bool.and(Nat.is_le(List.length(&2, U32, chronological), 512n),
                 History.valid_entries(chronological)),
        History.Model{game, newest_first, seed},
        payload(seed, chronological))

def finish_read(result: File & Result<&1, &1, U32 & String, String>) ->
  IO(History.Recovery):
  (file, status) = result
  match status:
    case Done{text}:
      do IO<History.Recovery>:
        Unit <- File.close(file)
        return deserialize(text)
    case Fail{error}:
      do IO<History.Recovery>:
        Unit <- File.close(file)
        return History.Corrupt{}

def finish_open_read(opened: Result<&1, &1, U32 & String, File>) ->
  IO(History.Recovery):
  match opened:
    case Fail{error}:
      IO.pure(History.Recovery, History.Corrupt{})
    case Done{file}:
      do IO<History.Recovery>:
        result: File & Result<&1, &1, U32 & String, String> <-
          File.read(file, 4097)
        finish_read(result)

# 保存先がないか読めなければCorruptを返し、GUIは現在のモデルを保持する。
def load() -> IO(History.Recovery):
  do IO<History.Recovery>:
    opened: Result<&1, &1, U32 & String, File> <-
      File.open("minesweeper_nxn_save.txt", "r")
    finish_open_read(opened)

# 純粋な解析の確認。実際のファイル入出力はPythonの検査で扱う。
def main() -> U32:
  History.recovered_snapshot(
    deserialize("BEND2-GUI-1|20261029|0|199|END"), 99)
