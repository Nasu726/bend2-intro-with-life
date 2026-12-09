# 3個の公開数字のマスクを、Bendで実装した6変数の有界ソルバーへ接続する。
# 真の地雷配置や未検証の旗をこのモジュールに渡さない。
# 呼び出し側は相異なる整列済みの6個の未公開マスと、整列済み・
# 重複なし・範囲内の公開マスのリストを渡す。すべての数字は公開済みであること。
# use_total=Trueが健全なのは、6マスが残りの未公開マスのすべてである場合だけ。
import Base
import ./nxn_public_six_mask.bend as Six
import ./nxn_public_three_small.bend as Three
import ./nxn_public_subset.bend as Sets

# タグ付きマスクは一度ずつ消費する。無効なマスクを0に変換してはならない。
def with_third(+a: U32, +b: U32, third: Six.Mask,
               +ra: U32, +rb: U32, +rc: U32,
               +total: U32, +use_total: Bool) -> Three.Decision:
  match third:
    case Six.Invalid{}:
      Three.Inconsistent{}
    case Six.Valid{bits}:
      Three.infer(a, b, bits, ra, rb, rc, total, use_total)

def with_second(+a: U32, second: Six.Mask, third: Six.Mask,
                +ra: U32, +rb: U32, +rc: U32,
                +total: U32, +use_total: Bool) -> Three.Decision:
  match second:
    case Six.Invalid{}:
      Three.Inconsistent{}
    case Six.Valid{bits}:
      with_third(a, bits, third, ra, rb, rc, total, use_total)

def with_first(first: Six.Mask, second: Six.Mask, third: Six.Mask,
               +ra: U32, +rb: U32, +rc: U32,
               +total: U32, +use_total: Bool) -> Three.Decision:
  match first:
    case Six.Invalid{}:
      Three.Inconsistent{}
    case Six.Valid{bits}:
      with_second(bits, second, third, ra, rb, rc, total, use_total)

# 局所的な真部分集合に盤面全体の地雷数を課してはならない。
# この非対応の要求と、実際の安全確定結果を区別する。
def with_total_guard(ok: Bool, first: Six.Mask, second: Six.Mask,
                     third: Six.Mask, +r0: U32, +r1: U32, +r2: U32,
                     +total: U32, +use_total: Bool) -> Three.Decision:
  match ok:
    case False{}:
      Three.Inconsistent{}
    case True{}:
      with_first(first, second, third, r0, r1, r2, total, use_total)

# 3個の数値は公開情報から得た残り地雷数。別途確定した
# 地雷があれば、未公開マスの対象集合を構成する前に差し引く。
# 局所6マスの境界領域から、根拠のない盤面全体の地雷数を推定しない。
def from_public(+n: U32, +c0: U32, +c1: U32, +c2: U32,
                +r0: U32, +r1: U32, +r2: U32,
                +revealed: List<&2, U32>, +universe: List<&2, U32>,
                +total: U32, +use_total: Bool) -> Three.Decision:
  first = Six.mask_for(n, c0, revealed, universe)
  second = Six.mask_for(n, c1, revealed, universe)
  third = Six.mask_for(n, c2, revealed, universe)
  +total_ok = Bool.or(Bool.not(use_total),
                      U32.is_eq((n * n - Sets.size(revealed) : U32), 6))
  with_total_guard(total_ok, first, second, third,
                   r0, r1, r2, total, use_total)

# ビットの位置を元のマス番号に戻して表示する。
def include_text(yes: Bool, cell: U32, rest: String) -> String:
  match yes:
    case True{}:
      " " ++ U32.show(cell) ++ rest
    case False{}:
      rest

def mask_text(cells: List<&2, U32>, +bits: U32) -> String:
  match cells:
    case Nil{}:
      ""
    case cell <> rest:
      include_text(U32.is_eq(U32.mod(bits, 2), 1), cell,
                   mask_text(rest, U32.div(bits, 2)))

def show(result: Three.Decision, +universe: List<&2, U32>) -> IO(Unit):
  match result:
    case Three.Inconsistent{}:
      IO.print("Inconsistent")
    case Three.Forced{safe, mines, models}:
      do IO<Unit>:
        Unit <- IO.print("Models: " ++ U32.show(models))
        Unit <- IO.print("Safe:" ++ mask_text(universe, safe))
        IO.print("Mines:" ++ mask_text(universe, mines))

def main() -> IO(Unit):
  +universe = {[1, 3, 4, 5, 6, 8] : List<&2, U32>}
  show(from_public(3, 0, 2, 7, 1, 1, 1,
                   [0, 2, 7], universe, 2, True{}), universe)
