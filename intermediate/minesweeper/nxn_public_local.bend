# N×N盤面（2〜100）に対する公開情報だけの局所推論。
# 入力は確定済み地雷・安全マスの添字と公開数字だけ。
# プレイヤーの旗は確定地雷ではない。真の地雷配置を取り込まない。
# 単独数字だけでは不完全であり、N×N盤面の完全なソルバーではない。
import Base
import ./nxn_geometry.bend as Geo
import ./nxn_neighbors.bend as Neighbors

type Decision is Type:
  Inconsistent{}
  NoMove{}
  Safe{indices: List<U32>}
  Mines{indices: List<U32>}

type Scan is Type:
  Scan{known: U32, unknown_count: U32, unknown: List<U32>, conflict: Bool}

def contains(+items: List<&2, U32>, +target: U32) -> Bool:
  match items:
    case Nil{}:
      False{}
    case first <> rest:
      Bool.or(U32.is_eq(first, target), contains(rest, target))

# 後の資源を束縛するパターンを調べる前に、先の引数で場合分けする。
# Bend 2ではstateを分解してからmineで場合分けできない。
def add_mine(safe: Bool, state: Scan) -> Scan:
  match state:
    case Scan{known, unknown_count, unknown, conflict}:
      Scan{(known + 1 : U32), unknown_count, unknown, Bool.or(conflict, safe)}

def add_unknown(+index: U32, state: Scan) -> Scan:
  match state:
    case Scan{known, unknown_count, unknown, conflict}:
      Scan{known, (unknown_count + 1 : U32), index <> unknown, conflict}

def include_safe(+index: U32, safe: Bool, state: Scan) -> Scan:
  match safe:
    case True{}:
      state
    case False{}:
      add_unknown(index, state)

def include(+index: U32, mine: Bool, safe: Bool, state: Scan) -> Scan:
  match mine:
    case True{}:
      add_mine(safe, state)
    case False{}:
      include_safe(index, safe, state)

# 近傍は整列済み。残りのリストへの再帰で順序を維持する。
def scan(items: List<U32>, +mines: List<&2, U32>, +safe: List<&2, U32>) -> Scan:
  match items:
    case Nil{}:
      Scan{0, 0, Nil{}, False{}}
    # indexは複数の独立した判定で使用するため複製可能にする。
    case +index <> rest:
      include(index, contains(mines, index), contains(safe, index),
              scan(rest, mines, safe))

def all_mines(equal: Bool, unknown: List<U32>) -> Decision:
  match equal:
    case True{}:
      Mines{unknown}
    case False{}:
      NoMove{}

def all_safe(zero: Bool, +remaining: U32, +count: U32, unknown: List<U32>) -> Decision:
  match zero:
    case True{}:
      Safe{unknown}
    case False{}:
      all_mines(U32.is_eq(remaining, count), unknown)

def nonempty(empty: Bool, +remaining: U32, +count: U32, unknown: List<U32>) -> Decision:
  match empty:
    case True{}:
      NoMove{}
    case False{}:
      all_safe(U32.is_eq(remaining, 0), remaining, count, unknown)

def checked(invalid: Bool, +remaining: U32, +count: U32, unknown: List<U32>) -> Decision:
  match invalid:
    case True{}:
      Inconsistent{}
    case False{}:
      nonempty(U32.is_eq(count, 0), remaining, count, unknown)

def from_scan(+clue: U32, state: Scan) -> Decision:
  match state:
    # 両方の個数を整合性検査と確定条件の判定に使う。
    # ここではアフィンなパターン束縛を複製可能と指定する。
    case Scan{+known, +unknown_count, unknown, conflict}:
      +remaining = (clue - known : U32)
      checked(Bool.or(conflict, Bool.or(U32.is_lt(clue, known),
              U32.is_lt(unknown_count, remaining))),
              remaining, unknown_count, unknown)

def valid_input(valid: Bool, +n: U32, +index: U32, +clue: U32,
                +mines: List<&2, U32>, +safe: List<&2, U32>) -> Decision:
  match valid:
    case False{}:
      Inconsistent{}
    case True{}:
      from_scan(clue, scan(Neighbors.neighbors(n, index), mines, safe))

# 呼び出し側は地雷リストの各マスを確定させる必要があり、旗で代用してはならない。
# この数字の近傍外の添字は無視する。
# 近傍内で安全集合と地雷集合が重なる場合や不可能な数字は拒否する。
def infer(+n: U32, +index: U32, +clue: U32,
          +known_mines: List<&2, U32>, +known_safe: List<&2, U32>) -> Decision:
  valid_input(Bool.and(Geo.valid_index(n, index),
              Bool.and(U32.is_lt(clue, 9),
                       Bool.not(contains(known_mines, index)))),
              n, index, clue, known_mines, known_safe)

def tag(decision: Decision) -> U32:
  match decision:
    case Inconsistent{}:
      4
    case NoMove{}:
      3
    case Safe{indices}:
      1
    case Mines{indices}:
      2

# (1,0)が地雷と確定し、(0,0)の数字が1なら、残り2個の近傍は安全。
def main() -> U32:
  tag(infer(3, 0, 1, [1], Nil{}))
