import Base

# 8×8の例。画素の範囲を確認した後、xを列、yを行として扱います。
def index(x: U32, y: U32) -> U32:
  (y * 8 + x : U32)

# 1マス32画素の8×8盤面で、画素座標をマスの番号へ変換します。
# 範囲外は別のマスを選ばず None を返します。

def cell_if_valid(x: U32, y: U32, valid: Bool) -> Maybe<&2, U32>:
  match valid:
    case False{}:
      None{}
    case True{}:
      Some{index(U32.div(x, 32), U32.div(y, 32))}

def pixel_to_cell(+x: U32, +y: U32) -> Maybe<&2, U32>:
  cell_if_valid(x, y, Bool.and(U32.is_lt(x, 256), U32.is_lt(y, 256)))

def cell_text(result: Maybe<&2, U32>) -> String:
  match result:
    case Some{cell}:
      "Some " ++ U32.show(cell)
    case None{}:
      "None"

def main() -> IO(Unit):
  do IO<Unit>:
    Unit <- IO.print(cell_text(pixel_to_cell(64, 32)))
    IO.print(cell_text(pixel_to_cell(256, 32)))
