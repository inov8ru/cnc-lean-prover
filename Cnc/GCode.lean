/-
Cnc.GCode — формализация команд G-кода.

Индуктивный тип GCommand описывает основные коды перемещения и компенсации
инструмента:
- G00 rapid   : быстрое позиционирование между точками;
- G01 linear  : линейная интерполяция (рабочая подача);
- G02/G03 arc : дуговое перемещение (по/против часовой стрелки);
- G41/G42 compOn  : включение компенсации радиуса инструмента;
- G40 compOff     : выключение компенсации.

Модель-источник: Orchestrator + локальная Qwen4-35B-A3B.
-/

import Mathlib
import Cnc.Kinematics

namespace Cnc

/-- Направление дуги: по часовой (G02) или против часовой (G03). -/
inductive ArcDir where
  | cw   : ArcDir   -- по часовой стрелке (G02)
  | ccw  : ArcDir   -- против часовой (G03)
deriving Repr

/-- Сторона компенсации радиуса инструмента (G41 — слева, G42 — справа). -/
inductive CompSide where
  | left   : CompSide
  | right  : CompSide
deriving Repr

/-- Команда G-кода. -/
inductive GCommand where
  | rapid (src dst : Point3) : GCommand                  -- G00
  | linear (src dst : Point3) (feed : ℝ) : GCommand      -- G01 (feed мм/мин)
  | arc (src dst center : Point3) (dir : ArcDir) (r : ℝ) -- G02/G03
  | compOn (side : CompSide) (radius : ℝ) : GCommand     -- G41/G42
  | compOff : GCommand                                   -- G40
-- NOTE: `deriving Repr` на GCommand намеренно опущен: тип содержит Point3 (ℝ),
-- чей Repr непроизводный (unsafe) -> падение компилятора IR check.

/-- Точка начала команды (для перемещающих команд). -/
def GCommand.start : GCommand → Point3
  | rapid s _ => s
  | linear s _ _ => s
  | arc s _ _ _ _ => s
  | compOn _ _ => Point3.mk 0 0 0
  | compOff => Point3.mk 0 0 0

/-- Точка конца команды (для перемещающих команд). -/
def GCommand.finish : GCommand → Point3
  | rapid _ d => d
  | linear _ d _ => d
  | arc _ d _ _ _ => d
  | compOn _ _ => Point3.mk 0 0 0
  | compOff => Point3.mk 0 0 0

end Cnc
