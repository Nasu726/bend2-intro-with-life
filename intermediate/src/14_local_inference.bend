import Base

# 一つの公開数字から推論します。
# remaining: 公開数字から確定地雷数を引いた残りの地雷数
# unknown: まだ確定していない隣接マスの個数
# プレイヤーが立てた旗は確定地雷とは限りません。

type LocalRule is Data:
  AllSafe{}
  AllMines{}
  Unknown{}
  Inconsistent{}

# 補助関数を呼び出す側より先に定義します。
# 計算した条件を引数として渡し、場合分けします。
def infer_equal(remaining: U32, unknown: U32, equal: Bool) -> LocalRule:
  match equal:
    case True{}:
      AllMines{}
    case False{}:
      Unknown{}

def infer_zero(+remaining: U32, +unknown: U32, empty: Bool) -> LocalRule:
  match empty:
    case True{}:
      AllSafe{}
    case False{}:
      infer_equal(remaining, unknown, U32.is_eq(remaining, unknown))

def infer_limit(+remaining: U32, +unknown: U32, over: Bool) -> LocalRule:
  match over:
    case True{}:
      Inconsistent{}
    case False{}:
      infer_zero(remaining, unknown, U32.is_eq(remaining, 0))

def infer(+remaining: U32, +unknown: U32) -> LocalRule:
  infer_limit(remaining, unknown, U32.is_lt(unknown, remaining))

# 推論結果を読者がそのまま読める文字列にします。
def rule_name(r: LocalRule) -> String:
  match r:
    case AllSafe{}:
      "AllSafe"
    case AllMines{}:
      "AllMines"
    case Unknown{}:
      "Unknown"
    case Inconsistent{}:
      "Inconsistent"

law zero_remaining_is_safe_for_three:
  {infer(0, 3) == AllSafe{} : LocalRule}

def zero_remaining_is_safe_for_three():
  {==}

def main() -> IO(Unit):
  do IO<Unit>:
    Unit <- IO.print(rule_name(infer(0, 3)))
    Unit <- IO.print(rule_name(infer(3, 3)))
    Unit <- IO.print(rule_name(infer(1, 3)))
    IO.print(rule_name(infer(4, 2)))
