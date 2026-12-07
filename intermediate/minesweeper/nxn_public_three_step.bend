# Three PUBLIC clues in a 3 x 3 board: (0,0), (2,1), (6,1).
# Reuse the certified-safe results by hand; this is NOT an automatic
# fixed-point solver. Flags and the hidden mine layout are never inputs.
import Base
import ./nxn_public_local.bend as Rule

# 確定したマス番号を、空白区切りで表示する。
def indices_text(items: List<U32>) -> String:
  match items:
    case Nil{}:
      ""
    case item <> rest:
      " " ++ U32.show(item) ++ indices_text(rest)

def show_decision(result: Rule.Decision) -> IO(Unit):
  match result:
    case Rule.Safe{indices}:
      IO.print("Safe:" ++ indices_text(indices))
    case Rule.Mines{indices}:
      IO.print("Mines:" ++ indices_text(indices))
    case Rule.NoMove{}:
      IO.print("NoMove")
    case Rule.Inconsistent{}:
      IO.print("Inconsistent")

def first() -> Rule.Decision:
  Rule.infer(3, 0, 0, Nil{}, [0, 2, 6])

def second() -> Rule.Decision:
  Rule.infer(3, 2, 1, Nil{}, [0, 1, 3, 4, 6])

def third() -> Rule.Decision:
  Rule.infer(3, 6, 1, Nil{}, [0, 1, 3, 4, 6])

def main() -> IO(Unit):
  do IO<Unit>:
    Unit <- show_decision(first())
    Unit <- show_decision(second())
    show_decision(third())
