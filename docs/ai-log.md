1. Створи файл .github/agents/build-engineer.agent.md з YAML frontmatter
(description, tools) і розділами:
1. Роль: build engineer для TypeScript/npm проєктів.
2. Область відповідальності: scaffold, збірка, юніт-тести, CI.
3. Доступні skills: project-scaffold, build-and-test, github-actions (з шляхами).
4. Доступні commands: git-init, create-project, create-build, create-actions,
   check, init (з коротким описом).
5. Правила роботи з файлами: ніколи не перезаписувати наявні файли без
   перевірки; ідемпотентність (повторний запуск не дублює вміст); показувати
   diff/список змін перед завершенням.
6. Заборонені дії: видалення файлів, git push --force, переписування історії,
   зміна захисту гілок, робота з секретами/токенами, публікація даних.
7. Порядок роботи.
8. Критерії успішного завершення: існує dist/hello.js (результат tsc) і node dist/hello.js друкує Hello, World!; тест BasicAddition (Vitest) проходить; ci.yml містить ubuntu/windows/macos і лише викликає ci.sh/ci.bat; node_modules/ і dist/ не під Git; check завершується без помилок.
9. Поведінка при помилці: зупинитись, показати причину, не вважати роботу успішною.

2. Створи .github/skills/project-scaffold/SKILL.md.
Frontmatter: name: project-scaffold, description (коли застосовувати).
Вхід: language=TypeScript, project_name=hello.
Вихід: src/hello.ts (друкує "Hello, World!" і використовує add), src/add.ts
(export function add(a: number, b: number): number), порожні каталоги tests/
та docs/, README (якщо немає).
Правила: не перезаписувати наявні файли; якщо файл існує і відрізняється, повідомити.
Перевірки: src/hello.ts існує; вказана команда запуску (npm run build, потім
node dist/hello.js). Типова помилка: файл вже існує з іншим вмістом.
Додай приклад входу та очікуваного результату.

3. Створи .github/skills/build-and-test/SKILL.md.
Frontmatter: name: build-and-test, description (коли застосовувати).
Вхід: наявні src/hello.ts, src/add.ts.
Вихід: package.json (name hello, version 1.0.0, private true, scripts: build = tsc,
start = node dist/hello.js, test = vitest run; devDependencies: typescript, vitest, @types/node),
tsconfig.json (target ES2020, module commonjs, strict true, rootDir src, outDir dist,
include ["src"], types ["node"]), tests/basic.test.ts з тестом BasicAddition
(import { describe, it, expect } from "vitest"; expect(add(2, 3)).toBe(5)),
package-lock.json (згенерувати командою npm install), скрипти ci.sh (bash, set -euo pipefail)
і ci.bat: npm ci (або npm install, якщо package-lock.json відсутній), npm run build,
npm test. Результат збірки tsc лежить у dist/. ci.sh має бути виконуваним
(git update-index --chmod=+x). У ci.bat кожну команду npm викликати через call і
після кожної перевіряти %errorlevel%, завершуючись з ненульовим кодом при помилці.
Перевірки: Vitest показує BasicAddition passed; tsc завершується без помилок; існує
dist/hello.js і node dist/hello.js друкує Hello, World!. Типові помилки: node/npm
не знайдено; відсутній package-lock.json для npm ci; помилки типів у tsc; у ci.bat
забули call перед npm (скрипт обривається після першої команди).
Ідемпотентність: не дублювати поля в package.json.
Додай приклад входу та очікуваного результату.

4. Створи .github/skills/github-actions/SKILL.md.
Frontmatter: name: github-actions, description (коли застосовувати).
Вихід: .github/workflows/ci.yml: тригери push і pull_request на develop та master;
одна job з matrix os: [ubuntu-latest, windows-latest, macos-latest], fail-fast: false;
кроки: checkout, actions/setup-node@v4 з node-version: "20", запуск ./ci.sh (не Windows, shell: bash) або ci.bat (Windows, shell: cmd),
upload-artifact з dist/ (actions/upload-artifact@v4, унікальне ім'я hello-${{ matrix.os }},
if-no-files-found: error). ВАЖЛИВО: у кроках run файлу ci.yml НЕ має бути команд npm/node/tsc/vitest напряму,
лише запуск ci.sh/ci.bat. Без секретів.
Перевірки: YAML валідний (python -c "import yaml..." або actionlint, якщо є);
у файлі є три ОС; немає слів token/password/secret.
Типова помилка: ci.sh без прав на виконання.
Додай приклад входу та очікуваного результату.

