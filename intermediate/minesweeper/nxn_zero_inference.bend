# 公開された数字0を1個使うN×N盤面の公開情報推論（N=2〜100）。
# 呼び出し側は実際に表示された数字を渡し、真の地雷配置は渡さない。
# 健全な局所規則であり、一般の制約ソルバーや盤面生成器ではない。
import Base
import ./nxn_geometry.bend as Geo
import ./nxn_neighbors.bend as Neighbors

def contains(items: List<&2, U32>, +target: U32) -> Bool:
  match items:
    case Nil{}:
      False{}
    case value <> rest:
      Bool.or(U32.is_eq(value, target), contains(rest, target))

def keep(eligible: Bool, +index: U32, rest: List<U32>) -> List<U32>:
  match eligible:
    case True{}:
      index <> rest
    case False{}:
      rest

# 近傍リストの昇順を保ち、公開済み・旗付きのマスは除外する。
def candidates(items: List<U32>, +opened: List<&2, U32>,
               +flags: List<&2, U32>) -> List<U32>:
  match items:
    case Nil{}:
      Nil{}
    # indexは複数の独立した判定で使うため複製可能にする。
    case +index <> tail:
      eligible = Bool.and(
        Bool.not(contains(opened, index)),
        Bool.not(contains(flags, index)))
      keep(eligible, index, candidates(tail, opened, flags))

def if_zero(ok: Bool, +n: U32, +index: U32,
            opened: List<&2, U32>, flags: List<&2, U32>) -> List<U32>:
  match ok:
    case True{}:
      candidates(Neighbors.neighbors(n, index), opened, flags)
    case False{}:
      Nil{}

# openedには公開済みのマス番号が入る。旗を本物の地雷とは仮定しない。
# 有効な公開数字0の場合だけ安全候補を返し、それ以外の数字では返さない。
# 入力は実際のゲームと整合する公開情報であることを仮定する。
def safe_from_clue(+n: U32, +index: U32, +clue: U32,
                   +opened: List<&2, U32>, flags: List<&2, U32>) -> List<U32>:
  valid = Bool.and(U32.is_eq(clue, 0),
    Bool.and(Geo.valid_index(n, index), contains(opened, index)))
  if_zero(valid, n, index, opened, flags)

def main() -> U32:
  Neighbors.count(safe_from_clue(10, 0, 0, [0], Nil{}))
