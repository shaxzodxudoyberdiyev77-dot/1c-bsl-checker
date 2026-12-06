# 1c-bsl-checker

Lightweight open-source static validator for 1C:Enterprise 8.3 (`.bsl`) modules: checks control-flow block balance and detects queries inside loops.

## Features

- **Control-flow block balance check** for both Russian and English BSL syntax:
  - `Процедура` / `КонецПроцедуры` (`Procedure` / `EndProcedure`)
  - `Функция` / `КонецФункции` (`Function` / `EndFunction`)
  - `Если ... Тогда` / `КонецЕсли` (`If ... Then` / `EndIf`)
  - `Попытка` / `КонецПопытки` (`Try` / `EndTry`)
  - `Для / Пока ... Цикл` / `КонецЦикла` (`For / While ... Do` / `EndDo`)
- **Query-in-loop detection**: emits a warning when `Новый Запрос` or `New Query` is found inside an active loop block.
- **Zero external dependencies**: runs directly in PowerShell (Windows PowerShell 5.1+ and PowerShell 7+ / `pwsh`) without launching 1C Configurator.
- **CI-friendly exit codes**: exits with `0` if all checked files are balanced, or `1` if any unbalanced block errors are found.

## Usage

Validate a single `.bsl` file:

```powershell
pwsh ./check_bsl.ps1 -Path ./src/CommonModules/MyModule/Ext/Module.bsl
```

Validate all `.bsl` files recursively in an exported 1C XML configuration dump directory:

```powershell
pwsh ./check_bsl.ps1 -Path ./src
```

On Windows PowerShell:

```powershell
powershell -ExecutionPolicy Bypass -File .\check_bsl.ps1 -Path .\src
```

### Example Output

```text
C:\project\src\CommonModules\Orders\Ext\Module.bsl -> OK (142 lines)
WARNING: C:\project\src\Documents\Order\Ext\ObjectModule.bsl:48 -> Possible query in loop detected
check_bsl.ps1 : C:\project\src\Catalogs\Items\Ext\ManagerModule.bsl -> Unbalanced blocks (Proc:0 Func:0 If:1 Try:0 Loop:0)
```

## License

MIT License — see [LICENSE](LICENSE).
