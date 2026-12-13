/-
Cnc.Collision — предикаты безопасности и столкновений.

Определяет зону заготовки (WorkpieceZone) и предикаты:
- inZoneXY       : точка в проекции зоны заготовки (по X/Y);
- dangerZone     : опасная область = проекция зоны + запас по высоте margin;
- segIntersectsZone : отрезок [p0, p1] пересекает опасную область;
- topClearance   : точка выше безопасной высоты над зоной;
- rapidSafe      : быстрый ход на безопасной высоте не режет заготовку;
- distSafe       : точка вне опасной области (не в dangerZone).

Теоремы взаимосвязей — в Cnc.Verification.

Модель-источник: Orchestrator + локальная Qwen4-35B-A3B.
-/

import Mathlib
import Cnc.Kinematics

namespace Cnc

/-- Прямоугольная зона заготовки в проекции X/Y плюс толщина (высота Z). -/
structure WorkpieceZone where
  xMin : ℝ
  xMax : ℝ
  yMin : ℝ
  yMax : ℝ
  zTop : ℝ            -- верхняя грань заготовки (по Z)
  zBottom : ℝ         -- нижняя грань заготовки (по Z)

/-- Точка находится в проекции зоны заготовки по X/Y. -/
def inZoneXY (z : WorkpieceZone) (p : Point3) : Prop :=
  z.xMin ≤ p.x ∧ p.x ≤ z.xMax ∧ z.yMin ≤ p.y ∧ p.y ≤ z.yMax

/-- Точка находится в пределах высоты заготовки по Z. -/
def inZoneZ (z : WorkpieceZone) (p : Point3) : Prop :=
  z.zBottom ≤ p.z ∧ p.z ≤ z.zTop

/-- Точка находится ВНУТРИ объёма заготовки. -/
def inZone (z : WorkpieceZone) (p : Point3) : Prop :=
  inZoneXY z p ∧ inZoneZ z p

/-- Опасная область вокруг заготовки: проекция X/Y плюс запас по высоте
    margin сверху и снизу. Точка опасна, если она в проекции зоны и её
    высота в пределах [zBottom - margin, zTop + margin]. -/
def dangerZone (z : WorkpieceZone) (margin : ℝ) (p : Point3) : Prop :=
  inZoneXY z p ∧ z.zBottom - margin ≤ p.z ∧ p.z ≤ z.zTop + margin

/-- Отрезок [p0, p1] пересекает опасную область заготовки.
    Реальная семантика: существует точка отрезка, попадающая в опасную
    область dangerZone. Согласовано с distSafe (отрицание dangerZone). -/
def segIntersectsZone (z : WorkpieceZone) (margin : ℝ) (p0 p1 : Point3) : Prop :=
  ∃ t : ℝ, 0 ≤ t ∧ t ≤ 1 ∧ dangerZone z margin (Point3.lerp p0 p1 t)

/-- Точка выше безопасной высоты над зоной: z ≥ zTop + margin. -/
def topClearance (z : WorkpieceZone) (margin : ℝ) (p : Point3) : Prop :=
  z.zTop + margin ≤ p.z

/-- Быстрый ход на безопасной высоте: обе концевые точки выше зоны,
    следовательно траектория G00 не пересекает заготовку (для горизонтального
    хода над zTop при margin ≥ 0). -/
def rapidSafe (z : WorkpieceZone) (margin : ℝ) (p0 p1 : Point3) : Prop :=
  topClearance z margin p0 ∧ topClearance z margin p1

/-- Точка безопасна: вне опасной области dangerZone (заготовка + margin). -/
def distSafe (z : WorkpieceZone) (margin : ℝ) (p : Point3) : Prop :=
  ¬ dangerZone z margin p

end Cnc
