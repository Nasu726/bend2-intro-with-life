# N×N盤面の初手の地雷移動（2〜100）。
# 盤面だけを扱う基本処理で、Fresh/Activeのゲーム制御全体ではない。
# 返した地雷位置を公開情報ソルバーに渡さない。
import Base
import ./nxn_geometry.bend as Geo
import ./nxn_mine_words.bend as Words

type Relocation is Type:
  FirstClickSafe{board: Words.MineWords}
  FirstClickRejected{board: Words.MineWords}

# 論理的な盤面のマスだけを添字の昇順で走査する。
# すべてが地雷でもNatの燃料により停止する。
def first_free(fuel: Nat, +pos: U32, pair: Words.MineWords & Bool) -> Words.MineWords & Maybe<&2, U32>:
  match fuel:
    case 0n:
      (board, mined) = pair
      match mined:
        case False{}:
          (board, Some{pos})
        case True{}:
          (board, None{})
    case 1n+k:
      (board, mined) = pair
      match mined:
        case False{}:
          (board, Some{pos})
        case True{}:
          first_free(k, (pos + 1 : U32), Words.has(board, (pos + 1 : U32)))

def finish_move(+clicked: U32, pair: Words.MineWords & Maybe<&2, U32>) -> Relocation:
  (board, destination) = pair
  match destination:
    case None{}:
      FirstClickRejected{board}
    case Some{index}:
      cleared = Words.set_checked(board, clicked, False{})
      FirstClickSafe{Words.set_checked(cleared, index, True{})}

def if_mined(mined: Bool, board: Words.MineWords, +n: U32, +clicked: U32) -> Relocation:
  match mined:
    case False{}:
      FirstClickSafe{board}
    case True{}:
      finish_move(clicked, first_free(U32.to_nat((n * n - 1 : U32)), 0, Words.has(board, 0)))

def from_probe(+n: U32, +clicked: U32, pair: Words.MineWords & Bool) -> Relocation:
  (board, mined) = pair
  if_mined(mined, board, n, clicked)

def if_valid(valid: Bool, board: Words.MineWords, +n: U32, +clicked: U32) -> Relocation:
  match valid:
    case False{}:
      FirstClickRejected{board}
    case True{}:
      from_probe(n, clicked, Words.has(board, clicked))

# Arrayの余分な領域を含む無効な論理添字は拒否する。
# 未検査のNに対しては検査付きWords.new_checkedの結果を使う。
def relocate(board: Words.MineWords, +clicked: U32) -> Relocation:
  match board:
    case Words.MineWords{+n, words}:
      if_valid(Geo.valid_index(n, clicked), Words.MineWords{n, words}, n, clicked)

# 有限の差分検査用の観察：0/1はReady、2/3はRejected。
def bit_code(pair: Words.MineWords & Bool) -> U32:
  (board, present) = pair
  match present:
    case True{}:
      1
    case False{}:
      0

def inspect(result: Relocation, +probe: U32) -> U32:
  match result:
    case FirstClickSafe{board}:
      bit_code(Words.has(board, probe))
    case FirstClickRejected{board}:
      (2 + bit_code(Words.has(board, probe)) : U32)

def main() -> U32:
  inspect(relocate(Words.set_checked(Words.new(10), 0, True{}), 0), 1)
