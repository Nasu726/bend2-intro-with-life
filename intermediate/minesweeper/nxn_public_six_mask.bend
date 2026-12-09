# 公開数字の未知近傍を最大6ビットのマスクへ変換する。
# 対象集合の位置0〜5を、相異なる整列済みの6個のマス番号へ対応させる。
# 呼び出し側は公開情報だけからこの対象集合を構成する。
# 真の地雷マスク、未公開の数字、未検証の旗は入力に含めない。
import Base
import ./nxn_public_neighbors.bend as Public
import ./nxn_public_subset.bend as Sets
import ./nxn_geometry.bend as Geo

type Mask is Type:
  Invalid{}
  Valid{bits: U32}

type Encoded is Data:
  Encoded{bits: U32, valid: Bool}

# 集合にないマスは0へ写す。encodeでは無視せずに拒否する。
# Bendの制約に従い、場合分け対象のBoolはこの補助関数の引数にする。
def choose_bit(found: Bool, +power: U32, +otherwise: U32) -> U32:
  match found:
    case True{}:
      power
    case False{}:
      otherwise

def bit_of(+target: U32, universe: List<&2, U32>, +power: U32) -> U32:
  match universe:
    case Nil{}:
      0
    case cell <> rest:
      choose_bit(U32.is_eq(cell, target), power,
                 bit_of(target, rest, (power * 2 : U32)))

# 計算した残りのリストを関数の引数に渡してから場合分けする。
def encoded_with_bit(+bit: U32, tail: Encoded) -> Encoded:
  match tail:
    case Encoded{bits, valid}:
      Encoded{U32.or(bit, bits),
              Bool.and(valid, Bool.not(U32.is_eq(bit, 0)))}

# 各未知近傍を一度ずつ消費する。検索に対象集合を再利用する。
def encode(items: List<U32>, +universe: List<&2, U32>) -> Encoded:
  match items:
    case Nil{}:
      Encoded{0, True{}}
    case +index <> rest:
      +bit = bit_of(index, universe, 1)
      encoded_with_bit(bit, encode(rest, universe))

# 重複・公開済み・範囲外のマスを含む非正規な対象集合は拒否する。
def ordered_hidden(+n: U32, cells: List<&2, U32>,
                   +revealed: List<&2, U32>,
                   +previous: U32, +first: Bool) -> Bool:
  match cells:
    case Nil{}:
      True{}
    case +cell <> rest:
      +good = Bool.and(Geo.valid_index(n, cell),
                       Bool.not(Sets.contains(revealed, cell)))
      +ascending = Bool.or(first, U32.is_lt(previous, cell))
      Bool.and(good, Bool.and(ascending,
        ordered_hidden(n, rest, revealed, cell, False{})))

def finish_if(valid: Bool, +bits: U32) -> Mask:
  match valid:
    case True{}:
      Valid{bits}
    case False{}:
      Invalid{}

def finish(ok: Bool, encoded: Encoded) -> Mask:
  match encoded:
    case Encoded{bits, valid}:
      finish_if(Bool.and(ok, valid), bits)

# 事前条件：revealedは整列済み・重複なし・範囲内のリスト。
# 数字は公開済みで、未知近傍はすべて対象集合に含まれる必要がある。
# 対象集合はちょうど6マス必要（5マスを0で埋めてはいけない）。
# 無効な入力と正当な空マスクは異なる結果として扱う。
def mask_for(+n: U32, +clue: U32,
             +revealed: List<&2, U32>,
             +universe: List<&2, U32>) -> Mask:
  +ok = Bool.and(U32.is_eq(Sets.size(universe), 6),
          Bool.and(Geo.valid_index(n, clue),
            Bool.and(Sets.contains(revealed, clue),
              ordered_hidden(n, universe, revealed, 0, True{}))))
  finish(ok, encode(Public.unknown_neighbors(n, clue, revealed), universe))

def tag(mask: Mask) -> U32:
  match mask:
    case Invalid{}:
      64
    case Valid{bits}:
      bits

# 3×3盤面で0、2、7番の数字が公開済み。
# 未知集合(1,3,4,5,6,8)に対し、0番の未知近傍は1、3、4番。
def main() -> U32:
  tag(mask_for(3, 0, [0, 2, 7], [1, 3, 4, 5, 6, 8]))
