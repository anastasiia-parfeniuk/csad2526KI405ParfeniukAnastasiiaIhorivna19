---
name: build-and-test
description: "Застосовувати для налаштування збірки TypeScript через tsc, юніт-тестів Vitest, npm scripts і кросплатформних ci.sh/ci.bat перевірок."
---

# Skill: build-and-test

## Вхід

Наявні source-файли:

- `src/hello.ts`
- `src/add.ts`

## Вихід

1. Створити або перевірити `package.json` із такими полями:

```json
{
  "name": "hello",
  "version": "1.0.0",
  "private": true,
  "scripts": {
    "build": "tsc",
    "start": "node dist/hello.js",
    "test": "vitest run"
  },
  "devDependencies": {
    "typescript": "",
    "vitest": "",
    "@types/node": ""
  }
}
```

Конкретні версії встановлюються через npm, але поля не мають дублюватися.

2. Створити або перевірити `tsconfig.json`:

```json
{
  "compilerOptions": {
    "target": "ES2020",
    "module": "commonjs",
    "strict": true,
    "rootDir": "src",
    "outDir": "dist",
    "types": ["node"]
  },
  "include": ["src"]
}
```

3. Створити `tests/basic.test.ts` з тестом `BasicAddition`:

```ts
import { describe, it, expect } from "vitest";
import { add } from "../src/add";

describe("BasicAddition", () => {
  it("adds two numbers", () => {
    expect(add(2, 3)).toBe(5);
  });
});
```

4. Згенерувати `package-lock.json` командою:

```bash
npm install
```

5. Створити `ci.sh` з Bash-початком і fail-fast поведінкою:

```bash
#!/usr/bin/env bash
set -euo pipefail

if [[ -f package-lock.json ]]; then
  npm ci
else
  npm install
fi
npm run build
npm test
```

Після створення встановити виконуваний біт у файловій системі та індексі Git:

```bash
chmod +x ci.sh
git update-index --add --chmod=+x ci.sh
```

Якщо файл уже відстежується, команда з `--add` також залишиться ідемпотентною. Для нового невідстежуваного файла без опції `--add` Git повертає помилку `missing --add option`.

6. Створити `ci.bat` з перевіркою кожної команди:

```bat
@echo off
setlocal

where npm >nul 2>nul
if errorlevel 1 (
  echo npm not found
  exit /b 1
)

if exist package-lock.json (
  call npm ci
) else (
  call npm install
)
if errorlevel 1 exit /b %errorlevel%

call npm run build
if errorlevel 1 exit /b %errorlevel%

call npm test
if errorlevel 1 exit /b %errorlevel%

exit /b 0
```

Кожну `npm`-команду в `ci.bat` обов’язково викликати через `call`, а одразу після неї перевіряти `%errorlevel%`.

## Правила

- Не перезаписувати наявні файли без попередньої перевірки їхнього вмісту.
- Якщо конфігураційний файл існує й містить потрібні значення, залишити його без змін.
- Не дублювати поля у `package.json`: зливати лише відсутні ключі та зберігати єдине значення для кожного script і devDependency.
- Повторний запуск має бути ідемпотентним.
- Результати TypeScript-збірки мають знаходитися в `dist/`.
- Не видаляти, не перебільшувати та не змінювати несуміжні файли.

## Перевірки

Усі перевірки мають завершуватися успішно:

```bash
npm test
npm run build
node dist/hello.js
```

Критерії:

- Vitest показує тест `BasicAddition` як `passed`.
- `tsc` завершується без помилок.
- Існує `dist/hello.js`.
- `node dist/hello.js` друкує `Hello, World!`.

## Типові помилки

- `node` або `npm` не знайдено: перевірити встановлення та змінну `PATH`; не вважати перевірку успішною.
- Відсутній `package-lock.json` для `npm ci`: використати `npm install`, якщо lock-файл справді відсутній, і після цього перевірити можливість повторного запуска через `npm ci`.
- Помилка типів у `tsc`: показати точний файл, рядок і повідомлення компілятора; виправити source або конфігурацію без unsafe обходів.
- У `ci.bat` забули `call` перед командою `npm`: скрипт може обірватися після першої команди. Додати `call` до кожної npm-команди та перевірку `%errorlevel%` після кожної.

## Приклад входу

```text
src/hello.ts
src/add.ts
```

## Очікуваний результат

Створені й перевірені файли:

```text
package.json
package-lock.json
tsconfig.json
tests/basic.test.ts
ci.sh
ci.bat
dist/hello.js
```

Очікувані результати команд:

```text
npm test
# BasicAddition passed

npm run build
# tsc завершується з кодом 0

node dist/hello.js
# Hello, World!
```
