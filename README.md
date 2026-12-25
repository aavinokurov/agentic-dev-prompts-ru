# Agentic Dev Prompts (RU)

Библиотека промптов и готовых файлов для **spec-driven разработки с Claude Code**. Подходит для любого стека и архитектуры: монолит, модульный монолит, сервисы, библиотека, CLI, фронтенд; новый проект или существующий код.

Одна спека — одна подфича — одна feature-ветка. **В конце каждой фичи Claude сам проверяет код по Definition of Done**: поднимает систему, выполняет команды, HTTP-запросы и действия в браузере, при провале ищет первопричину, чинит и перепроверяет весь DoD. В ручном режиме человек принимает три решения — спека, план, merge. На **автопилоте** (`/auto-spec`) гейтов нет: Claude сам решает всё, кроме закрытого списка эскалаций (деление спеки, правка архитектурных правил, расширение Scope и т. п.), а человек читает итог и сливает. `/run-specs` ведёт несколько спек **параллельно** — каждую в своём git worktree фоновым сабагентом.

## Флоу

```
00 Quick start        сразу скиллы и субагенты: kit + один промпт подготовки + пробный прогон
00 Existing project   маршрут для уже существующего кода: что из 01–05 и как применить
01 Discovery          интервью → PROJECT.md → проверка рамок → PLAN.md
02 Foundation         каркас / базовая линия → CLAUDE.md (Команды!) → SELFCHECK.md и пробный прогон
03 Way of working     WOW.md + шаблон спеки + SPEC-GUIDE.md + тест лимитов документов
04 Spec backlog       этап плана → спеки-заготовки по областям → ревью бэклога
05 First specs        1–2 спеки вручную: спека → план → реализация → самопроверка → merge
06 Agents             dod-verifier · spec-compliance-reviewer · integration-smoke-tester
07 Skills             /new-spec · /start-spec · /finish-spec · /auto-spec · /verify-spec · /run-specs
08 Daily loop         /run-specs волной или /auto-spec для знакомого, по шагам для нового
09 Release validation исследовательский проход · ключевой сценарий как тест · отказ · аудит правил
10 Next feature       план реализован, нужна новая фича: маленькая · большая · особые случаи
```

### Цикл одной спеки

```
/new-spec (репетиция DoD) ──► ГЕЙТ 1: спека и DoD ──► /start-spec ──► ГЕЙТ 2: план
                                                          │
   ┌──────────────────────────── /finish-spec ◄───────────┘
   │  DEVELOP → BUILD (сборка, линтер, тесты)
   │  REHEARSAL: Claude сам проходит DoD; ошибки спеки — одной правкой
   │  SELF-TEST: dod-verifier выполняет каждый DoD-пункт на живой системе
   │     FAIL → первопричина → исправление → ВЕСЬ DoD заново (≤ 3 итераций)
   │  REVIEW: spec-compliance-reviewer (спека + архитектурные правила) · /code-review (баги)
   │  Отчёт о проверке → в спеку
   └► ГЕЙТ 3: человек подтверждает merge ──► Done ──► merge --no-ff ──► ветка удалена
```

### Автопилот и волна

```
/run-specs ── таблица готовых спек ──► человек выбирает волну
   ├─ раннер /auto-spec <обл> <NN>  (фоновый сабагент, свой worktree) ─┐
   ├─ раннер /auto-spec …                                            ├─ гейтов нет; система и браузер —
   └─ раннер /auto-spec …                                            ┘  общий стенд под блокировкой
   «Нужно решение» (эскалация) ──► вопрос человеку ──► ответ раннеру
   итог волны: PR или ветки, решения без человека, правки спеки ──► человек сливает ──► «дальше»
```

Правила автопилота — в одном файле `_agenticdev/AUTOPILOT.md`: что заменяет каждый гейт, закрытый список эскалаций, слияние с базой при конфликте, какие спеки можно вести одновременно (одна на область, одна со сменой схемы хранилища).

## Как пользоваться

Работа делится на две части: разовый **вход** — один раз на проект — и **рабочий цикл**, который повторяется для каждой фичи.

