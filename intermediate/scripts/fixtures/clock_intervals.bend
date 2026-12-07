import Base

# 0、20、100ミリ秒の待機前後の時計値を表示する。
# 検査では時計値の差を調べ、厳密な待機時間は要求しない。
def main() -> IO(Unit):
  do IO<Unit>:
    a: Nat <- IO.now()
    Unit <- IO.sleep(0)
    b: Nat <- IO.now()
    Unit <- IO.print(Nat.show(a))
    Unit <- IO.print(Nat.show(b))
    c: Nat <- IO.now()
    Unit <- IO.sleep(20)
    d: Nat <- IO.now()
    Unit <- IO.print(Nat.show(c))
    Unit <- IO.print(Nat.show(d))
    e: Nat <- IO.now()
    Unit <- IO.sleep(100)
    f: Nat <- IO.now()
    Unit <- IO.print(Nat.show(e))
    IO.print(Nat.show(f))
