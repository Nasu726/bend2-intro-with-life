import Base

# 連結リストを作り、標準ライブラリで長さを求める。
def main() -> Nat:
  xs = List.replicate(U32, 3n, 7)
  List.length(&2, U32, xs)
