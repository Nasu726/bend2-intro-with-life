import Base

# IO.argsは実行ファイルまたはソースのパスを含むリストを返す。
def main() -> IO(Unit):
  do IO<Unit>:
    xs: List<String> <- IO.args()
    IO.print(Nat.show(List.length(&1, String, xs)))
