/-
Cnc.Kinematics — координатные системы ЧПУ.

Определяет точку в пространстве станка (Point3, в ℝ³), систему координат
заготовки (Frame, work offset) и преобразования между системами:
- toWorkpiece : переводит координаты станка в координаты заготовки;
- toMachine   : обратное преобразование (заготовка -> станок).

Модель-источник модуля: Orchestrator (аналитика) + локальная Qwen4-35B-A3B
(генерация кода, задание client). Доказательства целевых теорем — выполнены
(см. Cnc.Verification, статусы к каждой теореме).
-/

import Mathlib

namespace Cnc

/-- Точка в трёхмерном пространстве станка (мм).

    Замечание: `deriving Repr` здесь НЕ добавляем — поля типа ℝ предоставляют
    непроизводный (unsafe) Repr, из-за которого компилятор падает с
    "IR check failed / PANIC at LCNF.ExplicitBoxing" при сборке. -/
structure Point3 where
  x : ℝ
  y : ℝ
  z : ℝ

namespace Point3

/-- Скалярное произведение векторов (из начала координат в точку). -/
def dot (a b : Point3) : ℝ := a.x * b.x + a.y * b.y + a.z * b.z

/-- Линейная интерполяция между точками: lerp p0 p1 t = p0 + t·(p1 - p0). -/
def lerp (p0 p1 : Point3) (t : ℝ) : Point3 :=
  { x := p0.x + t * (p1.x - p0.x)
    y := p0.y + t * (p1.y - p0.y)
    z := p0.z + t * (p1.z - p0.z) }

end Point3

/-- Система координат заготовки (work offset): сдвиг начала координат станка. -/
structure Frame where
  origin : Point3           -- положение нуля заготовки в координатах станка

/-- Перевод точки из координат станка в координаты заготовки. -/
def Frame.toWorkpiece (f : Frame) (p : Point3) : Point3 :=
  { x := p.x - f.origin.x
    y := p.y - f.origin.y
    z := p.z - f.origin.z }

/-- Перевод точки из координат заготовки в координаты станка. -/
def Frame.toMachine (f : Frame) (p : Point3) : Point3 :=
  { x := p.x + f.origin.x
    y := p.y + f.origin.y
    z := p.z + f.origin.z }

end Cnc
