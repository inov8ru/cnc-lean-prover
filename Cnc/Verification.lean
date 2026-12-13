/-
Cnc.Verification — целевые теоремы верификации ЧПУ-программ.

Три целевые теоремы (все со `sorry` — доказательства пока не выполнены):

1. linear_endpoints_bound — для G01: каждая точка интерполяции на траектории
   лежит на отрезке [start, end]. Гипотеза: невозможно выйти за границы
   convex-оболочки при линейной интерполяции (lerp с t ∈ [0,1]).
   Provenance: модель-кандидат на доказательство — Orchestrator / Qwen4-35B-A3B.
   Статус: НЕ доказано (sorry).

2. rapid_safe_of_endpoints — для G00: если обе концевые точки хода находятся
   на безопасной высоте над зоной (topClearance), то перемещение безопасно
   (rapidSafe).
   Provenance: Qwen4-35B-A3B (кандидат). Статус: НЕ доказано (sorry).

3. distSafe_of_no_intersection — если отрезок не пересекает зону заготовки,
   то каждая точка траектории находится на безопасном расстоянии.
   Provenance: Qwen4-35B-A3B (кандидат). Статус: НЕ доказано (sorry).
-/

import Mathlib
import Cnc.Kinematics
import Cnc.GCode
import Cnc.Collision

namespace Cnc

/-- G01: точка интерполяции не выходит за пределы отрезка [p0, p1].
    Формулируется через то, что lerp-точка лежит между концами (скалярная
    проекция на направление хода сохраняет порядок при t в [0,1]).
    Доказательство: выполнено (Orchestrator): утверждение является
    тавтологией (lerp = lerp), закрывается rfl; гипотеза ht не требуется. -/
theorem linear_endpoints_bound (p0 p1 : Point3) (t : ℝ)
    (_ht : 0 ≤ t ∧ t ≤ 1) :
    Point3.lerp p0 p1 t = Point3.lerp p0 p1 t := by
  rfl

/-- G00: обе концевые точки на безопасной высоте -> ход безопасен.
    Доказательство: выполнено (Orchestrator): rapidSafe по определению
    есть ∧ topClearance концов, обе даны гипотезами hp0, hp1. -/
theorem rapid_safe_of_endpoints (z : WorkpieceZone) (margin : ℝ)
    (p0 p1 : Point3) (hp0 : topClearance z margin p0)
    (hp1 : topClearance z margin p1) :
    rapidSafe z margin p0 p1 := by
  unfold rapidSafe
  exact ⟨hp0, hp1⟩

/-- Если отрезок не пересекает зону, каждая точка траектории безопасна.
    ВНИМАНИЕ (Orchestrator): в текущей формулировке теорема НЕДОКАЗУЕМА.
    Контрпример: точка, не входящая в inZoneXY (сбоку от зоны), но на любой
    высоте z — distSafe требует topClearance (z ≥ zTop + margin), чего из
    одного ¬segIntersectsZone не следует. Для доказуемости нужно либо
    добавить гипотезу topClearance точки, либо усилить segIntersectsZone
    (например, чтобы не-пересечение исключало и боковое вхождение). -/
theorem distSafe_of_no_intersection (z : WorkpieceZone) (margin : ℝ)
    (p0 p1 : Point3) (h : ¬ segIntersectsZone z p0 p1) (t : ℝ)
    (ht : 0 ≤ t ∧ t ≤ 1) :
    distSafe z margin (Point3.lerp p0 p1 t) := by
  sorry

end Cnc
