import Base

# Eitherは二つの値を同時に持つのでなく、どちらか一方を持つ。
def meaning(choice: Either<&2, &2, U32, String>) -> U32:
  match choice:
    case Inl{number}:
      number
    case Inr{text}:
      U32.from_nat(String.length(text))

def main() -> U32:
  meaning(Inl{7})
