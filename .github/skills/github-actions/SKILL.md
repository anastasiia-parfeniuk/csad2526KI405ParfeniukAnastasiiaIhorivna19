---
name: github-actions
description: "Застосовувати для налаштування GitHub Actions CI у TypeScript/npm проєкті на Ubuntu, Windows і macOS без прямих npm/node/tsc/vitest-команд у workflow."
---

# Skill: github-actions

## Вхід

Наявні кросплатформні скрипти:

- `ci.sh` для Bash-систем.
- `ci.bat` для Windows.
- Каталог `dist/`, який має створюватися збіркою.

## Вихід

Створити `.github/workflows/ci.yml` із такими вимогами:

- Тригери: `push` і `pull_request` на гілки `develop` та `master`.
- Одна job із matrix:
  - `ubuntu-latest`
  - `windows-latest`
  - `macos-latest`
- `fail-fast: false`.
- Кроки:
  - `actions/checkout@v4`.
  - `actions/setup-node@v4` із `node-version: "20"`.
  - Bash-запуск `./ci.sh` лише на не-Windows-системах із `shell: bash`.
  - Запуск `ci.bat` лише на Windows із `shell: cmd`.
  - `actions/upload-artifact@v4` із каталогом `dist/`, унікальним ім'ям `hello-${{ matrix.os }}` і `if-no-files-found: error`.
- Без секретів, токенів, паролів або інших credentials.

Приклад бажаної структури:

```yaml
name: CI

on:
  push:
    branches:
      - develop
      - master
  pull_request:
    branches:
      - develop
      - master

jobs:
  build:
    name: Build on ${{ matrix.os }}
    runs-on: ${{ matrix.os }}
    strategy:
      fail-fast: false
      matrix:
        os:
          - ubuntu-latest
          - windows-latest
          - macos-latest

    steps:
      - name: Checkout
        uses: actions/checkout@v4

      - name: Setup Node.js
        uses: actions/setup-node@v4
        with:
          node-version: "20"

      - name: Run Unix CI
        if: runner.os != 'Windows'
        shell: bash
        run: ./ci.sh

      - name: Run Windows CI
        if: runner.os == 'Windows'
        shell: cmd
        run: ci.bat

      - name: Upload dist artifact
        uses: actions/upload-artifact@v4
        with:
          name: hello-${{ matrix.os }}
          path: dist/
          if-no-files-found: error
```

## Обмеження workflow

- У кроках `run` не використовувати прямі команди `npm`, `node`, `tsc` або `vitest`.
- Усі перевірки мають виконуватися виключно через `./ci.sh` або `ci.bat`.
- Не додавати secrets, environment variables із credentials або інші механізми передачі даних.

## Перевірки

- YAML має бути валідним. За наявності PyYAML перевірити:

```bash
python -c "import yaml, pathlib; yaml.safe_load(pathlib.Path('.github/workflows/ci.yml').read_text())"
```

- За наявності `actionlint` перевірити workflow ним.
- Переконатися, що workflow містить усі три ОС:
  - `ubuntu-latest`
  - `windows-latest`
  - `macos-latest`
- Переконатися, що у файлі немає слів `token`, `password` або `secret` у будь-якому полі або коментарі.
- Переконатися, що в секції `run` немає прямих викликів `npm`, `node`, `tsc` або `vitest`.

## Типова помилка

Якщо `ci.sh` не має права на виконання:

- Не вважати CI успішним.
- Встановити права у файловій системі та індексі Git:

```bash
chmod +x ci.sh
git update-index --add --chmod=+x ci.sh
```

Для нового невідстежуваного файла опція `--add` потрібна; без неї Git повертає помилку `missing --add option`.

- За наявності робочого checkout-припущення перевірити режим файлу локально:

```bash
chmod +x ci.sh
```

## Ідемпотентність

- Не дублювати тригери, matrix, кроки або інші секції.
- Повторний запуск не має створювати другий job чи дублювати upload-artifact.
- Наявний коректний workflow залишати без змін.

## Приклад входу

```text
.github/workflows/ci.yml
ci.sh
ci.bat
dist/
```

Це запит на створення CI для проєкту `hello` на трьох операційних системах.

## Очікуваний результат

Існує валідний workflow:

```text
.github/workflows/ci.yml
```

Workflow:

- запускається для `push` і `pull_request` на `develop` та `master`;
- має один matrix-job для Ubuntu, Windows і macOS;
- на Unix запускає `./ci.sh` через Bash;
- на Windows запускає `ci.bat` через `cmd`;
- завантажує `dist/` з унікальним іменем артефакту;
- не містить secret credentials і прямих npm/node/tsc/vitest-команд у `run`.

Створити `.github/workflows/ci.yml` — обов'язковий вихід цього skill. Якщо файл відсутній, створити каталог `.github/workflows/` і файл. Наявність файлу перевіряти через `test -f .github/workflows/ci.yml`; без цього крок не може бути успішним. Не завершувати workflow-крок із пропущеним або нествореним `ci.yml`.
