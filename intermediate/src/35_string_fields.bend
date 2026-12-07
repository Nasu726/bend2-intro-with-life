import Base

# 設定の一行をキーと値に分割する。
# Chr{61}は文字 '=' を表す。
def main() -> Nat:
  fields = String.split("board-size=4", Chr{61})
  List.length(&2, String, fields)
