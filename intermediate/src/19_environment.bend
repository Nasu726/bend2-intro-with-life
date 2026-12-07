import Base

# 指定した名前の環境変数が存在しない場合もある。
def env_length(value: Result<&1, &1, U32 & String, String>) -> Nat:
  match value:
    case Done{s}:
      String.length(s)
    case Fail{problem}:
      0n

def main() -> IO(Unit):
  do IO<Unit>:
    result: Result<&1, &1, U32 & String, String> <- IO.get_env("PATH")
    IO.print(Nat.show(env_length(result)))
