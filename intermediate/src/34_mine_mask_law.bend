import Base

# まず地雷・旗をそれぞれ1ビットで表した盤面で規則を検査する。
# 4×4盤面の左上のマスを最下位ビットに対応させる。
type MiniBoard is Data:
  MiniBoard{mines: U32, flags: U32}

def mines_of(b: MiniBoard) -> U32:
  match b:
    case MiniBoard{mines, flags}:
      mines

def flags_of(b: MiniBoard) -> U32:
  match b:
    case MiniBoard{mines, flags}:
      flags

# 先頭の旗ビットだけを変更し、地雷の情報はそのまま渡す。
def toggle_first(b: MiniBoard) -> MiniBoard:
  match b:
    case MiniBoard{mines, flags}:
      MiniBoard{mines, U32.xor(flags, 1)}

law toggle_keeps_mines:
  for mines: U32
  for flags: U32
  {mines_of(toggle_first(MiniBoard{mines, flags})) == mines : U32}

def toggle_keeps_mines(mines, flags):
  {==}

# 地雷が不変なだけでは何もしない実装も通る。実際の旗の変化も要求する。
law toggle_changes_flag:
  for mines: U32
  for flags: U32
  {flags_of(toggle_first(MiniBoard{mines, flags})) == U32.xor(flags, 1) : U32}

def toggle_changes_flag(mines, flags):
  {==}

def main() -> U32:
  flags_of(toggle_first(MiniBoard{5, 0}))
