# 相異なる4個の公開数字に対し、既存の確定済み情報を使う単独数字規則を反復する。
# 入力の安全集合には4個の公開数字の位置をすべて含める。旗や
# 真の地雷配置は根拠にしない。一般の境界領域の推論ではない。
import Base
import ./nxn_geometry.bend as Geo
import ./nxn_public_local.bend as Rule
import ./nxn_public_three_fixpoint.bend as Fix

# 既存の3数字の1巡を再利用し、続いて4個目の数字を処理する。
def one_round(+n: U32, +c0: U32, +v0: U32, +c1: U32, +v1: U32,
              +c2: U32, +v2: U32, +c3: U32, +v3: U32,
              state: Fix.Propagation) -> Fix.Propagation:
  Fix.apply(n, c3, v3, Fix.one_round(n, c0, v0, c1, v1, c2, v2, state))

# 4数字の近傍には高々4*8=32マスが含まれる。状態が変化する
# 各巡では少なくとも1個の未知マスが確定するため、33巡目では
# 変化がない。Limitを解が得られた状態として扱わない。
def iterate(fuel: Nat, +n: U32, +c0: U32, +v0: U32,
            +c1: U32, +v1: U32, +c2: U32, +v2: U32,
            +c3: U32, +v3: U32, state: Fix.Propagation) -> Fix.Propagation:
  match fuel:
    case 0n:
      Fix.exhausted(state)
    case 1n+k:
      iterate(k, n, c0, v0, c1, v1, c2, v2, c3, v3,
              one_round(n, c0, v0, c1, v1, c2, v2, c3, v3,
                        Fix.reset(state)))

def run(valid: Bool, +n: U32, +c0: U32, +v0: U32,
        +c1: U32, +v1: U32, +c2: U32, +v2: U32,
        +c3: U32, +v3: U32,
        mines: List<&2, U32>, safe: List<&2, U32>) -> Fix.Propagation:
  match valid:
    case False{}:
      Fix.Inconsistent{}
    case True{}:
      iterate(33n, n, c0, v0, c1, v1, c2, v2, c3, v3,
              Fix.Closure{mines, safe, False{}})

# 呼び出し側の前提：初期情報は重複なし・範囲内・独立に
# 確定済みであること。無効・重複・未公開の数字の位置は拒否する。
# Rule.inferは不可能な数字と矛盾する確定済み近傍を拒否する。
def infer_four(+n: U32, +c0: U32, +v0: U32,
               +c1: U32, +v1: U32, +c2: U32, +v2: U32,
               +c3: U32, +v3: U32,
               mines: List<&2, U32>, +safe: List<&2, U32>) -> Fix.Propagation:
  run(Bool.and(Geo.valid_index(n, c0),
      Bool.and(Geo.valid_index(n, c1),
      Bool.and(Geo.valid_index(n, c2),
      Bool.and(Geo.valid_index(n, c3),
      Bool.and(Bool.not(U32.is_eq(c0, c1)),
      Bool.and(Bool.not(U32.is_eq(c0, c2)),
      Bool.and(Bool.not(U32.is_eq(c0, c3)),
      Bool.and(Bool.not(U32.is_eq(c1, c2)),
      Bool.and(Bool.not(U32.is_eq(c1, c3)),
      Bool.and(Bool.not(U32.is_eq(c2, c3)),
      Bool.and(Rule.contains(safe, c0),
      Bool.and(Rule.contains(safe, c1),
      Bool.and(Rule.contains(safe, c2),
               Rule.contains(safe, c3)))))))))))))),
      n, c0, v0, c1, v1, c2, v2, c3, v3, mines, safe)

# 3×3盤面：公開数字(1,1)、(2,0)、(4,1)、(5,0)から7、8番の安全性が確定する。
# 地雷は確定しない。安全集合は1、2、4、5、7、8番（検査用の値は6）。
def main() -> U32:
  Fix.score(infer_four(3, 1, 1, 2, 0, 4, 1, 5, 0, Nil{}, [1, 2, 4, 5]))
