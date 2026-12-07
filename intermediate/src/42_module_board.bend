import Base
import ./board_index.bend as Board

# 別ファイルの補助関数を普通の関数と同様に呼び出す。
def main() -> U32:
  Board.index(3, 2)  # column 3, row 2: position 11
