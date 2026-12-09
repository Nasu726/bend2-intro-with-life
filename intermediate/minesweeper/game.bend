# 最初の実装段階：マインスイーパーの一マスの純粋な公開状態。
# 仕様はLAWS.bendに記述し、この実装から分離している。
# 盤面全体・地雷配置・クリック座標・0領域展開は後で扱う。
import Base

type Square is Data:
  Hidden{}
  Flag{}
  Open{clue: U32}

def toggle_flag(square: Square) -> Square:
  match square:
    case Hidden{}:
      Flag{}
    case Flag{}:
      Hidden{}
    case Open{clue}:
      Open{clue}

# 盤面エンジンがクリック対象の安全を確認した後にだけ呼ぶ。
# 地雷を公開する処理には使ってはならない。
def reveal_safe(square: Square, clue: U32) -> Square:
  match square:
    case Hidden{}:
      Open{clue}
    case Flag{}:
      Flag{}
    case Open{old_clue}:
      Open{old_clue}

def flagged(square: Square) -> U32:
  match square:
    case Hidden{}:
      0
    case Flag{}:
      1
    case Open{clue}:
      0

def main() -> U32:
  flagged(toggle_flag(Hidden{}))
