---
description: "Перевірити готовність агента та TypeScript/npm проєкту лише в режимі читання"
agent: build-engineer
---

# check

## Режим

**ТІЛЬКИ ЧИТАННЯ.**

Не створювати та не змінювати файли проєкту під час перевірки. Тимчасові каталоги `node_modules/` і `dist/` дозволені для виконання перевірок, якщо вони вже належать Git-ігнору.

Не виконувати команди, які змінюють вихідний код або конфігурацію. Не видаляти файли та каталоги.

## Передумови

- Поточний каталог має бути Git-репозиторієм.
- Для перевірки доступні оболонки Bash і Node/npm відповідно до середовища.
- Не запускати команди, які можуть перезаписати наявні проєктні файли.

## Перевірки

Виконати всі перевірки нижче та вивести таблицю статусів `PASS/FAIL`:

| № | Перевірка | Результат |
|---|---|---|
| 1 | Існують `.github/agents/build-engineer.agent.md` та три `.github/skills/*/SKILL.md`: `project-scaffold`, `build-and-test`, `github-actions` | PASS/FAIL |
| 2 | Кожен із трьох skills містить розділи `Вхід`, `Вихід`, `Перевірки` | PASS/FAIL |
| 3 | Існують `src/hello.ts`, `src/add.ts`, `tests/basic.test.ts`, `package.json`, `package-lock.json`, `tsconfig.json`, `ci.sh`, `ci.bat` | PASS/FAIL |
| 4 | `npm ci` проходить, або `npm install`, якщо `package-lock.json` відсутній; потім `npm run build`/`tsc` проходить без помилок | PASS/FAIL |
| 5 | `npm test` проходить і тест `BasicAddition` показаний як passed | PASS/FAIL |
| 6 | Існує `dist/hello.js`, а `node dist/hello.js` друкує рівно `Hello, World!` | PASS/FAIL |
| 7 | `.github/workflows/ci.yml` є валідним YAML і містить `ubuntu-latest`, `windows-latest`, `macos-latest`; у секціях `run` викликаються лише `ci.sh`/`ci.bat`, без прямих `npm`, `node`, `tsc`, `vitest` | PASS/FAIL |
| 8 | `git ls-files` не містить `build/`, `dist/`, `node_modules/`, `.env`, `*.key`, `*.pem` | PASS/FAIL |
| 9 | `.gitignore` містить правила `build/`, `dist/`, `node_modules/` | PASS/FAIL |

### Команди перевірки

```bash
git rev-parse --is-inside-work-tree

test -f .github/agents/build-engineer.agent.md
test -f .github/skills/project-scaffold/SKILL.md
test -f .github/skills/build-and-test/SKILL.md
test -f .github/skills/github-actions/SKILL.md

test -f src/hello.ts
test -f src/add.ts
test -f tests/basic.test.ts
test -f package.json
test -f package-lock.json
test -f tsconfig.json
test -f ci.sh
test -f ci.bat

if test -f package-lock.json; then npm ci; else npm install; fi
npm run build
npm test
node dist/hello.js

python -c "import yaml, pathlib; yaml.safe_load(pathlib.Path('.github/workflows/ci.yml').read_text())"

git ls-files
grep -nE '^(build/|dist/|node_modules/)$' .gitignore
```

Для перевірки вмісту skill-категорій і workflow читати відповідні файли без запису та аналізувати явно всі вказані ознаки.

## Формат завершення

Якщо хоча б одна перевірка має статус `FAIL`:

- Укрупнено вказати номер і назву кожного невдалого пункту.
- Завершити з статусом: `FAILED`.
- Не вважати перевірку успішною через частковий проходження.

Якщо всі дев’ять перевірок мають статус `PASS`:

- Вивести таблицю з усіма пунктами як `PASS`.
- Завершити з статусом: `PASSED`.

Приклад результату:

```text
| 1 | ... | PASS |
| 2 | ... | PASS |
...
| 9 | ... | PASS |

STATUS: PASSED
```

## Повідомлення про помилку

- Для кожного `FAIL` показати конкретну причину: відсутній файл, невдала команда, невірний вміст або помилку валідації.
- Для помилки виконання npm/node/tsc/vitest показати текст команди та ключовий вивід помилки.
- Для неправильного або невалідного YAML показати точну причину парсера/валідації.
- Для неігнорованого tracked-файлу показати відповідний шлях із `git ls-files`.
- Не змінювати жодних файлів для виправлення помилок у режимі перевірки.
