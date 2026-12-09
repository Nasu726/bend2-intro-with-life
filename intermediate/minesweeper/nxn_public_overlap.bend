# 公開数字2個の制約に対するN×N盤面の領域別地雷数の厳密な上下界。
# AとBは公開数字の未知近傍の添字を重複なく整列した集合。
# ra/rbは確定地雷を差し引いた残り地雷数であり、旗は根拠にしない。
# この純粋な推論処理に真の地雷配置は渡さない。
import Base
import ./nxn_public_subset.bend as Subset

type Decision is Type:
  Inconsistent{}
  Deduced{safe: List<U32>, mines: List<U32>}

type Scan is Type:
  Scan{safe: List<U32>, mines: List<U32>}

def plus_if(yes: Bool, rest: U32) -> U32:
  match yes:
    case True{}:
      (1 + rest : U32)
    case False{}:
      rest

def intersection_size(items: List<&2, U32>, +other: List<&2, U32>) -> U32:
  match items:
    case Nil{}:
      0
    case value <> rest:
      plus_if(Subset.contains(other, value), intersection_size(rest, other))

# 計算結果や局所変数でなく、関数の引数をmatchの対象にする。
# Bend 2.0.39では別の補助関数の引数に渡す必要がある。
def minimum_if(less: Bool, +a: U32, +b: U32) -> U32:
  match less:
    case True{}:
      a
    case False{}:
      b

def minimum(+a: U32, +b: U32) -> U32:
  minimum_if(U32.is_lt(a, b), a, b)

def maximum_if(less: Bool, +a: U32, +b: U32) -> U32:
  match less:
    case True{}:
      b
    case False{}:
      a

def maximum(+a: U32, +b: U32) -> U32:
  maximum_if(U32.is_lt(a, b), a, b)

def nonnegative_difference_if(less: Bool, +a: U32, +b: U32) -> U32:
  match less:
    case True{}:
      0
    case False{}:
      (a - b : U32)

def nonnegative_difference(+a: U32, +b: U32) -> U32:
  nonnegative_difference_if(U32.is_lt(a, b), a, b)

def add_safe(+index: U32, state: Scan) -> Scan:
  match state:
    case Scan{safe, mines}:
      Scan{index <> safe, mines}

def add_mine(+index: U32, state: Scan) -> Scan:
  match state:
    case Scan{safe, mines}:
      Scan{safe, index <> mines}

# 領域内の地雷数の上限が0なら、その領域の全マスは安全。
# 下限が領域のマス数と一致すれば、全マスが地雷。
def classify_mine(yes: Bool, +index: U32, state: Scan) -> Scan:
  match yes:
    case True{}:
      add_mine(index, state)
    case False{}:
      state

def classify_safe(yes: Bool, +index: U32, +minimum_mines: U32,
                  +count: U32, state: Scan) -> Scan:
  match yes:
    case True{}:
      add_safe(index, state)
    case False{}:
      classify_mine(U32.is_eq(minimum_mines, count), index, state)

def classify(+index: U32, +minimum_mines: U32, +maximum_mines: U32,
             +count: U32, state: Scan) -> Scan:
  classify_safe(U32.is_eq(maximum_mines, 0), index,
                minimum_mines, count, state)

# Bだけに属するマスを先に処理し、次にAを処理する。出力順はA、Bだけの順。
def scan_b_if(belongs_to_a: Bool, +index: U32,
              +y_min: U32, +y_max: U32, +y_count: U32,
              state: Scan) -> Scan:
  match belongs_to_a:
    case True{}:
      state
    case False{}:
      classify(index, y_min, y_max, y_count, state)

def scan_b(items: List<&2, U32>, +a: List<&2, U32>,
           +y_min: U32, +y_max: U32, +y_count: U32, state: Scan) -> Scan:
  match items:
    case Nil{}:
      state
    case +index <> rest:
      scan_b_if(Subset.contains(a, index), index,
                y_min, y_max, y_count,
                scan_b(rest, a, y_min, y_max, y_count, state))

