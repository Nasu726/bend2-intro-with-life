# 仕様はエンジンの実装および証明から独立して管理する。
# 最初の段階では一つのマスの公開状態だけを規定する。
# 実装を検査に通すためだけに仕様を弱めてはならない。
import Base
import ./game.bend as Game
import ./board.bend as Board
import ./board4.bend as Board4
import ./session.bend as Session
import ./start.bend as Start

# C-01：未公開マスに旗を付ける。
law hidden_is_flagged:
  {Game.toggle_flag(Game.Hidden{}) == Game.Flag{} : Game.Square}

# C-02：旗付きのマスを旗操作すると旗が外れる。
law flagged_is_hidden:
  {Game.toggle_flag(Game.Flag{}) == Game.Hidden{} : Game.Square}

# C-03：公開済みマスは元の数字を保持する。
law opened_ignores_flag:
  for clue: U32
  {Game.toggle_flag(Game.Open{clue}) == Game.Open{clue} : Game.Square}

# C-04：旗操作を2回行えば公開済みマスも含め元の状態に戻る。
# 有用な帰結だが、C-01とC-02なしでは仕様として不十分。
law flag_toggle_involution:
  for s: Game.Square
  {Game.toggle_flag(Game.toggle_flag(s)) == s : Game.Square}

# C-05：旗のない未公開の安全マスを開くと数字が表示される。
law reveal_hidden:
  for clue: U32
  {Game.reveal_safe(Game.Hidden{}, clue) == Game.Open{clue} : Game.Square}

# C-06：旗付きマスを公開しようとしても旗は外れない。
law reveal_flagged:
  for clue: U32
  {Game.reveal_safe(Game.Flag{}, clue) == Game.Flag{} : Game.Square}

# C-07：公開済みマスを再度開いても以前の数字を保持する。
law reveal_opened:
  for old_clue: U32
  for new_clue: U32
  {Game.reveal_safe(Game.Open{old_clue}, new_clue) == Game.Open{old_clue} : Game.Square}

# B-01：有限の4×4盤面。ライフゲームのトーラス盤面とは異なる。
# すぐ右のマスや斜めに接するマスは隣接する。
# 対角の隅同士や盤面外の座標は隣接しない。
law board_top_edge_adjacent:
  {Board.neighbor(0, 0, 1, 0) == True{} : Bool}

law board_corner_diagonal:
  {Board.neighbor(0, 0, 1, 1) == True{} : Bool}

law board_no_wrap:
  {Board.neighbor(0, 0, 3, 3) == False{} : Bool}

law board_no_self_neighbor:
  {Board.neighbor(2, 2, 2, 2) == False{} : Bool}

law board_outside_x:
  for y: U32
  {Board.in_bounds(4, y) == False{} : Bool}

# B-02：許可された二つの単一マス操作で地雷配置は不変。
law board_toggle_keeps_mine:
  for mine: Bool
  for s: Game.Square
  {Board.mine_of(Board.toggle(Board.Cell{mine, s})) == mine : Bool}

law board_safe_reveal_keeps_mine:
  for mine: Bool
  for s: Game.Square
  for clue: U32
  {Board.mine_of(Board.reveal(Board.Cell{mine, s}, clue)) == mine : Bool}

# B-03：一つのマスについて、公開済みの数字は消失も変化もしない。
# より強い盤面全体の集合包含不変条件は未証明。
law board_reveal_monotone_on_open:
  for mine: Bool
  for old_clue: U32
  for new_clue: U32
  {Board.visible_of(Board.reveal(Board.Cell{mine, Game.Open{old_clue}}, new_clue)) == Game.Open{old_clue} : Game.Square}

# B-05（単一マス）：旗付きマスは安全な公開操作でも開かない。
law board_safe_reveal_keeps_flag:
  for mine: Bool
  for clue: U32
  {Board.visible_of(Board.reveal(Board.Cell{mine, Game.Flag{}}, clue)) == Game.Flag{} : Game.Square}

# B-02（全盤面）：公開状態の変更は地雷の16ビットすべてを保持する。
# Stateは16マスの密なArrayとU32の地雷マスクからなる。
# ここで添字は任意。Arrayの範囲外の挙動は
# 別の入力検査の責務であり、この不変条件を弱めない。
law board4_toggle_keeps_all_mines:
  for mines: U32
  for cells: Array<Game.Square>
  for index: U32
  {Board4.mine_mask(Board4.toggle_at(Board4.State{mines, cells}, index)) == mines : U32}

law board4_reveal_keeps_all_mines:
  for mines: U32
  for cells: Array<Game.Square>
  for index: U32
  for clue: U32
  {Board4.mine_mask(Board4.reveal_at(Board4.State{mines, cells}, index, clue)) == mines : U32}

# B-04：地雷が0個ならすべての座標で隣接地雷数は0。
law board4_empty_clue_is_zero:
  for x: U32
  for y: U32
  {Board4.clue(0, x, y) == 0 : U32}

