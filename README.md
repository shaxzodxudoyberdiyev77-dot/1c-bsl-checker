# 1c-bsl-checker

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

Lightweight open-source static validator and **GitHub Action** for **1C:Enterprise 8.3 (`.bsl`)** source modules.

---

- **English:** Validate 1C:Enterprise `.bsl` control-flow block balance and catch queries inside loops locally or in GitHub Actions CI — without launching the heavy 1C Configurator.
- **Русский:** Быстрая проверка баланса блоков (`Процедура/Функция/Если/Попытка/Цикл`) и поиск запросов в цикле (`Новый Запрос`) в модулях **1С:Предприятие 8.3 (BSL)** из XML-выгрузки.
- **O'zbekcha:** 1C:Enterprise 8.3 (`.bsl`) modullarida bloklar balansini (`Процедура`, `Функция`, `Если`, `Попытка`, `Цикл`) va sikl ichidagi so'rovlarni avtomatik tekshiruvchi ochiq PowerShell skript va GitHub Action.

---

## Quick Install & Run

- **Download & Run in 1 PowerShell Command:**
  ```powershell
  irm https://raw.githubusercontent.com/shaxzodxudoyberdiyev77-dot/1c-bsl-checker/main/check_bsl.ps1 -OutFile check_bsl.ps1; .\check_bsl.ps1 -Path .\src
  ```
- **Clone Repository:**
  ```bash
  git clone https://github.com/shaxzodxudoyberdiyev77-dot/1c-bsl-checker.git
  ```
- **ZIP Archive:** Download from [Latest Release](https://github.com/shaxzodxudoyberdiyev77-dot/1c-bsl-checker/releases/latest)
- **GitHub Actions (1 step):**
  ```yaml
  - uses: actions/checkout@v4
  - uses: shaxzodxudoyberdiyev77-dot/1c-bsl-checker@v1.0.0
    with:
      path: ./src
  ```

---

## Features

- Checks balance of `Процедура`/`Procedure`, `Функция`/`Function`, `Если..Тогда`/`If..Then`, `Попытка`/`Try`, `Для`/`Пока` (`For`/`While`) blocks.
- Ignores comments (`//`), multi-line query strings (`|`), preprocessor directives (`#`), and string literals (`"..."`).
- Warns when `Новый Запрос` / `New Query` appears inside an active loop.
- Zero external dependencies — works out of the box in **PowerShell 7+** (`pwsh`) and **Windows PowerShell 5.1**.

## Local CLI Examples

Check all `.bsl` files in a 1C XML dump directory:

```powershell
.\check_bsl.ps1 -Path .\src
```

Check a single module file:

```powershell
.\check_bsl.ps1 -Path .\src\CommonModules\MyModule\Ext\Module.bsl
```

### Example Output

```text
C:\repo\CommonModules\MyModule\Ext\Module.bsl -> OK (245 lines)
WARNING: C:\repo\Documents\Order\Ext\ObjectModule.bsl:112 -> Possible query in loop detected
```

Exit code is `0` when all modules are balanced, or `1` if an unbalanced block is found.

## License

MIT