```
                ┌─ A. Новый проект, полный путь:  01 → 02 → 03 → 04 → 05 → 06 → 07
ВХОД (разово) ──┼─ B. Существующий проект:        00 Existing project (ведёт по 01–05)
                └─ C. Быстрый старт:              00 Quick start
                                     │
                                     ▼
            ┌──────────── РАБОЧИЙ ЦИКЛ (каждая фича) ────────────┐
            │  новая работа → размер? (10.1)                     │
            │     маленькая → /auto-spec или /run-specs          │
            │     большая  → 10.2: PROJECT/PLAN → бэклог → спеки │
            │     особая   → 10.3: новая область / change / fix  │
            │  каждая спека: ГЕЙТ 1 спека → ГЕЙТ 2 план →        │
            │     самопроверка DoD + ревью → ГЕЙТ 3 merge        │
            └────────────────────────────────────────────────────┘
                                     │
            ПЕРИОДИЧЕСКИ: 09 — перед релизом или после крупной фичи
```

### 1. Вход: выбрать один путь

| Ситуация | Путь | Зачем |
|---|---|---|
| Новый проект, хотите понимать каждый артефакт | **A** — этапы 01 → 07 по порядку | Всё создаётся осознанно; на этапе 05 видно, из чего состоит цикл. На этапах 03, 06, 07 Claude генерирует те же файлы, что лежат в `kit/`, — можно скопировать их вместо генерации |
| Код уже есть | **B** — [00 Existing project](prompts/00-existing-project/01-adopt.md) | Описать текущее состояние, зафиксировать известные падения, обезопасить самопроверку |
| Хотите начать разрабатывать сразу | **C** — [00 Quick start](prompts/00-quick-start/01-quick-start.md) | Минимум, без которого скиллы не работают; остальное добирается позже |

На любом пути нельзя пропускать раздел **«Команды»** в CLAUDE.md, **`_agenticdev/SELFCHECK.md`** и пробный прогон самопроверки ([02.4](prompts/02-foundation/04-self-test-setup.md)): на них держится самотестирование.

Готовые файлы ставятся в проект одной командой (`-n` не перезаписывает существующие):

```bash
cp -Rn kit/. /путь/к/проекту/
```

### 2. Рабочий цикл: каждая фича

1. **Определить размер** — первый промпт [10.1](prompts/10-next-feature/01-small-feature.md): Claude скажет, одна это спека или больше.
2. **Провести спеку:** несколько готовых — `/run-specs` (волна параллельно); одна знакомая — `/auto-spec <область> <NN>`; новый или рискованный паттерн — по шагам `/new-spec` → `/start-spec` → `/finish-spec` ([08](prompts/08-daily-loop/01-run-specs.md)).
3. **Ваши решения.** На автопилоте — выбор волны, ответы на эскалации и merge по итогу. В ручном режиме — три гейта:
   - **Гейт 1** — спека: описывает функциональность, а не перечень кода? Каждый пункт DoD — проверка снаружи с наблюдаемым результатом и результатом репетиции?
   - **Гейт 2** — план: не выходит ли за Scope?
   - **Гейт 3** — отчёт о проверке и ревью: подтвердить merge.
4. **Push main.**

Всё между гейтами делает Claude: реализацию, тесты, самопроверку с исправлениями, ревью.

### 3. Периодически

- **Перед релизом или после крупной фичи** — [этап 09](prompts/09-release-validation/01-exploratory-report.md): исследовательский проход, ключевой сценарий как тест, отказы, аудит правил. Каждая находка — спека `fix-<slug>`, а не быстрый патч.
- **Ревью пропустило ошибку** — допишите правило в «Архитектурные правила» PROJECT.md: ревьюер проверяет только записанное.
- **Одна и та же проблема повторяется в спеках** — исправьте файл, который её порождает: шаблон, SPEC-GUIDE.md, скилл или агент ([04.2, шаг 5](prompts/04-spec-backlog/02-review-backlog.md)). Частное правило в WOW.md ничего не меняет.

### 4. Правила работы с промптами

- **Одна спека — одна свежая сессия или один раннер:** `/clear`, `/rename <область>-<NN>`; волну ведёт отдельная сессия `/run-specs` в auto mode.
- **Plan mode** — для всего, что планирует: интервью, PLAN.md, бэклог, план спеки. Длинные промпты — через `Ctrl+G`.
- **Плейсхолдеры** `<…>` заполняйте конкретикой: чем точнее «Уже решено» и «Вне рамок», тем меньше лишних вопросов и кода.
- **Пробел нашёлся в плане — правьте спеку, а не промпт.** Поправка в промпте забудется, в спеке — останется.
- **Отказ скилла не обходите:** он говорит, что сделать (`/new-spec`, закрыть зависимость), — сделайте и повторите.
- **BLOCKED — проблема окружения, а не повод для ручного «ок»:** чините окружение и прогоняйте весь DoD заново.

