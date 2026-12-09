# 任意個数の公開数字に対する固定点までの伝播。
# 入力は公開数字と独立に確定した地雷・安全マスだけ。
# 旗・真の地雷配置・地雷総数をこの推論規則に渡してはならない。
# 単独数字規則の反復であり、一般の制約充足問題を解くものではない。
import Base
import ./nxn_geometry.bend as Geo
import ./nxn_public_local.bend as Rule
import ./nxn_public_three_fixpoint.bend as Fix

# List<&2, Clue>に格納する再利用可能な数字はTypeでなくDataに属する必要がある。
# Typeに属する値は実行時のこのリストの要素にできない。
type Clue is Data:
  Clue{index: U32, value: U32}

# 重複・範囲外・未公開の数字を拒否する。公開数字の位置は
# 初期安全集合にすべて含める。旗で代用してはならない。
# 残りの初期確定情報は整列済み・重複なし・範囲内・矛盾なしで、
# 呼び出し側が独立に確定させている必要がある。
def valid_clues(+n: U32, clues: List<&2, Clue>,
                +safe: List<&2, U32>, +seen: List<&2, U32>) -> Bool:
  match clues:
    case Nil{}:
      True{}
    case item <> rest:
      match item:
        case Clue{+index, value}:
          Bool.and(Geo.valid_index(n, index),
          Bool.and(U32.is_lt(value, 9),
          Bool.and(Rule.contains(safe, index),
          Bool.and(Bool.not(Rule.contains(seen, index)),
                   valid_clues(n, rest, safe, index <> seen)))))

# 1巡で各公開数字に同じ単独数字規則を1回ずつ適用する。
# 残りの規則を先に適用しても伝播順が変わるだけで、
# 固定点は変わらない。確定集合は反復のたびに単調に増える。
def one_round(+n: U32, clues: List<&2, Clue>,
              state: Fix.Propagation) -> Fix.Propagation:
  match clues:
    case Nil{}:
      state
    case item <> rest:
      match item:
        case Clue{index, value}:
          Fix.apply(n, index, value, one_round(n, rest, state))

# Bendでは引数を場合分けできるが、関数呼び出しの結果を直接場合分けできない。
# 初期状態のchanged=Trueは最初の1巡を要求する。
# 以後、変化のない1巡は固定点を表す。変化が残ったまま燃料が
# 尽きた場合はLimit。すべてのmatchは引数かフィールドを調べる。
def iterate(fuel: Nat, +n: U32, +clues: List<&2, Clue>,
            state: Fix.Propagation) -> Fix.Propagation:
  match fuel:
    case 0n:
      Fix.exhausted(state)
    case 1n+k:
      match state:
        case Fix.Inconsistent{}:
          Fix.Inconsistent{}
        case Fix.Limit{}:
          Fix.Limit{}
        case Fix.Closure{mines, safe, changed}:
          match changed:
            case False{}:
              Fix.Closure{mines, safe, False{}}
            case True{}:
              iterate(k, n, clues,
                      one_round(n, clues, Fix.Closure{mines, safe, False{}}))

def checked(ok: Bool, fuel: Nat, +n: U32,
            +clues: List<&2, Clue>,
            mines: List<&2, U32>, safe: List<&2, U32>) -> Fix.Propagation:
  match ok:
    case False{}:
      Fix.Inconsistent{}
    case True{}:
      iterate(fuel, n, clues, Fix.Closure{mines, safe, True{}})

# 燃料は完全な巡回回数の上限。初期情報が有効ならn*n+1で足りる。
# 変化のある巡回では新たに少なくとも1マスが確定するためである。
# 不十分な燃料はLimitで検出できる。数字の空リストも許容する。
def infer_many(+n: U32, +clues: List<&2, Clue>, fuel: Nat,
               mines: List<&2, U32>, +safe: List<&2, U32>) -> Fix.Propagation:
  checked(Bool.and(Geo.valid_size(n), valid_clues(n, clues, safe, Nil{})),
          fuel, n, clues, mines, safe)

# 公開済みの1・2・4・5番から7・8番の安全性を確定する。
def main() -> IO(Unit):
  Fix.show(infer_many(3, [Clue{1, 1}, Clue{2, 0},
                         Clue{4, 1}, Clue{5, 0}],
                     10n, Nil{}, [1, 2, 4, 5]))
