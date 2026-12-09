# 公開済みマスの添字だけから、ある数字の未知の隣接マスを求める。
# 真の地雷配置と未検証の旗は入力に含めない。
# 公開済みリストは重複なし・範囲内・整列済みであり、数字の位置自体も
# 公開済みであること。N×Nの座標モジュールで2〜100のNを検査する。
import Base
import ./nxn_neighbors.bend as Neighbors
import ./nxn_public_subset.bend as Sets

def keep_hidden(visible: Bool, +index: U32, rest: List<U32>) -> List<U32>:
  match visible:
    case True{}:
      rest
    case False{}:
      index <> rest

def remove_revealed(items: List<U32>, +revealed: List<&2, U32>) -> List<U32>:
  match items:
    case Nil{}:
      Nil{}
    case +index <> rest:
      keep_hidden(Sets.contains(revealed, index), index,
                  remove_revealed(rest, revealed))

def if_revealed(yes: Bool, +n: U32, +index: U32,
                +revealed: List<&2, U32>) -> List<U32>:
  match yes:
    case False{}:
      Nil{}
    case True{}:
      remove_revealed(Neighbors.neighbors(n, index), revealed)

# 未公開の数字の添字や無効な盤面添字にはNilを返す（推論の根拠にはならない）。
# 公開数字に対しては未知の隣接マスの整列済みリストを返す。
# 全隣接マスが公開済みの場合にも空リストとなり得る。
def unknown_neighbors(+n: U32, +index: U32,
                      +revealed: List<&2, U32>) -> List<U32>:
  if_revealed(Sets.contains(revealed, index), n, index, revealed)

# 3×3盤面：公開済みマスは0、2、7番。7番の数字に隣接する未知マスは
# 3、4、5、6、8番の5マス。
def main() -> U32:
  Neighbors.count(unknown_neighbors(3, 7, [0, 2, 7]))
