import Base

# 純粋なImageは色付きの正方形領域からなる木構造。
# GUIを開かず、左上の領域へたどる経路を調べる。
def top_left_color(img: Image) -> U32:
  match img:
    case Pix{color}:
      color
    case Qua{tl, tr, bl, br}:
      top_left_color(tl)

def make_icon() -> Image:
  Qua{Pix{16711680}, Pix{0}, Pix{0}, Pix{0}}

def main() -> U32:
  top_left_color(make_icon())
