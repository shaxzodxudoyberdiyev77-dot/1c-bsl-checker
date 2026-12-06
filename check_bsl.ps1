<#
.SYNOPSIS
    Static validator for 1C:Enterprise 8.3 (.bsl) source modules.
.DESCRIPTION
    Checks control-flow block balance (Procedure/Function/If/Try/Loop in Russian & English BSL)
    and flags Query objects instantiated inside loops.
#>
param(
    [Parameter(Mandatory = $true)]
    [string]$Path
)

$files = if (Test-Path $Path -PathType Container) {
    Get-ChildItem -Path $Path -Recurse -Filter "*.bsl"
} else {
    Get-Item -Path $Path
}

$hasErrors = $false

foreach ($file in $files) {
    $lines = Get-Content -Path $file.FullName -Encoding UTF8
    $proc = 0; $func = 0; $ifb = 0; $tryb = 0; $loopb = 0
    $lineNum = 0

    foreach ($raw in $lines) {
        $lineNum++
        $t = $raw.Trim()
        if ($t.StartsWith("//") -or $t.StartsWith("|") -or $t.StartsWith("#")) { continue }

        # Strip inline string literals and trailing comments outside strings
        $clean = [regex]::Replace($t, '"([^"]|"")*"', '""')
        $commentIdx = $clean.IndexOf("//")
        if ($commentIdx -ge 0) { $clean = $clean.Substring(0, $commentIdx).Trim() }
        if ($clean -eq "") { continue }

        if ($clean -match '^(?i)(Процедура|Procedure)\b') { $proc++ }
        if ($clean -match '^(?i)(КонецПроцедуры|EndProcedure)\b') { $proc-- }
        if ($clean -match '^(?i)(Функция|Function)\b') { $func++ }
        if ($clean -match '^(?i)(КонецФункции|EndFunction)\b') { $func-- }
        if ($clean -match '^(?i)(Если|If)\b.*\b(Тогда|Then)\s*$') { $ifb++ }
        if ($clean -match '^(?i)(КонецЕсли|EndIf)\b') { $ifb-- }
        if ($clean -match '^(?i)(Попытка|Try)\s*$') { $tryb++ }
        if ($clean -match '^(?i)(КонецПопытки|EndTry)\b') { $tryb-- }
        if ($clean -match '^(?i)(Для|Пока|For|While)\b.*\b(Цикл|Do)\s*$') { $loopb++ }
        if ($clean -match '^(?i)(КонецЦикла|EndDo)\b') { $loopb-- }

        if ($loopb -gt 0 -and $clean -match '(?i)Новый\s+Запрос\b|New\s+Query\b') {
            Write-Warning "$($file.FullName):$lineNum -> Possible query in loop detected"
        }
    }

    if ($proc -ne 0 -or $func -ne 0 -or $ifb -ne 0 -or $tryb -ne 0 -or $loopb -ne 0) {
        $hasErrors = $true
        Write-Error "$($file.FullName) -> Unbalanced blocks (Proc:$proc Func:$func If:$ifb Try:$tryb Loop:$loopb)"
    } else {
        Write-Output "$($file.FullName) -> OK ($($lines.Count) lines)"
    }
}

if ($hasErrors) { exit 1 } else { exit 0 }
