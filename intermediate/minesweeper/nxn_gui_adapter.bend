# 初手生成エンジンに画素座標からの操作を渡す純粋関数。
# GUIの境界を単独で検査できる。描画や実機の検査ではない。
# Freshはn・地雷数・シードだけを保持する。座標の確認では地雷を生成しない。
import Base
import ./nxn_lazy_game.bend as Lazy

# 1マスは32×32画素。N=10なら盤面は320×320画素。
def index_if_valid(valid: Bool, n: U32, x: U32, y: U32) -> Maybe<&2, U32>:
  match valid:
    case True{}:
      Some{((U32.div(y, 32) * n + U32.div(x, 32)) : U32)}
    case False{}:
      None{}

def cell_at(+n: U32, +x: U32, +y: U32) -> Maybe<&2, U32>:
  index_if_valid(
    Bool.and(U32.is_lt(x, (n * 32 : U32)),
             U32.is_lt(y, (n * 32 : U32))), n, x, y)

# 65535は2〜100の盤面の有効添字0〜9999の範囲外。
def index_or_invalid(index: Maybe<&2, U32>) -> U32:
  match index:
    case Some{i}:
      i
    case None{}:
      65535

def pixel_index(n: U32, x: U32, y: U32) -> U32:
  index_or_invalid(cell_at(n, x, y))

# ボタン0は公開、1は旗。それ以外は状態を変えない。
def mouse_mode(left: Bool, right: Bool, game: Lazy.Game, index: U32) -> Lazy.Game:
  match left right:
    case True{} _:
      Lazy.click(game, index)
    case False{} True{}:
      Lazy.mark(game, index)
    case False{} False{}:
      game

def mouse_index(index: Maybe<&2, U32>, game: Lazy.Game, +button: U32) -> Lazy.Game:
  match index:
    case None{}:
      game
    case Some{i}:
      mouse_mode(U32.is_eq(button, 0), U32.is_eq(button, 1), game, i)

def pointer_n(game: Lazy.Game, n: U32, x: U32, y: U32, button: U32) -> Lazy.Game:
  mouse_index(cell_at(n, x, y), game, button)

def pointer(game: Lazy.Game, x: U32, y: U32, button: U32) -> Lazy.Game:
  pointer_n(game, 10, x, y, button)

def reset(n: U32, count: U32, seed: U32) -> Lazy.Game:
  Lazy.new(n, count, seed)

def reset_gui(seed: U32) -> Lazy.Game:
  reset(10, 10, seed)

def snapshot(game: Lazy.Game, index: U32) -> U32:
  Lazy.snapshot(game, index)

def main() -> U32:
  snapshot(pointer(reset_gui(20261029), 0, 0, 0), 0)
