import Base

# Map.hasは辞書と所属判定の真偽値を返す。
# 返された辞書を次の検索に渡す。
def bool_text(b: Bool) -> String:
  match b:
    case True{}:
      "True"
    case False{}:
      "False"

def show_second(r: Map<&2, U32> & Bool, first: Bool) -> IO(Unit):
  (m, second) = r
  do IO<Unit>:
    Unit <- IO.print("wins: " ++ bool_text(first))
    IO.print("losses: " ++ bool_text(second))

def show_first(r: Map<&2, U32> & Bool) -> IO(Unit):
  (m, first) = r
  show_second(Map.has(&2, U32, m, "losses"), first)

def main() -> IO(Unit):
  m0 = Map.new(&2, U32)
  m1 = Map.set(&2, U32, m0, "wins", 0)
  show_first(Map.has(&2, U32, m1, "wins"))
