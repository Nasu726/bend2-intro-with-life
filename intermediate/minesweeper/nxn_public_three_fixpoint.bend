# ちょうど3個の公開数字に対する自動固定点伝播。
# 各数字の添字はinitially_known_safeに含める（公開済みなら安全）。
# それ以外の初期要素は独立に確定済みであること。旗は証明にならない。
# 真の地雷配置や盤面全体の地雷数をこのモジュールに渡さない。
# 単独数字規則の伝播であり、任意の境界領域に対する推論ではない。
import Base
import ./nxn_geometry.bend as Geo
import ./nxn_public_local.bend as Rule

type Propagation is Type:
  Inconsistent{}
  Limit{}
  Closure{mines: List<&2, U32>, safe: List<&2, U32>, changed: Bool}

def prepend(items: List<U32>, rest: List<&2, U32>) -> List<&2, U32>:
  match items:
    case Nil{}:
      rest
    case +item <> tail:
      item <> prepend(tail, rest)

# Rule.inferは未確定のマスだけを返すため、初期集合が妥当なら
# 先頭に追加しても確定結果に重複は生じない。
def accept(decision: Rule.Decision, mines: List<&2, U32>, safe: List<&2, U32>,
           changed: Bool) -> Propagation:
  match decision:
    case Rule.Inconsistent{}:
      Inconsistent{}
    case Rule.NoMove{}:
      Closure{mines, safe, changed}
    case Rule.Safe{indices}:
      Closure{mines, prepend(indices, safe), True{}}
    case Rule.Mines{indices}:
      Closure{prepend(indices, mines), safe, True{}}

# 状態には再利用可能なList<&2,U32>を格納する。アフィンなListと違い、
# Rule.inferに渡しながら次の数字のために保持できる。
def apply(+n: U32, +cell: U32, +clue: U32, state: Propagation) -> Propagation:
  match state:
    case Inconsistent{}:
      Inconsistent{}
    case Limit{}:
      Limit{}
    case Closure{+mines, +safe, changed}:
      accept(Rule.infer(n, cell, clue, mines, safe), mines, safe, changed)

def one_round(+n: U32, +c0: U32, +v0: U32, +c1: U32, +v1: U32,
              +c2: U32, +v2: U32, state: Propagation) -> Propagation:
  apply(n, c2, v2, apply(n, c1, v1, apply(n, c0, v0, state)))

def exhausted(state: Propagation) -> Propagation:
  match state:
    case Inconsistent{}:
      Inconsistent{}
    case Limit{}:
      Limit{}
    case Closure{mines, safe, changed}:
      match changed:
        case False{}:
          Closure{mines, safe, False{}}
        case True{}:
          Limit{}

# 3個の数字の近傍はそれぞれ高々8マスなので、新たに確定できる
# 未知マスは高々24個。25回の完全な巡回のうち最後の巡回では
# 変化がない。Natの燃料によって不正な入力でも停止する。
def reset(state: Propagation) -> Propagation:
  match state:
    case Inconsistent{}:
      Inconsistent{}
    case Limit{}:
      Limit{}
    case Closure{mines, safe, changed}:
      Closure{mines, safe, False{}}

def iterate(fuel: Nat, +n: U32, +c0: U32, +v0: U32,
            +c1: U32, +v1: U32, +c2: U32, +v2: U32,
            state: Propagation) -> Propagation:
  match fuel:
    case 0n:
      exhausted(state)
    case 1n+k:
      iterate(k, n, c0, v0, c1, v1, c2, v2,
              one_round(n, c0, v0, c1, v1, c2, v2, reset(state)))

def checked(ok: Bool, +n: U32, +c0: U32, +v0: U32,
            +c1: U32, +v1: U32, +c2: U32, +v2: U32,
            mines: List<&2, U32>, safe: List<&2, U32>) -> Propagation:
  match ok:
    case False{}:
      Inconsistent{}
    case True{}:
      iterate(25n, n, c0, v0, c1, v1, c2, v2,
              Closure{mines, safe, False{}})

# 前提：相異なる3個の公開数字があり、そのマスはknown_safeに含まれる。
# その他の安全・地雷マスは独立に確定済みで、整列済み・重複なし・範囲内であること。
# 無効な数字と矛盾した局所制約にはInconsistentを返す。
def infer_three(+n: U32, +c0: U32, +v0: U32,
                +c1: U32, +v1: U32, +c2: U32, +v2: U32,
                mines: List<&2, U32>, +safe: List<&2, U32>) -> Propagation:
  checked(Bool.and(Geo.valid_index(n, c0),
          Bool.and(Geo.valid_index(n, c1),
          Bool.and(Geo.valid_index(n, c2),
          Bool.and(Bool.not(U32.is_eq(c0, c1)),
          Bool.and(Bool.not(U32.is_eq(c0, c2)),
          Bool.and(Bool.not(U32.is_eq(c1, c2)),
          Bool.and(Rule.contains(safe, c0),
          Bool.and(Rule.contains(safe, c1),
                   Rule.contains(safe, c2))))))))),
          n, c0, v0, c1, v1, c2, v2, mines, safe)

def size(items: List<&2, U32>) -> U32:
  match items:
    case Nil{}:
      0
    case item <> rest:
      (1 + size(rest) : U32)

def score(result: Propagation) -> U32:
  match result:
    case Inconsistent{}:
      0
    case Limit{}:
      1
    case Closure{mines, safe, changed}:
      ((100 * size(mines) + size(safe) : U32))

# 固定点・矛盾・燃料不足を区別し、確定数を別々に表示する。
def show(result: Propagation) -> IO(Unit):
  match result:
    case Inconsistent{}:
      IO.print("Inconsistent")
    case Limit{}:
      IO.print("Limit")
    case Closure{mines, safe, changed}:
      do IO<Unit>:
        Unit <- IO.print("Closure")
        Unit <- IO.print("Mine count: " ++ U32.show(size(mines)))
        IO.print("Safe count: " ++ U32.show(size(safe)))

# 公開数字は0番が0、2番と6番が1。公開済みも安全集合に含む。
def main() -> IO(Unit):
  show(infer_three(3, 0, 0, 2, 1, 6, 1, Nil{}, [0, 2, 6]))
