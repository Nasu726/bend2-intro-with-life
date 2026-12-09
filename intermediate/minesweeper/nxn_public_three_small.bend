# 高々6個の未知マスを対象とした、3個の公開数字による厳密な有界推論。
# ビット0〜5はそれぞれ公開情報から得た未知近傍の添字に対応し、対応は呼び出し側で定める。
# 真の地雷配置や未検証の旗をこの関数に渡さない。
# 6変数の推論処理であり、一般のN×N境界領域ソルバーではない。
import Base

type Decision is Type:
  Inconsistent{}
  Forced{safe: U32, mines: U32, models: U32}

type Summary is Data:
  Summary{models: U32, union: U32, common: U32}

# Natの構造的再帰で下位6ビットの1の個数を数える。
def count_bits(+fuel: Nat, +bits: U32) -> U32:
  match fuel:
    case 0n:
      0
    case 1n+k:
      (U32.mod(bits, 2) + count_bits(k, U32.div(bits, 2)) : U32)

def fits(+bits: U32, +a: U32, +b: U32, +c: U32,
         +ra: U32, +rb: U32, +rc: U32,
         +total: U32, +use_total: Bool) -> Bool:
  Bool.and(U32.is_eq(count_bits(6n, U32.and(bits, a)), ra),
    Bool.and(U32.is_eq(count_bits(6n, U32.and(bits, b)), rb),
      Bool.and(U32.is_eq(count_bits(6n, U32.and(bits, c)), rc),
        Bool.or(Bool.not(use_total),
                U32.is_eq(count_bits(6n, bits), total)))))

def add_if(ok: Bool, +bits: U32, summary: Summary) -> Summary:
  match ok:
    case False{}:
      summary
    case True{}:
      match summary:
        case Summary{models, union, common}:
          Summary{(models + 1 : U32), U32.or(union, bits),
                  U32.and(common, bits)}

# 64通りの割り当てをすべて調べる。探索の打ち切りを証明の代わりにしてはならない。
def scan(+fuel: Nat, +a: U32, +b: U32, +c: U32,
         +ra: U32, +rb: U32, +rc: U32,
         +total: U32, +use_total: Bool, summary: Summary) -> Summary:
  match fuel:
    case 0n:
      summary
    case 1n+k:
      +bits = U32.from_nat(k)
      scan(k, a, b, c, ra, rb, rc, total, use_total,
           add_if(fits(bits, a, b, c, ra, rb, rc, total, use_total),
                  bits, summary))

def finish_empty(empty: Bool, +models: U32,
                 +union: U32, +common: U32) -> Decision:
  match empty:
    case True{}:
      Inconsistent{}
    case False{}:
      Forced{U32.and(U32.not(union), 63), common, models}

def finish(summary: Summary) -> Decision:
  match summary:
    case Summary{+models, union, common}:
      finish_empty(U32.is_eq(models, 0), models, union, common)

def valid_input(valid: Bool, +a: U32, +b: U32, +c: U32,
                +ra: U32, +rb: U32, +rc: U32,
                +total: U32, +use_total: Bool) -> Decision:
  match valid:
    case False{}:
      Inconsistent{}
    case True{}:
      finish(scan(64n, a, b, c, ra, rb, rc, total, use_total,
                  Summary{0, 0, 63}))

# a/b/cは未知近傍の6ビット集合マスクであり、マスの添字ではない。
# ra/rb/rcは独立に確定した地雷を差し引いた残り地雷数。
# use_total=Falseならtotalを無視する（その場合、totalは推論の根拠にならない）。
# 範囲外のマスクは黙って切り詰めず、拒否する。
def infer(+a: U32, +b: U32, +c: U32,
          +ra: U32, +rb: U32, +rc: U32,
          +total: U32, +use_total: Bool) -> Decision:
  valid_input(Bool.and(U32.is_lt(a, 64),
                Bool.and(U32.is_lt(b, 64), U32.is_lt(c, 64))),
              a, b, c, ra, rb, rc, total, use_total)

def score(decision: Decision) -> U32:
  match decision:
    case Inconsistent{}:
      0
    case Forced{safe, mines, models}:
      ((models * 100 + safe * 10 + mines) : U32)

# 未公開マス番号(1,3,4,5,6,8)をビット位置(0,1,2,3,4,5)へ対応させる。
# 0、2、7番の公開数字はいずれも1で、地雷はちょうど2個。
# A=000111 (7)、B=001101 (13)、C=111110 (62)。
# 候補配置2通り、安全マスク14（3、4、5番）、地雷マスク1（1番）：検査用の値341。
def main() -> U32:
  score(infer(7, 13, 62, 1, 1, 1, 2, True{}))
