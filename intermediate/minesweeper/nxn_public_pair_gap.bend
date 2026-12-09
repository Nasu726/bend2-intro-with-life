# 単独数字規則の固定点では得られない推論を、2個の公開数字で示す。
# 1番と4番の公開数字1、およびそれぞれの未知近傍だけを使う。
# どちらの推論器にも真の地雷配置や旗を入力しない。
import Base
import ./nxn_public_many_fixpoint.bend as Many
import ./nxn_public_three_fixpoint.bend as Fix
import ./nxn_public_subset.bend as Subset

def indices_text(items: List<U32>) -> String:
  match items:
    case Nil{}:
      ""
    case item <> rest:
      " " ++ U32.show(item) ++ indices_text(rest)

def show_extra(result: Subset.Decision) -> IO(Unit):
  match result:
    case Subset.Safe{indices}:
      IO.print("New safe:" ++ indices_text(indices))
    case Subset.Mines{indices}:
      IO.print("New mines:" ++ indices_text(indices))
    case Subset.NoMove{}:
      IO.print("NoMove")
    case Subset.Inconsistent{}:
      IO.print("Inconsistent")

# 単独規則の固定点と差集合規則の新しい確定手を別々に表示する。
def main() -> IO(Unit):
  do IO<Unit>:
    Unit <- Fix.show(Many.infer_many(
      3, [Many.Clue{1, 1}, Many.Clue{4, 1}],
      10n, Nil{}, [1, 4]))
    show_extra(Subset.infer(
      [0, 2, 3, 5], [0, 2, 3, 5, 6, 7, 8], 1, 1))
