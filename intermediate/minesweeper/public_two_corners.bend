import Base
import ./public_solver.bend as Solver

def main() -> IO(Unit):
  Solver.show(Solver.provably_safe(Solver.Public{[
    Solver.Number{0, 0}, Solver.Number{15, 0}
  ]}))
