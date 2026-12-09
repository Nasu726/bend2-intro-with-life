# LAWS.bendで定義したすべての仕様に対応する証明。
import Base
import ./game.bend as Game
import ./board.bend as Board
import ./board4.bend as Board4
import ./session.bend as Session
import ./start.bend as Start
import ./LAWS.bend as Laws

def Laws.hidden_is_flagged():
  {==}

def Laws.flagged_is_hidden():
  {==}

def Laws.opened_ignores_flag(clue):
  {==}

def Laws.flag_toggle_involution(s):
  match s:
    case Game.Hidden{}:
      {==}
    case Game.Flag{}:
      {==}
    case Game.Open{clue}:
      {==}

def Laws.reveal_hidden(clue):
  {==}

def Laws.reveal_flagged(clue):
  {==}

def Laws.reveal_opened(old_clue, new_clue):
  {==}

# 盤面の境界に関する仕様（B-01）。
def Laws.board_top_edge_adjacent():
  {==}

def Laws.board_corner_diagonal():
  {==}

def Laws.board_no_wrap():
  {==}

def Laws.board_no_self_neighbor():
  {==}

def Laws.board_outside_x(y):
  {==}

# 各局所操作の前後で地雷配置は同一（B-02）。
def Laws.board_toggle_keeps_mine(mine, s):
  match s:
    case Game.Hidden{}:
      {==}
    case Game.Flag{}:
      {==}
    case Game.Open{clue}:
      {==}

def Laws.board_safe_reveal_keeps_mine(mine, s, clue):
  match s:
    case Game.Hidden{}:
      {==}
    case Game.Flag{}:
      {==}
    case Game.Open{old_clue}:
      {==}

# 安全マスの再公開でも公開済み・旗付きマスを保持する（B-03/B-05）。
def Laws.board_reveal_monotone_on_open(mine, old_clue, new_clue):
  {==}

def Laws.board_safe_reveal_keeps_flag(mine, clue):
  {==}

# 盤面全体の状態は一つの地雷マスクを保持し、
# 公開状態だけの更新で不変。これらの法則は任意の内容に対するもの。
def Laws.board4_toggle_keeps_all_mines(mines, cells, index):
  {==}

def Laws.board4_reveal_keeps_all_mines(mines, cells, index, clue):
  {==}

# 空盤面についての全称命題を含む隣接地雷数の仕様。
def Laws.board4_empty_clue_is_zero(x, y):
  {==}

def Laws.board4_own_mine_not_counted():
  {==}

def Laws.board4_diagonal_clue():
  {==}

def Laws.board4_two_mines_clue():
  {==}

def Laws.board4_rejects_invalid_flag_index(mines, cells):
  {==}

def Laws.board4_rejects_invalid_reveal_index(mines, cells, clue):
  {==}

def Laws.session_mine_click_loses():
  {==}

def Laws.session_flag_protects_mine():
  {==}

def Laws.session_outside_ignored(mines):
  {==}

def Laws.session_lost_is_terminal(board, index):
  {==}

def Laws.session_won_is_terminal(board, index):
  {==}

def Laws.session_last_safe_cell_wins():
  {==}

def Laws.session_safe_click_shows_true_clue():
  {==}

# G-01：初手制御の証明。配置済み盤面の既存法則は維持する。
def Laws.start_relocates_clicked_mine():
  {==}

def Laws.start_preserves_other_mines():
  {==}

def Laws.start_keeps_safe_placement():
  {==}

def Laws.start_first_square_opened():
  {==}

def Laws.start_ignores_outside_first_click():
  {==}

def Laws.start_rejects_impossible_full_board():
  {==}

# G-04：0領域の展開と境界・旗・地雷の保持。
def Laws.flood_empty_board_wins():
  {==}

def Laws.flood_empty_board_far_corner():
  {==}

def Laws.flood_reaches_numbered_boundary():
  {==}

def Laws.flood_never_reveals_mine():
  {==}

def Laws.flood_preserves_flagged_safe_cell():
  {==}

def Laws.nonzero_click_does_not_cascade():
  {==}
