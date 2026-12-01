# Архітектура AI-агента build-engineer

## 1. Які проблеми вирішує агент

`build-engineer` знижує ручну складність створення та перевірки TypeScript/npm проєкту:

- формує відтворюваний scaffold для проєкту `hello`;
- налаштовує збірку `tsc`, npm scripts і юніт-тестування Vitest;
- забезпечує кросплатформні перевірки через `ci.sh` та `ci.bat`;
- створює GitHub Actions workflow для Ubuntu, Windows і macOS;
- уникає повторного створення та випадкового перезаписування наявних файлів;
- перевіряє критерії готовності перед оголошенням успіху;
- зупиняє оркестрацію та показує причину у разі помилки.

## 2. Які skills використовує і за що вони відповідають

| Skill | Шлях | Відповідальність |
|---|---|---|
| `project-scaffold` | `.github/skills/project-scaffold/SKILL.md` | Створення структури проєкту, source-файлів `src/hello.ts`, `src/add.ts` і порожніх каталогів `tests/`, `docs/` |
| `build-and-test` | `.github/skills/build-and-test/SKILL.md` | Налаштування `package.json`, `package-lock.json`, `tsconfig.json`, Vitest-тесту, збірки та CI-скриптів |
| `github-actions` | `.github/skills/github-actions/SKILL.md` | Створення `.github/workflows/ci.yml` з matrix CI для трьох ОС і без прямих npm/node/tsc/vitest-команд у workflow |

## 3. Які commands доступні користувачу

| Command | Prompt-файл | Призначення |
|---|---|---|
| `git-init` | `.github/prompts/git-init.prompt.md` | Перевірка Git-репозиторію та налаштування `.gitignore` |
| `create-project` | `.github/prompts/create-project.prompt.md` | Створення scaffold проєкту та TypeScript source-файлів |
| `create-build` | `.github/prompts/create-build.prompt.md` | Налаштування збірки, тестів і кросплатформних CI-скриптів |
| `create-actions` | `.github/prompts/create-actions.prompt.md` | Створення GitHub Actions workflow |
| `check` | `.github/prompts/check.prompt.md` | Повна перевірка репозиторію і проєкту в режимі тільки читання |
| `init` | `.github/prompts/init.prompt.md` | Оркестрація всіх етапів у строгому порядку |

## 4. Передача даних між етапами

Основний потік даних та артефактів:

```text
project_name=hello
       |
       v
src/hello.ts + src/add.ts
       |
       v
package.json + package-lock.json + tsconfig.json + tests/basic.test.ts
       |
       v
ci.sh + ci.bat
       |
       v
.github/workflows/ci.yml
```

- Вхід `project_name=hello` визначає назву проєкту та очікувану структуру scaffold.
- З `src/` переходять TypeScript-файли до налаштування збірки та тестів.
- `package.json` і `tsconfig.json` задають npm scripts, залежності та параметри `tsc`.
- `ci.sh` і `ci.bat` отримують готову збірку й тестову конфігурацію для локальної перевірки.
- `ci.yml` викликає лише платформні CI-скрипти, а не конкретні команди npm/node/tsc/vitest напряму.

## 5. Як оркестратор init обробляє помилки

Оркестратор `init` виконує кроки строго послідовно:

1. `git-init`.
2. `create-project`.
3. `create-build`.
4. `create-actions`.
5. `check`.

Після кожного кроку перевіряється результат. Якщо з’являється помилка, конфлікт або невідомий стан:

- оркестратор зупиняється;
- наступні кроки не запускаються;
- у звіт включаються номер кроку, точна причина та дія для виправлення;
- загальний успіх не оголошується;
- успіх допустимий тільки після отримання статусу `PASSED` від `check`.

Повторний запуск не має руйнувати чи дублювати наявні файли. Ідемпотентні перевірки дозволяють пропускати або залишати без змін коректно створені артефакти.

## 6. Таблиця відповідності файлів ролям

| Роль | Розташування | Призначення |
|---|---|---|
| Agent | `.github/agents/` | Визначає persona, області відповідальності, tools і правила безпеки build-engineer |
| Skills | `.github/skills/` | Розкривають окремі сценарії scaffold, build/test і GitHub Actions |
| Commands | `.github/prompts/` | Надають prompt-файли для окремих дій і оркестрації `init` |

Основні файли агентної конфігурації:

- Agent: `.github/agents/build-engineer.agent.md`
- Skills: `.github/skills/project-scaffold/SKILL.md`, `.github/skills/build-and-test/SKILL.md`, `.github/skills/github-actions/SKILL.md`
- Commands: `.github/prompts/git-init.prompt.md`, `.github/prompts/create-project.prompt.md`, `.github/prompts/create-build.prompt.md`, `.github/prompts/create-actions.prompt.md`, `.github/prompts/check.prompt.md`, `.github/prompts/init.prompt.md`

## 7. Формат VS Code Copilot

У проєкті використано формат **VS Code Copilot**:

- custom agents у `.agent.md` для ролі `build-engineer`;
- prompt files у `.prompt.md` для commands;
- agent skills у `SKILL.md` для модульних workflow-доменів.
