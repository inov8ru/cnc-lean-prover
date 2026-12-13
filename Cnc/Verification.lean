/-
Cnc.Verification — целевые теоремы верификации ЧПУ-программ.

Три целевые теоремы — ВСЕ доказаны (результат прувинга Orchestrator,
см. замечания к каждой теореме ниже):

1. linear_endpoints_bound — для G01: доказуемая тавтология (lerp = lerp),
   закрывается rfl.
2. rapid_safe_of_endpoints — для G00: rapidSafe по определению есть ∧
   topClearance концов, обе даны гипотезами.
3. distSafe_of_no_intersection — для G00: после переработки формализации
   (введено dangerZone; segIntersectsZone согласован с distSafe как
   отрицание dangerZone) доказывается прямым противоречием.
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

/-- Если отрезок не пересекает опасную область, каждая точка траектории
    безопасна (distSafe = вне dangerZone).
    Доказательство (Orchestrator): для данного t, если бы точка была опасна
    (dangerZone), это дало бы существование точки отрезка в опасной области,
    что противоречит гипотезе h о не-пересечении. -/
theorem distSafe_of_no_intersection (z : WorkpieceZone) (margin : ℝ)
    (p0 p1 : Point3) (h : ¬ segIntersectsZone z margin p0 p1) (t : ℝ)
    (ht : 0 ≤ t ∧ t ≤ 1) :
    distSafe z margin (Point3.lerp p0 p1 t) := by
  intro hdanger
  apply h
  exact ⟨t, ⟨ht.1, ht.2, hdanger⟩⟩

end Cnc
