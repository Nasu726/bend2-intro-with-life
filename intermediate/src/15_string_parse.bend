import Base

# 文字列から数値への変換は失敗し得る。先に空白を除去する。
def parsed_number(value: Maybe<&2, U32>) -> U32:
  match value:
    case Some{n}:
      n
    case None{}:
      0

def main() -> U32:
  cleaned = String.trim(" 42 ")
  parsed_number(U32.read(cleaned))
