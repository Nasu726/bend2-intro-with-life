import Base

# Array.atomic.addは更新後の配列と更新前の値を返す。
# 順次実行の例であり、並列競合を検査するものではない。
def read_after(r: Array<U32> & U32) -> IO(Unit):
  (unused, after) = r
  IO.print(U32.show(after))

def show_values(r: Array<U32> & U32) -> IO(Unit):
  (array, before) = r
  do IO<Unit>:
    Unit <- IO.print(U32.show(before))
    read_after(Array.get(U32, array, 0))

def main() -> IO(Unit):
  show_values(Array.atomic.add(Array.new(U32, 1n, 5), 0, 3))
