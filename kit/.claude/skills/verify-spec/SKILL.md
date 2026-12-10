---
name: verify-spec
description: Только проверка — прогоняет Definition of Done одной спеки через субагента dod-verifier на текущем состоянии кода и выдаёт отчёт. Ничего не исправляет, не коммитит и не мёржит.
argument-hint: <область> <NN>
disable-model-invocation: true
allowed-tools: Read Glob Grep Bash(git status *) Bash(git log *) Bash(git branch *) Bash(git rev-parse *)
---

# /verify-spec $ARGUMENTS

## Состояние репозитория
- Текущая ветка: !`git branch --show-current`
- HEAD: !`git rev-parse --short HEAD`
- Рабочее дерево: !`git status --porcelain`

## Шаги
1. Найти спеку `_agenticdev/specs/$0/$1-*.md`. Нет файла — стоп.
2. Если в рабочем дереве есть незакоммиченные изменения — предупредить, что проверяется не закоммиченное состояние, и спросить, продолжать ли.
3. Вызвать субагента `dod-verifier` со спекой и SHA.
4. Показать его отчёт как есть: вердикт, таблица `DoD-N · PASS/FAIL/BLOCKED · доказательство`, итоговое состояние системы.
5. Для каждого FAIL — одна строка с гипотезой, где искать причину. Не исправлять.

## Правила
- Не менять файлы, не коммитить, не мёржить.
- Не записывать отчёт в спеку — это делает только `/finish-spec`.
