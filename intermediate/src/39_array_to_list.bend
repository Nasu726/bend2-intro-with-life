import Base

# リストの操作が必要な場合だけ配列全体をリストへ変換する。
def add(acc: U32, x: U32) -> U32:
  (acc + x : U32)

def main() -> U32:
  xs = Array.new(U32, 2n, 1)
  ys = Array.set(U32, xs, 0, 7)
  items = Array.to_list(~U32, ys)
  List.foldl(~&1, ~U32, ~U32, ~add, items, 0)
