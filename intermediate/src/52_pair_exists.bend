import Base

# Pairは互いに独立した二つの値を持つ。
def coordinate() -> Pair(U32, U32):
  Tuple{1, 2}

def sum_coordinate(p: Pair(U32, U32)) -> U32:
  match p:
    case Tuple{x, y}:
      (x + y : U32)

# Existsは条件を満たす値と、その証明を持つ。
def next_is_three() -> Exists(Nat, n => {Nat.add(n, 1n) == 3n : Nat}):
  Tuple{2n, {==}}

def witness_number(w: Exists(Nat, n => {Nat.add(n, 1n) == 3n : Nat})) -> U32:
  match w:
    case Tuple{n, evidence}:
      U32.from_nat(n)

def main() -> IO(Unit):
  do IO<Unit>:
    Unit <- IO.print("Coordinate sum: " ++ U32.show(sum_coordinate(coordinate())))
    IO.print("Witness: " ++ U32.show(witness_number(next_is_three())))
