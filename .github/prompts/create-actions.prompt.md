---
description: "Створити GitHub Actions workflow для кросплатформної перевірки ci.sh і ci.bat"
agent: build-engineer
---

# create-actions

## Передумови

Перед виконанням мають існувати:

- `ci.sh`
- `ci.bat`

Перевірити наявність файлів:

```bash
test -f ci.sh
test -f ci.bat
```

Якщо будь-який файл відсутній, зупинити виконання й повідомити про відсутню передумову.

## Дії

Виконати інструкції skill:

- `.github/skills/github-actions/SKILL.md`

Створити або перевірити `.github/workflows/ci.yml` відповідно до вимог skill: тригери, matrix для Linux/Windows/macOS, setup-node, запуск CI-скриптів і завантаження `dist/` як artifact.

Перед початком зміни перевірити, чи існує `.github/workflows/ci.yml`. Якщо файла немає, обов'язково створити каталог `.github/workflows/` та сам файл за прикладом із `.github/skills/github-actions/SKILL.md`; це не вважається необов'язковим або пропускним кроком. Не завершувати крок без перевірки `test -f .github/workflows/ci.yml`.

## Очікувані файли

- `.github/workflows/ci.yml`

## Команди перевірки

Перевірити валідність YAML:

```bash
python -c "import yaml, pathlib; yaml.safe_load(pathlib.Path('.github/workflows/ci.yml').read_text())"
```

За наявності `actionlint` можна додатково виконати:

```bash
actionlint
```

Перевірити наявність усіх ОС у matrix:

```bash
grep -E 'ubuntu-latest|windows-latest|macos-latest' .github/workflows/ci.yml
```

Перевірити, що у workflow немає прямих викликів npm/node/tsc/vitest і немає слів `token`, `password`, `secret`:

```bash
grep -E 'npm|node|tsc|vitest|token|password|secret' .github/workflows/ci.yml
```

Результат другої перевірки має бути порожнім. У секціях `run` мають викликатися лише `./ci.sh` або `ci.bat`.

## Обов'язкова перевірка виходу

Після створення або перевірки виконати:

```bash
test -f .github/workflows/ci.yml
python -c "import yaml, pathlib; yaml.safe_load(pathlib.Path('.github/workflows/ci.yml').read_text())"
grep -E 'ubuntu-latest|windows-latest|macos-latest' .github/workflows/ci.yml
```

Усі три команди мають завершитися успішно. Якщо будь-яка перевірка не проходить, крок 4 має бути FAILED; не переходити до перевірки `check`.

## Повідомлення про помилку

- Якщо `ci.sh` або `ci.bat` відсутні, зупинити виконання й показати відповідний шлях.
- Якщо YAML не валідний, показати помилку парсера або actionlint і не оголошувати workflow готовим.
- Якщо matrix не містить усіх трьох ОС, доповнити або виправити лише потрібну секцію.
- Якщо у `run` знайдено прямі команди npm/node/tsc/vitest, видалити їх із workflow і залишити виклик лише відповідного CI-скрипту.
- Якщо виявлено secret credentials, видалити їх і не працювати з їхніми значеннями.
- Для помилки виконуваного біту `ci.sh` спочатку встановити локальний режим і потім режим в індексі:

```bash
chmod +x ci.sh
git update-index --add --chmod=+x ci.sh
```

Опція `--add` потрібна для нового невідстежуваного файла; без неї команда повертає `missing --add option`.

## Ідемпотентність

- Не дублювати тригери, matrix entries, jobs або кроки при повторному запуску.
- Наявний коректний workflow залишати без змін.
- Наявний різний вміст перевіряти перед зміною й не перезаписувати автоматично без явної потреби.
