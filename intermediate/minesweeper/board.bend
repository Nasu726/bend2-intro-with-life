# 有限で回り込みのない4×4盤面の座標と内部の一マス。
# 完成盤面エンジンではない。証明すべき仕様はLAWS.bendにある。
import Base
import ./game.bend as Game

# 座標の補助関数：xは列、yは行。呼び出し側で0〜3を検査する。
def index(x: U32, y: U32) -> U32:
  (y * 4 + x : U32)

# 盤面モデルでは非公開の地雷情報を明示的に持つ。
# Cellには非公開情報があるため、推測不要ソルバーには渡さない。
type Cell is Data:
  Cell{mine: Bool, square: Game.Square}

def mine_of(c: Cell) -> Bool:
  match c:
    case Cell{mine, square}:
      mine

def visible_of(c: Cell) -> Game.Square:
  match c:
    case Cell{mine, square}:
      square

def toggle(c: Cell) -> Cell:
  match c:
    case Cell{mine, square}:
      Cell{mine, Game.toggle_flag(square)}

# 事前条件：クリック対象が安全であることを呼び出し側で確認済み。
# 地雷を開いた場合の敗北処理は後の盤面エンジンで扱う。
def reveal(c: Cell, clue: U32) -> Cell:
  match c:
    case Cell{mine, square}:
      Cell{mine, Game.reveal_safe(square, clue)}

def in_bounds(x: U32, y: U32) -> Bool:
  Bool.and(U32.is_lt(x, 4), U32.is_lt(y, 4))

# 有効な座標は0〜3。両端の座標を検査した後にだけ呼ぶ。
def no_more_than_one(+a: U32, +b: U32) -> Bool:
  Bool.or(U32.is_eq(a, b),
    Bool.or(U32.is_eq((a + 1 : U32), b),
            U32.is_eq(a, (b + 1 : U32))))

def neighbor(+x: U32, +y: U32, +u: U32, +v: U32) -> Bool:
  Bool.and(
    Bool.and(in_bounds(x, y), in_bounds(u, v)),
    Bool.and(
      Bool.and(no_more_than_one(x, u), no_more_than_one(y, v)),
      Bool.not(Bool.and(U32.is_eq(x, u), U32.is_eq(y, v)))))
