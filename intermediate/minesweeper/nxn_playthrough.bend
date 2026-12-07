# 10×10固定盤面で二手を再生する（GUIではない）。
# 行番号5の地雷10個が上下の安全領域を分ける。
# 0番を開いて上側、99番を開いて下側を公開し、勝利する。
import Base
import ./nxn_mine_words.bend as Words
import ./nxn_full_game.bend as Game
import ./nxn_terminal.bend as Terminal
import ./nxn_step.bend as Step
import ./game.bend as Cell

def mine_wall(board: Words.MineWords) -> Words.MineWords:
  board = Words.set_checked(board, 50, True{})
  board = Words.set_checked(board, 51, True{})
  board = Words.set_checked(board, 52, True{})
  board = Words.set_checked(board, 53, True{})
  board = Words.set_checked(board, 54, True{})
  board = Words.set_checked(board, 55, True{})
  board = Words.set_checked(board, 56, True{})
  board = Words.set_checked(board, 57, True{})
  board = Words.set_checked(board, 58, True{})
  Words.set_checked(board, 59, True{})

# 有効なマスの公開状態をそのまま表示する。
def show_square(read: Array<Cell.Square> & Cell.Square) -> IO(Unit):
  (unused, square) = read
  match square:
    case Cell.Hidden{}:
      IO.print("Square: Hidden")
    case Cell.Flag{}:
      IO.print("Square: Flag")
    case Cell.Open{clue}:
      IO.print("Square: Open " ++ U32.show(clue))

def show_session(label: String, session: Step.Session, index: U32) -> IO(Unit):
  match session:
    case Step.Session{n, mines, cells, phase}:
      do IO<Unit>:
        Unit <- IO.print("Phase: " ++ label)
        show_square(Array.get(Cell.Square, cells, index))

def show_terminal(state: Terminal.State, index: U32) -> IO(Unit):
  match state:
    case Terminal.Playing{session}:
      show_session("Playing", session, index)
    case Terminal.Won{session}:
      show_session("Won", session, index)
    case Terminal.Lost{session}:
      show_session("Lost", session, index)

def show_game(game: Game.Game, index: U32) -> IO(Unit):
  match game:
    case Game.Fresh{board}:
      IO.print("Phase: Fresh")
    case Game.Active{state}:
      show_terminal(state, index)

def main() -> IO(Unit):
  game = Game.new(mine_wall(Words.new(10)))
  game = Game.click(game, 0)
  game = Game.click(game, 99)
  show_game(game, 99)
