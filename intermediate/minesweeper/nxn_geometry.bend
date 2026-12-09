# 可変サイズゲームの有限で回り込みのないN×N座標。
# 有効な盤面サイズは2〜100。xは列、yは行。
# 座標処理だけを扱い、可変サイズの完成ゲームではない。
import Base

def valid_size(+n: U32) -> Bool:
  Bool.and(U32.is_lt(1, n), U32.is_lt(n, 101))

def in_bounds(+n: U32, +x: U32, +y: U32) -> Bool:
  Bool.and(valid_size(n), Bool.and(U32.is_lt(x, n), U32.is_lt(y, n)))

# 事前条件：in_bounds(n,x,y)。未検査の入力にはchecked_indexを使う。
def index(+n: U32, +x: U32, +y: U32) -> U32:
  (y * n + x : U32)

def index_if_valid(valid: Bool, n: U32, x: U32, y: U32) -> Maybe<&2, U32>:
  match valid:
    case True{}:
      Some{index(n, x, y)}
    case False{}:
      None{}

def checked_index(+n: U32, +x: U32, +y: U32) -> Maybe<&2, U32>:
  index_if_valid(in_bounds(n, x, y), n, x, y)

# Array.getは無効な添字を回り込ませる。10×10盤面で
# 128要素のArrayを使うとき100〜127は余分な領域でありマスではない。
def valid_index(+n: U32, +i: U32) -> Bool:
  Bool.and(valid_size(n), U32.is_lt(i, (n * n : U32)))

# 隣接または同じ位置を判定する。符号なし減算は使わない。
# 両座標を検査するneighborからだけ呼ぶ。
def close(+a: U32, +b: U32) -> Bool:
  Bool.or(U32.is_eq(a, b),
    Bool.or(U32.is_eq((a + 1 : U32), b),
            U32.is_eq(a, (b + 1 : U32))))

def neighbor(+n: U32, +x: U32, +y: U32, +u: U32, +v: U32) -> Bool:
  Bool.and(
    Bool.and(in_bounds(n, x, y), in_bounds(n, u, v)),
    Bool.and(
      Bool.and(close(x, u), close(y, v)),
      Bool.not(Bool.and(U32.is_eq(x, u), U32.is_eq(y, v)))))

def main() -> U32:
  index(10, 5, 5)
