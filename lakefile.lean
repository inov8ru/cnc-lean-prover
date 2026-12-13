import Lake
open System Lake DSL

-- Формальная верификация ЧПУ-программ.
-- Зависимость: Mathlib (релиз v4.36.0, совместим с toolchain).
package «cnc-lean-prover»

require mathlib from git
  "https://github.com/leanprover-community/mathlib4.git" @ "v4.36.0"

@[default_target]
lean_lib Cnc where
  -- Каталог с исходниками библиотеки.
  srcDir := "."
