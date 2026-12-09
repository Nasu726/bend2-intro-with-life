# 初手安全かつ終局状態付きのN×Nゲーム（2〜100）。
# 0領域展開は未実装。各クリックで高々一マスを開く。
# 地雷配置はエンジン内に保ち、公開情報ソルバーには渡さない。
import Base
import ./nxn_mine_words.bend as Words
import ./nxn_relocate.bend as Relocate
import ./nxn_terminal.bend as Terminal

type Game is Type:
  Fresh{board: Words.MineWords}
  Active{state: Terminal.State}

def new(board: Words.MineWords) -> Game:
  Fresh{board}

# 無効な初手や全マスが地雷の盤面では地雷移動が拒否される。
# それ以外では初手も以後のクリックと同じ終局制御で評価する。
# そのため安全マスが一つだけの盤面は初手で勝利できる。
def after_relocation(result: Relocate.Relocation, +index: U32) -> Game:
  match result:
    case Relocate.FirstClickRejected{board}:
      Fresh{board}
    case Relocate.FirstClickSafe{board}:
      Active{Terminal.click(Terminal.new(board), index)}

def click(game: Game, +index: U32) -> Game:
  match game:
    case Fresh{board}:
      after_relocation(Relocate.relocate(board, index), index)
    case Active{state}:
      Active{Terminal.click(state, index)}

# 初手前の旗は無視する。開始後は終局状態で
# 以後の旗操作とクリックをすべて拒否する。
def mark(game: Game, +index: U32) -> Game:
  match game:
    case Fresh{board}:
      Fresh{board}
    case Active{state}:
      Active{Terminal.mark(state, index)}

# 300=Fresh、0xx=Playing、1xx=Won、2xx=Lost。
# 末尾2桁はマス状態の符号で、99は無効な観察添字を表す。
# ゲームを消費する、有限検査専用の観察関数。
def snapshot(game: Game, +index: U32) -> U32:
  match game:
    case Fresh{board}:
      300
    case Active{state}:
      Terminal.snapshot(state, index)

def main() -> U32:
  board = Words.set_checked(Words.new(2), 3, True{})
  game = click(click(click(new(board), 0), 1), 2)
  snapshot(game, 2)