## Этапы и файлы

| # | Этап | Файл |
|---|---|---|
| 00 | **Быстрый старт: сразу скиллы и субагенты** | [prompts/00-quick-start/01-quick-start.md](prompts/00-quick-start/01-quick-start.md) |
| 00 | **Перевести существующий проект на флоу** | [prompts/00-existing-project/01-adopt.md](prompts/00-existing-project/01-adopt.md) |
| 01.1 | Интервью: новый проект | [prompts/01-discovery/01-interview-new-project.md](prompts/01-discovery/01-interview-new-project.md) |
| 01.2 | Интервью: существующий проект | [prompts/01-discovery/02-interview-existing-project.md](prompts/01-discovery/02-interview-existing-project.md) |
| 01.3 | Уточнить и проверить PROJECT.md | [prompts/01-discovery/03-refine-and-validate-project.md](prompts/01-discovery/03-refine-and-validate-project.md) |
| 01.4 | Поэтапный PLAN.md (новый / существующий проект) | [prompts/01-discovery/04-create-plan.md](prompts/01-discovery/04-create-plan.md) |
| 02.1 | Каркас / базовая линия / инфраструктура | [prompts/02-foundation/01-skeleton-or-baseline.md](prompts/02-foundation/01-skeleton-or-baseline.md) |
| 02.2 | Сверить шаг с планом и закоммитить | [prompts/02-foundation/02-review-and-commit-step.md](prompts/02-foundation/02-review-and-commit-step.md) |
| 02.3 | CLAUDE.md, который работает | [prompts/02-foundation/03-claude-md.md](prompts/02-foundation/03-claude-md.md) |
| 02.4 | **Подготовка к самотестированию** | [prompts/02-foundation/04-self-test-setup.md](prompts/02-foundation/04-self-test-setup.md) |
| 03.1 | Way of Working | [prompts/03-way-of-working/01-wow.md](prompts/03-way-of-working/01-wow.md) |
| 03.2 | Шаблон спеки, SPEC-GUIDE.md и ссылки из CLAUDE.md | [prompts/03-way-of-working/02-spec-template-and-import.md](prompts/03-way-of-working/02-spec-template-and-import.md) |
| 04.1 | Разбить этап на бэклог спек | [prompts/04-spec-backlog/01-breakdown-into-specs.md](prompts/04-spec-backlog/01-breakdown-into-specs.md) |
| 04.2 | Ревью бэклога | [prompts/04-spec-backlog/02-review-backlog.md](prompts/04-spec-backlog/02-review-backlog.md) |
| 05.1 | Из заготовки в спеку | [prompts/05-first-specs-by-hand/01-write-spec.md](prompts/05-first-specs-by-hand/01-write-spec.md) |
| 05.2 | Разработка спеки | [prompts/05-first-specs-by-hand/02-develop-spec.md](prompts/05-first-specs-by-hand/02-develop-spec.md) |
| 05.3 | **Самопроверка по DoD и merge** | [prompts/05-first-specs-by-hand/03-self-verify-and-merge.md](prompts/05-first-specs-by-hand/03-self-verify-and-merge.md) |
| 06.1 | **Субагент dod-verifier** | [prompts/06-agents/01-dod-verifier.md](prompts/06-agents/01-dod-verifier.md) |
| 06.2 | Субагент spec-compliance-reviewer | [prompts/06-agents/02-spec-compliance-reviewer.md](prompts/06-agents/02-spec-compliance-reviewer.md) |
| 06.3 | Субагент integration-smoke-tester | [prompts/06-agents/03-integration-smoke-tester.md](prompts/06-agents/03-integration-smoke-tester.md) |
| 07.1 | Скилл /new-spec | [prompts/07-skills/01-new-spec.md](prompts/07-skills/01-new-spec.md) |
| 07.2 | Скилл /start-spec | [prompts/07-skills/02-start-spec.md](prompts/07-skills/02-start-spec.md) |
| 07.3 | **Скилл /finish-spec с самотестированием** | [prompts/07-skills/03-finish-spec.md](prompts/07-skills/03-finish-spec.md) |
| 07.4 | **Скилл /auto-spec и правила автопилота** | [prompts/07-skills/04-auto-spec.md](prompts/07-skills/04-auto-spec.md) |
| 07.5 | **Скилл /verify-spec** | [prompts/07-skills/05-verify-spec.md](prompts/07-skills/05-verify-spec.md) |
| 07.6 | **Скилл /run-specs: волна спек параллельно** | [prompts/07-skills/06-run-specs.md](prompts/07-skills/06-run-specs.md) |
| 08 | Ежедневный цикл | [prompts/08-daily-loop/01-run-specs.md](prompts/08-daily-loop/01-run-specs.md) |
| 09.1 | Пройти как пользователь: только отчёт | [prompts/09-release-validation/01-exploratory-report.md](prompts/09-release-validation/01-exploratory-report.md) |
| 09.2 | Ключевой сценарий как тест | [prompts/09-release-validation/02-e2e-journey-as-test.md](prompts/09-release-validation/02-e2e-journey-as-test.md) |
| 09.3 | Один отказ — намеренно | [prompts/09-release-validation/03-failure-scenario.md](prompts/09-release-validation/03-failure-scenario.md) |
| 09.4 | Аудит правил с цитатами | [prompts/09-release-validation/04-rules-audit.md](prompts/09-release-validation/04-rules-audit.md) |
| 10.1 | **Следующая фича: маленькая** | [prompts/10-next-feature/01-small-feature.md](prompts/10-next-feature/01-small-feature.md) |
| 10.2 | **Следующая фича: большая** | [prompts/10-next-feature/02-big-feature.md](prompts/10-next-feature/02-big-feature.md) |
| 10.3 | **Особые случаи: новая область, изменение Done-поведения, баг** | [prompts/10-next-feature/03-special-cases.md](prompts/10-next-feature/03-special-cases.md) |

