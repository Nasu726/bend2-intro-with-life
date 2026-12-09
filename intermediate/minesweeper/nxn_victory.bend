# 配置済みN×N盤面の範囲付き勝利判定。
# 安全マスが少なくとも一つあり、そのすべてがOpenの場合だけ真。
# 地雷の旗は任意だが、安全マスの旗は勝利を妨げる。
# StepのPlaying/Lost状態を変更せず、0領域展開も実装しない。
import Base
import ./game.bend as Game
import ./nxn_mine_words.bend as Words
import ./nxn_step.bend as Step

type Scan is Type:
  Scan{board: Words.MineWords, cells: Array<Game.Square>, correct: Bool, saw_safe: Bool}

type Check is Type:
  Check{session: Step.Session, complete: Bool}

def square_ok(square: Game.Square, mined: Bool) -> Bool:
  match square:
    case Game.Hidden{}:
      mined
    case Game.Flag{}:
      mined
    case Game.Open{clue}:
      Bool.not(mined)

# Bend 2では計算式ではなく関数の引数で組を分解する。
# これによりArrayと地雷の語も受け渡しながら使える。
def from_cell(board: Words.MineWords, +mined: Bool, correct: Bool,
              saw_safe: Bool, read: Array<Game.Square> & Game.Square) -> Scan:
  (cells, square) = read
  Scan{board, cells,
       Bool.and(correct, square_ok(square, mined)),
       Bool.or(saw_safe, Bool.not(mined))}

def from_mine(+index: U32, cells: Array<Game.Square>, correct: Bool,
              saw_safe: Bool, pair: Words.MineWords & Bool) -> Scan:
  (board, mined) = pair
  from_cell(board, mined, correct, saw_safe,
            Array.get(Game.Square, cells, index))

def visit(+index: U32, board: Words.MineWords, cells: Array<Game.Square>,
          correct: Bool, saw_safe: Bool) -> Scan:
  from_mine(index, cells, correct, saw_safe, Words.has(board, index))

# 唯一の再帰関数はNatの燃料を減らし、最大n*nマスを走査する。
# 計算されたScan値は引数として渡す。
def scan(fuel: Nat, +index: U32, state: Scan) -> Scan:
  match fuel:
    case 0n:
      state
    case 1n+k:
      match state:
        case Scan{board, cells, correct, saw_safe}:
          match correct:
            case False{}:
              Scan{board, cells, False{}, saw_safe}
            case True{}:
              scan(k, (index + 1 : U32),
                   visit(index, board, cells, True{}, saw_safe))

def finish(+n: U32, state: Scan) -> Check:
  match state:
    case Scan{board, cells, correct, saw_safe}:
      Check{Step.Session{n, board, cells, Step.Playing{}},
            Bool.and(correct, saw_safe)}

# 資源に似たSessionを保持する。LostのSessionは勝利できない。
def inspect(session: Step.Session) -> Check:
  match session:
    case Step.Session{+n, mines, cells, phase}:
      match phase:
        case Step.Lost{}:
          Check{Step.Session{n, mines, cells, Step.Lost{}}, False{}}
        case Step.Playing{}:
          finish(n, scan(U32.to_nat((n * n : U32)), 0,
                         Scan{mines, cells, True{}, False{}}))

def verdict(check: Check) -> U32:
  match check:
    case Check{session, complete}:
      match complete:
        case True{}:
          1
        case False{}:
          0

def main() -> U32:
  board = Words.set_checked(Words.new(2), 3, True{})
  game = Step.click(Step.click(Step.click(Step.new(board), 0), 1), 2)
  verdict(inspect(game))
