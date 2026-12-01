csad2526KI405ParfeniukAnastasiiaIhorivna19

# Лабораторна робота — TypeScript Hello World

**ПІП:** Парфенюк Анастасія Ігорівна  
**Група:** КІ-405  
**Варіант:** 6 — TypeScript, npm scripts, Vitest

## Короткий опис проєкту

Цей репозиторій містить набори інструкцій, skills і prompts-команди для AI-агента `build-engineer`. Агент призначений для ініціалізації кросплатформного TypeScript-проєкту `hello`, налаштування збірки через `tsc`, тестування Vitest, локальних CI-скриптів та GitHub Actions.

Проєкт має друкувати `Hello, World!`, перевіряти додавання через тест `BasicAddition` і виконувати CI на Ubuntu, Windows і macOS.

## Запуск агента

1. Відкрити папку репозиторію у VS Code.
2. Відкрити Copilot Chat.
3. Вибрати агента `build-engineer`.
4. Виконати команду `/init`.

Агент оркеструє процес у строгому порядку: перевірка Git, створення scaffold, налаштування збірки й тестів, налаштування GitHub Actions, а потім повна перевірка `check`.

## Commands

- `git-init` — перевірити Git-репозиторій і налаштувати `.gitignore`.
- `create-project` — створити TypeScript scaffold та source-файли `hello`/`add`.
- `create-build` — налаштувати npm scripts, `tsconfig.json`, Vitest і CI-скрипти.
- `create-actions` — створити GitHub Actions workflow `ci.yml`.
- `check` — виконати повний набір перевірок у режимі тільки читання.
- `init` — послідовно виконати всі етапи від ініціалізації до перевірки.