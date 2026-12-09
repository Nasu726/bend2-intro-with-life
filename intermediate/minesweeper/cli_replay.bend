# 決定的・非対話式の4×4ゲームのコマンドライン再生。
# IO.argsから操作を読む。c0は番号0の公開、f1は番号1の旗操作。
# rは最初の地雷配置へのリセット。対話入力のループではない。
# 公開盤面だけを表示し、真の地雷マスクは表示しない。
import Base
import ./game.bend as Game
import ./board4.bend as Board4
import ./session.bend as Session
import ./start.bend as Start

def mark(stage: Start.Stage, index: U32) -> Start.Stage:
  match stage:
    case Start.Fresh{mines}:
      Start.Fresh{mines}
    case Start.Active{session}:
      Start.Active{Session.mark(session, index)}

def click_number(stage: Start.Stage, value: Maybe<&2, U32>) -> Start.Stage:
  match value:
    case Some{index}:
      Start.click(stage, index)
    case None{}:
      stage

def flag_number(stage: Start.Stage, value: Maybe<&2, U32>) -> Start.Stage:
  match value:
    case Some{index}:
      mark(stage, index)
    case None{}:
      stage

def choose_flag(stage: Start.Stage, command: String, is_flag: Bool) -> Start.Stage:
  match is_flag:
    case True{}:
      flag_number(stage, U32.read(String.drop(command, 1n)))
    case False{}:
      stage

def choose_click(stage: Start.Stage, +command: String, is_click: Bool) -> Start.Stage:
  match is_click:
    case True{}:
      click_number(stage, U32.read(String.drop(command, 1n)))
    case False{}:
      choose_flag(stage, command, String.starts_with(command, "f"))

def choose_action(stage: Start.Stage, +command: String) -> Start.Stage:
  choose_click(stage, command, String.starts_with(command, "c"))

def reset_or_action(stage: Start.Stage, command: String, reset: Bool) -> Start.Stage:
  match reset:
    case True{}:
      Start.new(33)
    case False{}:
      choose_action(stage, command)

def action(stage: Start.Stage, +command: String) -> Start.Stage:
  reset_or_action(stage, command, String.eq(command, "r"))

# 構造的に縮むリストを第一引数に置く。Bendは再帰引数を
# 左から順に検査するため、その後の状態は変化してもよい。
def replay(commands: List<String>, stage: Start.Stage) -> Start.Stage:
  match commands:
    case Nil{}:
      stage
    case command <> rest:
      replay(rest, action(stage, command))

def cell_symbol(square: Game.Square) -> String:
  match square:
    case Game.Hidden{}:
      "."
    case Game.Flag{}:
      "F"
    case Game.Open{clue}:
      U32.show(clue)

def spacing_for(is_end: Bool) -> String:
  match is_end:
    case True{}:
      "\n"
    case False{}:
      " "

def spacing(column: U32) -> String:
  spacing_for(U32.is_eq(U32.mod((column + 1 : U32), 4), 0))

def show_cells(cells: List<Game.Square>, +column: U32) -> String:
  match cells:
    case Nil{}:
      ""
    case cell <> rest:
      cell_symbol(cell) ++ spacing(column) ++ show_cells(rest, (column + 1 : U32))

def phase_name(phase: Session.Phase) -> String:
  match phase:
    case Session.Playing{}:
      "Playing\n"
    case Session.Won{}:
      "Won\n"
    case Session.Lost{}:
      "Lost\n"

def show_session(session: Session.Session) -> String:
  match session:
    case Session.Session{board, phase}:
      match board:
        case Board4.State{mines, cells}:
          phase_name(phase) ++ show_cells(Array.to_list(Game.Square, cells), 0)

def show_board(stage: Start.Stage) -> String:
  match stage:
    case Start.Fresh{mines}:
      "Fresh: first click with c0..c15\n"
    case Start.Active{session}:
      show_session(session)

def without_program(args: List<String>) -> List<String>:
  match args:
    case Nil{}:
      Nil{}
    case first <> rest:
      rest

def main() -> IO(Unit):
  do IO<Unit>:
    args: List<String> <- IO.args()
    IO.print(show_board(replay(without_program(args), Start.new(33))))
