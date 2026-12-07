import Base

# 公開済みのマスへの旗操作を拒否する。
# これは純粋なゲーム規則の失敗であり、IOエラーではない。
type Cell is Data:
  Hidden{}
  Flag{}
  Open{}

def flag(s: Cell) -> Result<&2, &2, String, Cell>:
  match s:
    case Hidden{}:
      Done{Flag{}}
    case Flag{}:
      Done{Flag{}}
    case Open{}:
      Fail{"an open square cannot be flagged"}

def cell_name(cell: Cell) -> String:
  match cell:
    case Hidden{}:
      "Hidden"
    case Flag{}:
      "Flag"
    case Open{}:
      "Open"

def result_text(r: Result<&2, &2, String, Cell>) -> String:
  match r:
    case Done{cell}:
      "Done: " ++ cell_name(cell)
    case Fail{reason}:
      "Fail: " ++ reason

law hidden_can_be_flagged:
  {flag(Hidden{}) == Done{Flag{}} : Result<&2, &2, String, Cell>}

def hidden_can_be_flagged():
  {==}

def main() -> IO(Unit):
  do IO<Unit>:
    Unit <- IO.print(result_text(flag(Hidden{})))
    IO.print(result_text(flag(Open{})))
