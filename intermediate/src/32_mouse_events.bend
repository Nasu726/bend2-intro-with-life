import Base

# 8×8の例。画素の範囲を確認した後、xを列、yを行として扱います。
def index(x: U32, y: U32) -> U32:
  (y * 8 + x : U32)

# 23_cell_hit_test.bendと同じ座標変換をこのファイル内に定義します。
def cell_if_valid(valid: Bool, x: U32, y: U32) -> Maybe<&2, U32>:
  match valid:
    case True{}:
      Some{index(U32.div(x, 32), U32.div(y, 32))}
    case False{}:
      None{}

def pixel_to_cell(+x: U32, +y: U32) -> Maybe<&2, U32>:
  cell_if_valid(Bool.and(U32.is_lt(x, 256), U32.is_lt(y, 256)), x, y)

# マウスの押下を8×8盤面の番号に変換します。
# 左右ボタンの区別はゲームをGUIに接続する章で扱います。
def cell_on_press(down: Bool, x: U32, y: U32) -> Maybe<&2, U32>:
  match down:
    case True{}:
      pixel_to_cell(x, y)
    case False{}:
      None{}

def event_cell(event: Event) -> Maybe<&2, U32>:
  match event:
    case Mouse{x, y, button, down}:
      cell_on_press(down, x, y)
    case _:
      None{}

def cell_text(result: Maybe<&2, U32>) -> String:
  match result:
    case Some{cell}:
      "Some " ++ U32.show(cell)
    case None{}:
      "None"

def main() -> IO(Unit):
  do IO<Unit>:
    Unit <- IO.print(cell_text(event_cell(Mouse{64, 32, 0, True{}})))
    IO.print(cell_text(event_cell(Mouse{256, 0, 0, True{}})))
