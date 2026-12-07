import Base

# メッセージの区切りとTCP.recvの受信境界は異なる。
# 既に揃っている文字列を扱う例であり、ソケットは開かない。
# 受信途中の断片を蓄積する処理も行わない。
# Chr{124}は二つのメッセージを区切る文字 '|' 。

def main() -> Nat:
  messages = String.split("ABC|DEF", Chr{124})
  List.length(&2, String, messages)
