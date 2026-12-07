import Base

# 乱数の取得は失敗し得るため、IOの中にResultがある。
def main() -> IO(Unit):
  do IO<Unit>:
    random_value: U32 <- IO.try(U32, IO.random_u32())
    IO.print(U32.show(random_value))