def scan_a_if(belongs_to_b: Bool, +index: U32,
              +x_min: U32, +x_max: U32, +x_count: U32,
              +i_min: U32, +i_max: U32, +i_count: U32,
              state: Scan) -> Scan:
  match belongs_to_b:
    case True{}:
      classify(index, i_min, i_max, i_count, state)
    case False{}:
      classify(index, x_min, x_max, x_count, state)

def scan_a(items: List<&2, U32>, +b: List<&2, U32>,
           +x_min: U32, +x_max: U32, +x_count: U32,
           +i_min: U32, +i_max: U32, +i_count: U32, state: Scan) -> Scan:
  match items:
    case Nil{}:
      state
    case +index <> rest:
      scan_a_if(Subset.contains(b, index), index,
                x_min, x_max, x_count, i_min, i_max, i_count,
                scan_a(rest, b, x_min, x_max, x_count,
                       i_min, i_max, i_count, state))

def finish(state: Scan) -> Decision:
  match state:
    case Scan{safe, mines}:
      Deduced{safe, mines}

# 共通部分I=A∩Bに含まれる地雷数をtとする。
# max(0, ra-|A\B|, rb-|B\A|) <= t <= min(|I|, ra, rb)。
# この区間の全整数tに対して実現可能な配置があるため、上下界は厳密。
def bounds_if(contradiction: Bool, +a: List<&2, U32>,
              +b: List<&2, U32>, +ra: U32, +rb: U32,
              +lower: U32, +upper: U32, +i_count: U32,
              +x_count: U32, +y_count: U32) -> Decision:
  match contradiction:
    case True{}:
      Inconsistent{}
    case False{}:
      +x_min = (ra - upper : U32)
      +x_max = (ra - lower : U32)
      +y_min = (rb - upper : U32)
      +y_max = (rb - lower : U32)
      finish(scan_a(a, b, x_min, x_max, x_count,
                    lower, upper, i_count,
                    scan_b(b, a, y_min, y_max, y_count,
                           Scan{Nil{}, Nil{}})))

def bounds(+a: List<&2, U32>, +b: List<&2, U32>,
           +ra: U32, +rb: U32, +i_count: U32,
           +x_count: U32, +y_count: U32) -> Decision:
  +lower = maximum(nonnegative_difference(ra, x_count),
                   nonnegative_difference(rb, y_count))
  +upper = minimum(i_count, minimum(ra, rb))
  bounds_if(U32.is_lt(upper, lower), a, b, ra, rb,
            lower, upper, i_count, x_count, y_count)

def valid(ok: Bool, +a: List<&2, U32>, +b: List<&2, U32>,
          +ra: U32, +rb: U32, +i_count: U32,
          +x_count: U32, +y_count: U32) -> Decision:
  match ok:
    case False{}:
      Inconsistent{}
    case True{}:
      bounds(a, b, ra, rb, i_count, x_count, y_count)

# 入力リストは重複なし・整列済みで、公開数字から得たものに限る。
# 包含関係だけを扱う規則と違い、AとBに包含関係がなくてもよい。
def infer(+a: List<&2, U32>, +b: List<&2, U32>,
          +ra: U32, +rb: U32) -> Decision:
  +i_count = intersection_size(a, b)
  +a_count = Subset.size(a)
  +b_count = Subset.size(b)
  +x_count = (a_count - i_count : U32)
  +y_count = (b_count - i_count : U32)
  valid(Bool.and(Bool.not(U32.is_lt(a_count, ra)),
                 Bool.not(U32.is_lt(b_count, rb))),
        a, b, ra, rb, i_count, x_count, y_count)

def tag(decision: Decision) -> U32:
  match decision:
    case Inconsistent{}:
      4
    case Deduced{safe, mines}:
      1

# A={1,2,3}、B={2,3,4}、残り地雷数が1と2の場合、
# 1番は安全、4番は地雷、2番と3番は未確定。
def main() -> U32:
  tag(infer([1, 2, 3], [2, 3, 4], 1, 2))
