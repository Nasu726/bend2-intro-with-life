import Base

# 同じIOのmainをBend・ネイティブC・生成JavaScriptで実行する。
# GPUや特定環境専用の操作は必要としない。
def main() -> IO(Unit):
  IO.print(U32.show((6 * 7 : U32)))
