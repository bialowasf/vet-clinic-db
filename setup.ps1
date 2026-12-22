# Przygotowanie stanowiska do ćwiczenia "Baza przychodni Łapa".
# Działa w Windows PowerShell 5.1 i PowerShell 7.
#   powershell -ExecutionPolicy Bypass -File .\setup.ps1

$ErrorActionPreference = 'Stop'
Set-Location -LiteralPath $PSScriptRoot
. (Join-Path $PSScriptRoot 'scripts\Common.ps1')

$results = New-Object System.Collections.Generic.List[object]
function Add-Result([string]$Name, [bool]$Ok, [string]$Fix) {
    $results.Add([pscustomobject]@{ Name = $Name; Ok = $Ok; Fix = $Fix })
}

function Refresh-Path {
    $env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' +
                [Environment]::GetEnvironmentVariable('Path', 'User')
}

# 1. Visual Studio z SSDT i MSBuild
$msbuildOk = [bool](Get-MSBuildPath)
Add-Result 'Visual Studio z SQL Server Data Tools' $msbuildOk 'W Visual Studio Installer wybierz Modyfikuj, zakładka Pojedyncze składniki, zaznacz "SQL Server Data Tools".'

# 2. LocalDB
$localDbOk = $false
if (Get-Command 'sqllocaldb' -ErrorAction SilentlyContinue) {
    sqllocaldb info MSSQLLocalDB 2>$null | Out-Null
    if ($LASTEXITCODE -ne 0) { sqllocaldb create MSSQLLocalDB 2>$null | Out-Null }
    sqllocaldb start MSSQLLocalDB 2>$null | Out-Null
    $localDbOk = $LASTEXITCODE -eq 0
}
Add-Result 'LocalDB (MSSQLLocalDB)' $localDbOk 'Zainstaluj LocalDB z Visual Studio Installer (składnik "SQL Server Express LocalDB") i uruchom skrypt ponownie.'

# 3. SqlPackage (dołączony do SSDT albo narzędzie dotnet)
if (-not (Get-SqlPackagePath) -and (Get-Command 'dotnet' -ErrorAction SilentlyContinue)) {
    Write-Host 'Instaluję SqlPackage jako narzędzie dotnet...'
    dotnet tool install -g microsoft.sqlpackage | Out-Host
}
Add-Result 'SqlPackage' ([bool](Get-SqlPackagePath)) 'Zainstaluj SqlPackage: dotnet tool install -g microsoft.sqlpackage'

# 4. sqlcmd
if (-not (Get-SqlcmdPath) -and (Get-Command 'winget' -ErrorAction SilentlyContinue)) {
    Write-Host 'Instaluję sqlcmd przez winget...'
    winget install --id Microsoft.Sqlcmd --exact --silent --accept-package-agreements --accept-source-agreements | Out-Host
    Refresh-Path
}
Add-Result 'sqlcmd' ([bool](Get-SqlcmdPath)) 'Zainstaluj sqlcmd: winget install Microsoft.Sqlcmd, potem otwórz nowy terminal.'

# 5. tSQLt (pobierany do tools\, poza repozytorium)
$tsqltDacpac = Join-Path $TSQLtDir 'tSQLtDacpacs\tSQLt.2019.dacpac'
if (-not (Test-Path $tsqltDacpac)) {
    try {
        Write-Host 'Pobieram tSQLt z tsqlt.org...'
        New-Item -ItemType Directory -Force $TSQLtDir | Out-Null
        $zip = Join-Path $TSQLtDir 'tSQLt.zip'
        Invoke-WebRequest 'https://tsqlt.org/download/tsqlt/' -OutFile $zip -UseBasicParsing
        Expand-Archive -LiteralPath $zip -DestinationPath $TSQLtDir -Force
        Remove-Item -LiteralPath $zip
    }
    catch { Write-Host $_.Exception.Message -ForegroundColor Yellow }
}
Add-Result 'tSQLt w tools\tSQLt' (Test-Path $tsqltDacpac) 'Pobierz https://tsqlt.org/download/tsqlt/ i rozpakuj do tools\tSQLt (ma powstać tools\tSQLt\tSQLtDacpacs).'

# 6-8. Build, publikacja, testy
$ready = -not ($results | Where-Object { -not $_.Ok })
if ($ready) {
    & (Join-Path $PSScriptRoot 'build.ps1')
    $buildOk = $LASTEXITCODE -eq 0
    Add-Result 'Build (.dacpac)' $buildOk 'Przeczytaj pierwszy błąd SQLxxxxx powyżej. Projekt możesz też zbudować w Visual Studio (Build > Build Solution).'

    if ($buildOk) {
        & (Join-Path $PSScriptRoot 'deploy.ps1') -NoBuild
        Add-Result 'Publikacja ClinicDb na LocalDB' ($LASTEXITCODE -eq 0) 'Uruchom .\deploy.ps1 -NoBuild i przeczytaj komunikat SqlPackage.'

        & (Join-Path $PSScriptRoot 'test.ps1') -NoBuild
        Add-Result 'Testy tSQLt' ($LASTEXITCODE -eq 0) 'Uruchom .\test.ps1 -NoBuild i sprawdź pierwszy komunikat błędu.'
    }
}

Write-Host ''
Write-Host 'Lista kontrolna'
foreach ($r in $results) {
    if ($r.Ok) { Write-Host ("  [OK]   " + $r.Name) -ForegroundColor Green }
    else {
        Write-Host ("  [BRAK] " + $r.Name) -ForegroundColor Red
        Write-Host ("         " + $r.Fix)
    }
}

if ($results | Where-Object { -not $_.Ok }) { exit 1 }
Write-Host ''
Write-Host "Stanowisko gotowe. Baza ClinicDb działa na $Server, opis zadań: docs\baza.html"