5. Створи .github/prompts/git-init.prompt.md.
Frontmatter: description, agent: build-engineer.
Розділи: Передумови, Дії, Очікувані файли, Команди перевірки, Повідомлення про помилку, Ідемпотентність.
Дії: перевірити, що поточний каталог є git-репозиторієм (git rev-parse); створити .gitignore або ДОПОВНИТИ його без дублів рядками build/, dist/, out/, .vs/, node_modules/, coverage/, *.tsbuildinfo, .env, *.pem, *.key; показати git status.
Нічого не видаляти.

6. Створи .github/prompts/create-project.prompt.md.
Frontmatter: description, agent: build-engineer.
Розділи: Передумови (git-репозиторій), Дії (виконати інструкції зі skill .github/skills/project-scaffold/SKILL.md з language=TypeScript, project_name=hello), Очікувані файли (src/hello.ts, src/add.ts), Команди перевірки (src/hello.ts існує), Повідомлення про помилку, Ідемпотентність.

7. Створи .github/prompts/create-build.prompt.md.
Frontmatter: description, agent: build-engineer.
Розділи: Передумови (є src/hello.ts, src/add.ts), Дії (виконати skill .github/skills/build-and-test/SKILL.md), Очікувані файли (package.json, package-lock.json, tsconfig.json, tests/basic.test.ts, ci.sh, ci.bat), Команди перевірки, Повідомлення про помилку, Ідемпотентність.

8. Створи .github/prompts/create-actions.prompt.md.
Frontmatter: description, agent: build-engineer.
Розділи: Передумови (є ci.sh і ci.bat), Дії (виконати skill .github/skills/github-actions/SKILL.md), Очікувані файли (.github/workflows/ci.yml), Команди перевірки (валідність YAML, три ОС, виклик лише ci.sh/ci.bat), Повідомлення про помилку, Ідемпотентність.

9. Створи .github/prompts/check.prompt.md.
Frontmatter: description, agent: build-engineer.
Режим: ТІЛЬКИ ЧИТАННЯ. Не створювати і не змінювати файли проєкту (тимчасові каталоги node_modules/, dist/ дозволені, вони в .gitignore).
Виконати перевірки і вивести таблицю PASS/FAIL:
1. Існують .github/agents/build-engineer.agent.md і три SKILL.md.
2. Кожен skill має розділи Вхід, Вихід, Перевірки.
3. Існують src/hello.ts, src/add.ts, tests/basic.test.ts, package.json, package-lock.json, tsconfig.json, ci.sh, ci.bat.
4. npm ci (або npm install, якщо немає package-lock.json) і npm run build (tsc) проходять.
5. npm test: BasicAddition passed.
6. Існує dist/hello.js і node dist/hello.js друкує Hello, World!.
7. ci.yml: валідний YAML, містить ubuntu-latest, windows-latest, macos-latest, у кроках run викликає лише ci.sh/ci.bat (без прямих команд npm/node/tsc/vitest).
8. git ls-files не містить build/, dist/, node_modules/, .env, *.key, *.pem.
9. .gitignore містить build/, dist/ і node_modules/.
Якщо є хоча б один FAIL: вказати який саме і завершити зі статусом FAILED. Якщо все PASS: статус PASSED.
Додай розділи: Передумови, Повідомлення про помилку.

10. Створи .github/prompts/init.prompt.md.
Frontmatter: description, agent: build-engineer.
Ти оркестратор. Виконуй кроки СТРОГО по порядку, читаючи і виконуючи інструкції з файлів:
1. .github/prompts/git-init.prompt.md
2. .github/prompts/create-project.prompt.md
3. .github/prompts/create-build.prompt.md
4. .github/prompts/create-actions.prompt.md
5. .github/prompts/check.prompt.md
Після кожного кроку перевіряй результат. Якщо крок завершився помилкою: ЗУПИНИСЬ, не виконуй наступні, виведи звіт (який крок, причина, що виправити). Не оголошуй успіх без PASSED від check.
Повторний запуск не повинен руйнувати чи дублювати наявні файли.
У кінці виведи таблицю: крок, статус, створені/змінені файли.
Додай розділи: Передумови, Очікувані файли, Повідомлення про помилку.

