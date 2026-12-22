# Buduje projekty bazy i testów do plików .dacpac (MSBuild z Visual Studio, SSDT).
#   .\build.ps1                 build całego rozwiązania
#   .\build.ps1 -CodeAnalysis   build z analizą kodu T-SQL (reguły SR*)
param(
    [string]$Configuration = 'Debug',
    [switch]$CodeAnalysis
)

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'scripts\Common.ps1')

if (-not (Test-Path (Join-Path $TSQLtDir 'tSQLtDacpacs\tSQLt.2019.dacpac'))) {
    throw 'Brak tools\tSQLt. Projekt testowy odwołuje się do dacpaka tSQLt, uruchom najpierw .\setup.ps1.'
}

$code = Invoke-Build -Configuration $Configuration -CodeAnalysis:$CodeAnalysis
if ($code -ne 0) { Write-Host 'Build nie powiódł się. Pierwszy błąd SQLxxxxx powyżej wskazuje plik i wiersz.' -ForegroundColor Red; exit $code }
Write-Host "Zbudowano: $(Get-DacpacPath $MainProject $Configuration)" -ForegroundColor Green
