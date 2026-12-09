# 配置済み盤面の一マスエンジンを使うN×Nの終局制御（2〜100）。
# 0領域展開や初手安全の制御は含まない。
# エンジンが地雷配置を保持し、公開ソルバーはこのモジュールをimportしない。
import Base
import ./nxn_mine_words.bend as Words
import ./nxn_step.bend as Step
import ./nxn_victory.bend as Victory

type State is Type:
  Playing{session: Step.Session}
  Won{session: Step.Session}
  Lost{session: Step.Session}

def new(board: Words.MineWords) -> State:
  Playing{Step.new(board)}

# 低水準の敗北状態を変換するときもSession資源を保持する。
def from_step(session: Step.Session) -> State:
  match session:
    case Step.Session{n, mines, cells, phase}:
      match phase:
        case Step.Playing{}:
          Playing{Step.Session{n, mines, cells, Step.Playing{}}}
        case Step.Lost{}:
          Lost{Step.Session{n, mines, cells, Step.Lost{}}}

# 安全マスの公開で勝利する場合がある。地雷なら既にLostになっている。
# ゲーム内部状態だけを調べ、公開情報ソルバーでは使用しない。
def from_check(check: Victory.Check) -> State:
  match check:
    case Victory.Check{session, complete}:
      match complete:
        case True{}:
          Won{session}
        case False{}:
          from_step(session)

def click(state: State, +index: U32) -> State:
  match state:
    case Playing{session}:
      from_check(Victory.inspect(Step.click(session, index)))
    case Won{session}:
      Won{session}
    case Lost{session}:
      Lost{session}

# 旗では安全マスを公開できない。終局状態では以後の入力を無視する。
def mark(state: State, +index: U32) -> State:
  match state:
    case Playing{session}:
      from_step(Step.mark(session, index))
    case Won{session}:
      Won{session}
    case Lost{session}:
      Lost{session}

# 0xx=Playing、1xx=Won、2xx=Lost。xxはマスの公開状態の符号。
# 観察で状態を消費するため、検査用操作列の最後にだけ使う。
def snapshot(state: State, +index: U32) -> U32:
  match state:
    case Playing{session}:
      Step.snapshot(session, index)
    case Won{session}:
      (100 + Step.snapshot(session, index) : U32)
    case Lost{session}:
      Step.snapshot(session, index)

def main() -> U32:
  board = Words.set_checked(Words.new(2), 3, True{})
  game = click(click(click(new(board), 0), 1), 2)
  snapshot(game, 2)
