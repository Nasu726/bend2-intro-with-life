import Base

# 同じキーを上書きし、別のキーを削除する。
def bool_text(b: Bool) -> String:
  match b:
    case True{}:
      "True"
    case False{}:
      "False"

def after_has(r: Map<&2, U32> & Bool) -> IO(Unit):
  (m, exists) = r
  do IO<Unit>:
    Unit <- IO.print("games exists: " ++ bool_text(exists))
    IO.print("Map size: " ++ Nat.show(Map.size(&2, U32, m)))

def after_get(r: Map<&2, U32> & U32) -> IO(Unit):
  (m, wins) = r
  do IO<Unit>:
    Unit <- IO.print("wins: " ++ U32.show(wins))
    after_has(Map.has(&2, U32, m, "games"))

def main() -> IO(Unit):
  m0 = Map.new(&2, U32)
  m1 = Map.set(&2, U32, m0, "wins", 7)
  m2 = Map.set(&2, U32, m1, "games", 10)
  m3 = Map.set(&2, U32, m2, "wins", 8)
  m4 = Map.del(&2, U32, m3, "games")
  after_get(Map.get(U32, 0, m4, "wins"))