# 具体的な回帰検査用の仕様で自身と隣接マス、端と
# トーラスの回り込みを区別する。地雷1個の全配置も
# Pythonの独立したオラクルで検査する。
law board4_own_mine_not_counted:
  {Board4.clue(1, 0, 0) == 0 : U32}

law board4_diagonal_clue:
  {Board4.clue(1, 1, 1) == 1 : U32}

law board4_two_mines_clue:
  {Board4.clue(33, 1, 0) == 2 : U32}

# B-05：範囲検査付き公開操作APIは0〜15以外の添字を拒否する。
# 未検査のArray.get/setは添字を回り込ませるため、ゲームでは
# ユーザーのクリックやソルバーの手から直接呼び出さない。
law board4_rejects_invalid_flag_index:
  for mines: U32
  for cells: Array<Game.Square>
  {Board4.toggle_checked(Board4.State{mines, cells}, 16) == Board4.State{mines, cells} : Board4.State}

law board4_rejects_invalid_reveal_index:
  for mines: U32
  for cells: Array<Game.Square>
  for clue: U32
  {Board4.reveal_checked(Board4.State{mines, cells}, 16, clue) == Board4.State{mines, cells} : Board4.State}

# G-02：session.bendの実装より先にゲーム規則を記述する。
# 未公開の地雷を左クリックすると敗北する。旗付きの地雷は開かない。
law session_mine_click_loses:
  {Session.phase_of(Session.click(Session.new(1), 0)) == Session.Lost{} : Session.Phase}

law session_flag_protects_mine:
  {Session.phase_of(Session.click(Session.mark(Session.new(1), 0), 0)) == Session.Playing{} : Session.Phase}

# 無効な添字は地雷のある盤面でもクリックとして扱わない。
law session_outside_ignored:
  for mines: U32
  {Session.phase_of(Session.click(Session.new(mines), 16)) == Session.Playing{} : Session.Phase}

# 終局後のクリックや旗操作ではゲームは再開しない。
law session_lost_is_terminal:
  for board: Board4.State
  for index: U32
  {Session.click(Session.Session{board, Session.Lost{}}, index) == Session.Session{board, Session.Lost{}} : Session.Session}

law session_won_is_terminal:
  for board: Board4.State
  for index: U32
  {Session.click(Session.Session{board, Session.Won{}}, index) == Session.Session{board, Session.Won{}} : Session.Session}

# G-03：地雷15個の盤面には安全マスが一つあり、それを開くと勝つ。
# 一般の勝利条件（すべての安全マスを開き、かつそのときに限る）は
# Arrayの走査で実装し、別のオラクルで検査する。
law session_last_safe_cell_wins:
  {Session.phase_of(Session.click(Session.new(65534), 0)) == Session.Won{} : Session.Phase}

# ユーザー向けクリックは正しい隣接地雷数を計算する。
# 呼び出し側が渡す数字を信用せず、公開済みの数字も変更しない。
law session_safe_click_shows_true_clue:
  {Session.read_square(Session.click(Session.new(1), 5), 5) == Game.Open{1} : Game.Square}

# G-01（別の入口）：最初の左クリックで敗北してはならない。
# Session.newは配置済みの盤面を扱う低水準の入口。
# G-02を変更せずにFreshの制御を導入するための仕様。
# 有効な地雷数は0〜15。16個すべてが地雷の盤面は拒否する。
law start_relocates_clicked_mine:
  {Start.mine_mask(Start.click(Start.new(1), 0)) == 2 : U32}

law start_preserves_other_mines:
  {Start.mine_mask(Start.click(Start.new(33), 0)) == 34 : U32}

law start_keeps_safe_placement:
  {Start.mine_mask(Start.click(Start.new(1), 5)) == 1 : U32}

law start_first_square_opened:
  {Start.visible_at(Start.click(Start.new(1), 0), 0) == Game.Open{1} : Game.Square}

law start_ignores_outside_first_click:
  {Start.is_fresh(Start.click(Start.new(1), 16)) == True{} : Bool}

law start_rejects_impossible_full_board:
  {Start.is_fresh(Start.click(Start.new(65535), 0)) == True{} : Bool}

# G-04：数字0のクリックで連結した0の安全マスと
# 境界の数字付きマスを開くが、地雷や既存の旗は開かない。
law flood_empty_board_wins:
  {Session.phase_of(Session.click(Session.new(0), 0)) == Session.Won{} : Session.Phase}

law flood_empty_board_far_corner:
  {Session.read_square(Session.click(Session.new(0), 0), 15) == Game.Open{0} : Game.Square}

law flood_reaches_numbered_boundary:
  {Session.read_square(Session.click(Session.new(32768), 0), 14) == Game.Open{1} : Game.Square}

law flood_never_reveals_mine:
  {Session.read_square(Session.click(Session.new(32768), 0), 15) == Game.Hidden{} : Game.Square}

law flood_preserves_flagged_safe_cell:
  {Session.read_square(Session.click(Session.mark(Session.new(0), 1), 0), 1) == Game.Flag{} : Game.Square}

law nonzero_click_does_not_cascade:
  {Session.read_square(Session.click(Session.new(1), 5), 15) == Game.Hidden{} : Game.Square}
