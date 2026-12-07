import Base

# 一つの入力だけの証明とは異なり、全てのBool値を対象にする。
law not_twice:
  for b: Bool
  {Bool.not(Bool.not(b)) == b : Bool}

def not_twice(b):
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def main() -> U32:
  Bool.to_u32(Bool.not(Bool.not(True{})))