Жирным — точки входа, самотестирование по DoD и работа после основного плана.

## Готовые файлы (`kit/`)

Структура `kit/` повторяет структуру целевого проекта.

| Файл | Что это |
|---|---|
| [kit/CLAUDE.md.example](kit/CLAUDE.md.example) | Структура CLAUDE.md до 60 строк: ссылки на файлы процесса, Команды, Соглашения, UI |
| [kit/_agenticdev/WOW.md](kit/_agenticdev/WOW.md) | Way of Working: принципы, размер документов, ветки, статусы, цикл из 10 шагов |
| [kit/_agenticdev/AUTOPILOT.md](kit/_agenticdev/AUTOPILOT.md) | Автопилот: что заменяет гейты, эскалации, worktree, слияние с базой, закрытие, волна |
| [kit/_agenticdev/SPEC-GUIDE.md](kit/_agenticdev/SPEC-GUIDE.md) | Что описывает спека (функциональность, а не код), каким должен быть DoD и как делить спеку |
| [kit/_agenticdev/SELFCHECK.md](kit/_agenticdev/SELFCHECK.md) | Заготовка: стенд, как Claude запускает, проверяет и останавливает систему |
| [kit/_agenticdev/templates/spec-template.md](kit/_agenticdev/templates/spec-template.md) | Шаблон спеки: Цель, Функциональность, Scope, Non-goals, DoD, Отчёт о проверке |
| [kit/_agenticdev/templates/PROJECT.template.md](kit/_agenticdev/templates/PROJECT.template.md) | Структура PROJECT.md: области, архитектурные правила, ключевой сценарий, сценарии отказов; как делить на файлы |
| [kit/.claude/skills/new-spec/SKILL.md](kit/.claude/skills/new-spec/SKILL.md) | `/new-spec` — создать/дописать спеку с исполнимым DoD |
| [kit/.claude/skills/start-spec/SKILL.md](kit/.claude/skills/start-spec/SKILL.md) | `/start-spec` — preflight, ветка, коммит спеки, план |
| [kit/.claude/skills/finish-spec/SKILL.md](kit/.claude/skills/finish-spec/SKILL.md) | `/finish-spec` — реализация, самопроверка, ревью, merge |
| [kit/.claude/skills/auto-spec/SKILL.md](kit/.claude/skills/auto-spec/SKILL.md) | `/auto-spec` — весь цикл без гейтов, вопросы только на эскалациях |
| [kit/.claude/skills/run-specs/SKILL.md](kit/.claude/skills/run-specs/SKILL.md) | `/run-specs` — волна спек параллельно: раннеры в worktree, эскалации, уборка |
| [kit/.claude/skills/verify-spec/SKILL.md](kit/.claude/skills/verify-spec/SKILL.md) | `/verify-spec` — только перепроверить DoD |
| [kit/.claude/agents/dod-verifier.md](kit/.claude/agents/dod-verifier.md) | Независимое выполнение DoD на живой системе |
| [kit/.claude/agents/spec-compliance-reviewer.md](kit/.claude/agents/spec-compliance-reviewer.md) | Ревью ветки по спеке и архитектурным правилам |
| [kit/.claude/agents/integration-smoke-tester.md](kit/.claude/agents/integration-smoke-tester.md) | Ключевой сценарий и сценарии отказов на всей системе |
| [kit/.claude/hooks/guard-git-merge.sh](kit/.claude/hooks/guard-git-merge.sh) | Hook: из `git merge` разрешены только слияние базы в feature-ветку и закрытие по AUTOPILOT.md |

