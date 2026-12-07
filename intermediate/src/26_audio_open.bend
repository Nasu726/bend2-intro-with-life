import Base

# 100サンプル周期、振幅0.05の短い矩形波を作る。
def amplitude(high: Bool) -> F32:
  match high:
    case True{}:
      0.05
    case False{}:
      (0.0 - 0.05 : F32)

def tone(fuel: Nat, +phase: U32) -> List<&2, F32>:
  match fuel:
    case 0n:
      Nil{}
    case 1n+k:
      amplitude(U32.is_lt(phase, 50)) <>
      tone(k, U32.mod((phase + 1 : U32), 100))

# デバイスを閉じ、実際に書けた数を表示する。
def finish(pair: Audio & U32) -> IO(Unit):
  (audio, written) = pair
  do IO<Unit>:
    Unit <- Audio.close(audio)
    IO.print("Written: " ++ U32.show(written))

# CIは型検査のみ。再生には対応する音声デバイスが必要。
def main() -> IO(Unit):
  do IO<Unit>:
    audio: Audio <- IO.try(Audio, Audio.open(44100))
    written: Audio & U32 <- Audio.write(audio, tone(10000n, 0))
    finish(written)
