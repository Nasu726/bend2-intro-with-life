# 任意の初手に対する構成的な推測不要N×N盤面の実例（N=10〜100）。
# 端の1行の右端を除くN-1マスに地雷を置く。
# 解けることが保証された盤面族であり、任意の地雷数の生成器ではない。
# 真の配置はゲームエンジンに留める。2手目の安全性は公開情報だけを使う
# 独立検査で確認する。配置を知っているだけでは推論にならない。
import Base
import ./nxn_geometry.bend as Geo
import ./nxn_mine_words.bend as Words
import ./nxn_full_game.bend as Full

type Construction is Type:
  Candidate{board: Words.MineWords, first: U32, last: U32}
  Unsupported{}

# 各段階で燃料が減少する。指定した端の行の
# 列0〜N-2にあるN-1マスだけに地雷を置く。
def fill(fuel: Nat, +n: U32, +row: U32, +column: U32,
         board: Words.MineWords) -> Words.MineWords:
  match fuel:
    case 0n:
      board
    case 1n+k:
      fill(k, n, row, (column + 1 : U32),
           Words.set_checked(board, (row*n + column : U32), True{}))

def border(+n: U32, +row: U32) -> Words.MineWords:
  fill(U32.to_nat((n - 1 : U32)), n, row, 0, Words.new(n))

# 初手から最も遠い側の端の行に地雷を配置する。
# N>=10なら初手からその端まで少なくとも4行離れる。
def choose(bottom: Bool, +n: U32, +first: U32) -> Construction:
  match bottom:
    case True{}:
      Candidate{border(n, (n - 1 : U32)), first, (n*n - 1 : U32)}
    case False{}:
      Candidate{border(n, 0), first, (n - 1 : U32)}

def accepted(valid: Bool, +n: U32, +first: U32) -> Construction:
  match valid:
    case True{}:
      choose(U32.is_lt(U32.div(first, n), U32.div(n, 2)), n, first)
    case False{}:
      Unsupported{}

def generate(+n: U32, +first: U32) -> Construction:
  accepted(Bool.and(U32.is_lt(9, n), Geo.valid_index(n, first)), n, first)

# 実演用：初手で0領域を公開した後、生成器が知っている最後の安全マスを開く。
# そのマスが公開情報から安全と分かることは、真の配置を知るこの関数ではなく、
# test_nxn_noguess_constructive.pyで独立に確認する。
def demonstration(candidate: Construction) -> U32:
  match candidate:
    case Candidate{board, first, +last}:
      Full.snapshot(Full.click(Full.click(Full.new(board), first), last), last)
    case Unsupported{}:
      400

def main() -> U32:
  demonstration(generate(10, 0))