## Definition of Done, который исполняет Claude

Самотестирование работает, только если каждый пункт DoD — исполнимая проверка:

```markdown
- [ ] DoD-3 · HTTP
  Шаги: `curl -sS -i http://localhost:8080/items/999`
  Ожидается: статус 404, тело содержит `"not found"`
- [ ] DoD-4 · UI
  Шаги: открыть http://localhost:3000/items, нажать «Добавить» у первого элемента
  Ожидается: счётчик в шапке увеличился на 1
```

- DoD проверяет функциональность **снаружи** — как её увидит пользователь или вызывающий код. «В классе X вызывается Y», «в выводе тестов есть имя файла», «grep не находит строку» — не DoD.
- Сборка, линтер и тесты — не пункты DoD: их выполняет цикл до проверки.
- «Работает», «корректно», «как ожидается» — не DoD. Пункт «вручную» допустим только с причиной. BLOCKED никогда не считается PASS.
- Каждый пункт **репетируется** дважды — при написании спеки и после реализации, до `dod-verifier`. Пункт, который проверяющий не может выполнить (меняет файлы репозитория, читает асинхронное состояние без ожидания, ждёт формата вывода), находится до кода, а не на третьей итерации.

## Документы не разрастаются

- **Каждый факт — в одном файле.** Статус — строка Status в спеке, зависимости — PLAN.md, команды — CLAUDE.md, запуск системы — SELFCHECK.md, правила — PROJECT.md. CLAUDE.md не копирует правила и не импортирует WOW.md: он загружается в каждую сессию.
- **Лимиты строк** (CLAUDE.md — 60, WOW.md и агенты — 80, скиллы — 100, спеки — 150, остальное — 120, строка — 160 символов) проверяет тест в команде «Тесты». Не помещается — файл делится по темам, спека — на две. «Отчёт о проверке» в лимит строк спеки не входит — это запись при закрытии; он пишется списком, а не таблицей, чтобы строки укладывались в 160 символов.
- **Типовые точки интеграции** (реестр пакетов, миграции, регистрация, навигация) перечислены в PROJECT.md: спека их не называет в Scope, а ревьюер принимает. Scope остаётся описанием поведения, а не списком файлов.
- **Лучших практик в документах нет.** Общие практики стека проверяют анализаторы и линтер в строгом режиме (этап 02.1) на каждой сборке, баги корректности ищет встроенный `/code-review` в цикле спеки. Находка ревью, повторившаяся во второй спеке, становится правилом линтера, архитектурным тестом или строкой CLAUDE.md — не абзацем «как писать хорошо».
- **Урок инцидента** исправляет то, что породило ошибку (шаблон, скилл, агент), а не добавляет в WOW.md частный случай.

## Плейсхолдеры

| Плейсхолдер | Значение |
|---|---|
| `<область>` | Модуль, сервис, пакет или слой — папка в `_agenticdev/specs/`. Для маленького проекта одна область, например `core` |
| `<NN>` | Номер спеки внутри области: `01`, `02`, … Не меняется после merge |
| `<slug>` | Короткое имя спеки латиницей: `list-items` |
| `<название шага>` | Название шага из PLAN.md |
| `<команда …>` | Команда из раздела «Команды» CLAUDE.md |

## Формат файлов промптов

Каждый файл — этап. Внутри шаги: **Где** (какая сессия и режим), **Что делает** (зачем и что получится) и сам промпт в блоке ```` ```text ````. Заполните `<плейсхолдеры>` и отправьте.

## Требования

- Claude Code с поддержкой проектных скиллов (`.claude/skills/`), субагентов (`.claude/agents/`), вложенных и фоновых сабагентов с `isolation: worktree` и hook'ов, встроенного скила `/code-review`; `jq` для hook'а.
- Для UI-проверок — браузерный инструмент: Playwright MCP (`claude mcp add playwright -s project -- npx -y @playwright/mcp@latest`) или Claude in Chrome (`/chrome`).
