# 再生可能な公開操作履歴とS/LによるFile操作を備えた10×10 GUI。
# Sで保存、Lで復元、Rで再開、Escで終了。真の地雷配置は保存しない。
# 512×512画素のウィンドウの左上320×320画素が操作領域。
import Base
import ./nxn_lazy_game.bend as Lazy
import ./nxn_gui_adapter.bend as GUI
import ./nxn_gui_render.bend as Render
import ./nxn_gui_history.bend as History
import ./nxn_gui_store.bend as Store

# 描画の前後でアフィン性を持つゲームと操作履歴をまとめて保持する。
def with_view(pair: Lazy.Game & Image,
              newest_first: List<&2, U32>, seed: U32) -> History.Model & Image:
  (game, image) = pair
  (History.Model{game, newest_first, seed}, image)

def view(model: History.Model) -> History.Model & Image:
  match model:
    case History.Model{game, newest_first, seed}:
      with_view(Render.view(game), newest_first, seed)

# 破損した保存履歴で現在のゲームを置き換えてはならない。
def accept_load(current: History.Model, recovery: History.Recovery) -> History.Model:
  match recovery:
    case History.Corrupt{}:
      current
    case History.Restored{model}:
      model

def event(e: Event, model: History.Model) -> IO(Maybe<History.Model>):
  match e:
    case Close{}:
      IO.pure(Maybe<History.Model>, None{})
    case Key{27, True{}}:
      IO.pure(Maybe<History.Model>, None{})
    case Key{114, True{}}:
      IO.pure(Maybe<History.Model>, Some{History.reset(model)})
    case Key{82, True{}}:
      IO.pure(Maybe<History.Model>, Some{History.reset(model)})
    case Key{115, True{}}:
      do IO<Maybe<History.Model>>:
        saved: History.Model <- Store.save(model)
        return Some{saved}
    case Key{83, True{}}:
      do IO<Maybe<History.Model>>:
        saved: History.Model <- Store.save(model)
        return Some{saved}
    case Key{108, True{}}:
      do IO<Maybe<History.Model>>:
        recovery: History.Recovery <- Store.load()
        return Some{accept_load(model, recovery)}
    case Key{76, True{}}:
      do IO<Maybe<History.Model>>:
        recovery: History.Recovery <- Store.load()
        return Some{accept_load(model, recovery)}
    case Mouse{x, y, button, True{}}:
      IO.pure(Maybe<History.Model>, Some{History.pointer(model, x, y, button)})
    case _:
      IO.pure(Maybe<History.Model>, Some{model})

# Bendの安全な定義では相互再帰できない。左畳み込みによって
# IOの連鎖を作り、各段階で直前の処理を待ってからイベントを読む。
def apply_event(prev: Maybe<History.Model>, e: Event) -> IO(Maybe<History.Model>):
  match prev:
    case None{}:
      IO.pure(Maybe<History.Model>, None{})
    case Some{model}:
      event(e, model)

def fold_step(acc: IO(Maybe<History.Model>), e: Event) -> IO(Maybe<History.Model>):
  do IO<Maybe<History.Model>>:
    prev: Maybe<History.Model> <- acc
    apply_event(prev, e)

# 同一フレーム内のS、R、Lの順序を含め、OSのイベント順を維持する。
# CloseやEscでNoneになった後は、残りのイベントで状態を変えない。
def handle_events(events: List<Event>, model: History.Model) -> IO(Maybe<History.Model>):
  List.foldl(~&1, ~Event, ~IO(Maybe<History.Model>), ~fold_step,
    events, IO.pure(Maybe<History.Model>, Some{model}))

def tick(events: List<Event>, model: History.Model) -> IO(Maybe<History.Model>):
  handle_events(events, model)

def main() -> IO(Unit):
  App.run(~History.Model, ~App{view, tick},
    "Minesweeper 10x10: left/right, R reset, S save, L load, Esc close",
    512, 512, History.new(20261029))
