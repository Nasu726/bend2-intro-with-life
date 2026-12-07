import Base

# 年月日ではなく経過時間を測る。
def elapsed(first: Nat, last: Nat) -> Nat:
  Nat.sub(last, first)

def main() -> IO(Unit):
  do IO<Unit>:
    start: Nat <- IO.now()
    Unit <- IO.sleep(20)
    finish: Nat <- IO.now()
    IO.print(Nat.show(elapsed(start, finish)))
