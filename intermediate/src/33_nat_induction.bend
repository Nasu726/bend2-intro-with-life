import Base

# 任意の自然数xに対し、xと0の積は0になる。
# 特定の入力の検査ではなく、帰納法による証明。
law times_zero:
  for x: Nat
  {Nat.mul(x, 0n) == 0n : Nat}

def times_zero(x):
  match x:
    case 0n:
      {==}
    case 1n+p:
      %times_zero(p) : {Nat.mul(p, 0n) == _ : Nat}
      {==}

def main() -> U32:
  0
