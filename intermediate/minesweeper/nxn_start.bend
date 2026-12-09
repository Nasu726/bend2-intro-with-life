# N×NのFreshから配置済み盤面への初手制御（2〜100）。
# 一マスのみを開く。0領域展開・勝利判定・GUI・推測不要ソルバーは含まない。
# 地雷配置はこの制御とゲームエンジン内に保持する。
import Base
import ./nxn_mine_words.bend as Words
import ./nxn_relocate.bend as Relocate
import ./nxn_step.bend as Step

type Stage is Type:
  Fresh{board: Words.MineWords}
  Active{session: Step.Session}

def new(board: Words.MineWords) -> Stage:
  Fresh{board}

# 拒否された初手では開始の機会を消費しない。
# 地雷移動が成功した後、配置済み盤面で一度だけクリックする。
def after_relocation(result: Relocate.Relocation, +index: U32) -> Stage:
  match result:
    case Relocate.FirstClickRejected{board}:
      Fresh{board}
    case Relocate.FirstClickSafe{board}:
      Active{Step.click(Step.new(board), index)}

def click(stage: Stage, +index: U32) -> Stage:
  match stage:
    case Fresh{board}:
      after_relocation(Relocate.relocate(board, index), index)
    case Active{session}:
      Active{Step.click(session, index)}

# 最初の左クリックで開始する。開始前の旗は保持しない。
def mark(stage: Stage, +index: U32) -> Stage:
  match stage:
    case Fresh{board}:
      Fresh{board}
    case Active{session}:
      Active{Step.mark(session, index)}

# 有限検査用の観察関数であり公開情報ソルバーの入口ではない。
# 300=Fresh、0xx=Playing、2xx=Lost。xxはStepの公開状態の符号。
def snapshot(stage: Stage, +index: U32) -> U32:
  match stage:
    case Fresh{board}:
      300
    case Active{session}:
      Step.snapshot(session, index)

def main() -> U32:
  snapshot(click(new(Words.set_checked(Words.new(10), 0, True{})), 0), 0)
