import Base

# 完了した結果はSome、時間切れはNone。
# 時間切れの後も開始した処理が続く場合がある。
def explain(result: Maybe<&1, U32>) -> IO(Unit):
  match result:
    case Some{value}:
      IO.print(U32.show(value))
    case None{}:
      IO.print("Timed out")

def main() -> IO(Unit):
  do IO<Unit>:
    result: Maybe<&1, U32> <- IO.within(U32, 1000, IO.pure(U32, 7))
    explain(result)
