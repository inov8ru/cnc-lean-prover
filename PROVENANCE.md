# PROVENANCE — происхождение изменений

Файл фиксирует, какой автор/модель внёс каждое изменение. Формат указан в
задаче: модель, файл, коммит.

## Скеффолдинг и сборка

| Файл / действие            | Автор        | Коммит | Примечание                          |
|----------------------------|--------------|--------|-------------------------------------|
| `lean-toolchain`           | Orchestrator | —      | `leanprover/lean4:v4.36.0`          |
| `lakefile.lean`            | Orchestrator | —      | package + `require mathlib @ v4.36.0`|
| `Cnc.lean`                 | Orchestrator | —      | агрегатор                           |
| `Cnc/Kinematics.lean`      | Orchestrator | —      | координатные системы               |
| `Cnc/GCode.lean`           | Orchestrator | —      | формализация G-кода                |
| `Cnc/Collision.lean`       | Orchestrator | —      | предикаты безопасности             |
| `Cnc/Verification.lean`    | Orchestrator | —      | целевые теоремы (со `sorry`)        |
| `lake exe cache get + build` | Orchestrator | —    | сборка успешна, 18260 jobs         |
| `.gitignore`               | Orchestrator | —      |                                    |
| `.github/workflows/ci.yml` | Orchestrator | —      | GitHub Actions: cache get + build  |
| `README.md`                | Orchestrator | —      |                                    |
| `PROVENANCE.md`            | Orchestrator | —      | этот файл                          |
| `git init`, ветки, PR      | Orchestrator | —      | см. раздел «Ветки/PR»              |

> Примечание: исходный отчёт subагента developer о создании модулей и сборке
> оказался недостоверным (каталог `Cnc/` был пуст). Файлы фактически создал
> и собрал Orchestrator (см. историю сессии). Тем не менее, замысел модулей
> и трёх целевых теорем задан Ильгизом в задаче.

## Доказательства (будущий этап)

Теоремы в `Cnc/Verification.lean` сейчас **не доказаны** (`sorry`). Закрытие
`sorry` будет отдельным этапом; авторы доказательств будут внесены сюда
после верификации сборкой.

## Ветки / PR

- Магистраль: `main`
- Рабочая ветка: `feature/scaffold`
- Инициатор: Orchestrator (по задаче Ильгиза)
- Репозиторий: `inov8ru/cnc-lean-prover` (публичный)

Формат сообщений коммитов: `scaffold: <файл> (<автор>)`.