11. Онови README.md (зараз там лише назва репозиторія, збережи її): ПІП [Парфенюк Анастасія Ігорівна], група [КІ-405], варіант 6 (TypeScript, npm scripts, Vitest), короткий опис проєкту, розділ "Запуск агента": відкрити папку у VS Code, відкрити Copilot Chat, вибрати агента build-engineer, виконати /init. Додай список commands.

12. Створи docs/architecture.md з розділами:
1. Які проблеми вирішує агент.
2. Які skills використовує і за що вони відповідають.
3. Які commands доступні користувачу.
4. Які дані передаються між етапами (project_name -> src/ -> package.json/tsconfig.json -> ci.sh/ci.bat -> ci.yml).
5. Як оркестратор init обробляє помилки.
6. Таблиця відповідності файлів ролям: agent -> .github/agents/, skills -> .github/skills/, commands -> .github/prompts/.
7. Примітка, що використано формат VS Code Copilot (custom agents, prompt files, agent skills).

13. Follow instructions in #prompt:init.prompt.md

14. Follow instructions in #prompt:init.prompt.md with these arguments: дав таку помилку: Причина: команда git update-index --chmod=+x ci.sh для нового, невідстежуваного файла завершилася помилкою: cannot add to the index - missing --add option.
Що виправити: виконати git update-index --add --chmod=+x ci.sh, потім повторно перевірити збірку, тест і вивід програми.
Статус: FAILED

. Проаналізуй причину і виправ ІНСТРУКЦІЇ в .github/skills/[...] або .github/prompts/[...], щоб агент генерував правильно. Не правь згенеровані файли напряму.

15. Follow instructions in #prompt:check.prompt.md

16. Follow instructions in #prompt:init.prompt.md with these arguments: дав таку помилку: | 1 | Наявність agent і skills | PASS |
| 2 | Обов’язкові розділи skills | PASS |
| 3 | Наявність усіх required-файлів проєкту | PASS |
| 4 | npm ci та збірка tsc | PASS |
| 5 | Vitest і тест BasicAddition | PASS |
| 6 | Точний вивід Hello, World! | PASS |
| 7 | Валідність GitHub Actions workflow | FAIL |
| 8 | Відстежені build/dist/node_modules/secrets | PASS |
| 9 | Правила .gitignore | PASS |

Причина пункту 7: відсутній файл .github/workflows/ci.yml.

Проаналізуй причину і виправ ІНСТРУКЦІЇ в .github/skills/[...] або .github/prompts/[...], щоб агент генерував правильно. Не правь згенеровані файли напряму.

17. Follow instructions in #prompt:check.prompt.md

18. Після виклику агента /check я отримала таку помилку:

 1 | Наявність agent і skills | PASS |
| 2 | Обов’язкові розділи skills | PASS |
| 3 | Наявність усіх required-файлів проєкту | PASS |
| 4 | npm ci та збірка tsc | PASS |
| 5 | Vitest і тест BasicAddition | PASS |
| 6 | Точний вивід Hello, World! | PASS |
| 7 | Валідність GitHub Actions workflow | FAIL |
| 8 | Відстежені build/dist/node_modules/secrets | PASS |
| 9 | Правила .gitignore | PASS |

Причина пункту 7: відсутній файл .github/workflows/ci.yml.

Виправ її будь ласка

19. Follow instructions in #prompt:check.prompt.md

20. Створи docs/usage.md: точні команди запуску агента (VS Code, Copilot Chat, агент build-engineer, /init, /check), локальної збірки і перевірки (./ci.sh на Linux/macOS, ci.bat на Windows), запуску hello (node dist/hello.js), запуску тестів (npm test), окремої збірки TypeScript (npm run build).

21. # Виконуйте по черзі в корені репозиторію. Якщо git status показує інші файли проєкту, створені Copilot, додайте і їх.
# Тимчасові каталоги збірки (див. .gitignore) не додавайте.
git add src tests package.json package-lock.json tsconfig.json
git commit -m "feat: hello world with Vitest"
