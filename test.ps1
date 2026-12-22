# Uruchamia testy tSQLt na świeżej bazie ClinicDb_Tests w LocalDB.
#   .\test.ps1                              wszystkie testy
#   .\test.ps1 -TestClass AppointmentBookTests   jedna klasa testów (schemat)
#   .\test.ps1 -NoBuild                     bez ponownego buildu
param(
    [string]$TestClass,
    [switch]$NoBuild
)

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'scripts\Common.ps1')
$database = 'ClinicDb_Tests'

if (-not $NoBuild) {
    if (-not (Test-Path (Join-Path $TSQLtDir 'tSQLtDacpacs\tSQLt.2019.dacpac'))) {
        throw 'Brak tools\tSQLt. Uruchom najpierw .\setup.ps1.'
    }
    $code = Invoke-Build -Target $TestsProject
    if ($code -ne 0) { Write-Host 'Build nie powiódł się, testy nie zostały uruchomione.' -ForegroundColor Red; exit $code }
}

Start-LocalDb

$code = Invoke-Sql 'master' -InputFile (Join-Path $TSQLtDir 'PrepareServer.sql')
if ($code -ne 0) { Write-Host 'PrepareServer.sql (tSQLt) nie powiódł się.' -ForegroundColor Red; exit $code }

$drop = "IF DB_ID(N'$database') IS NOT NULL BEGIN ALTER DATABASE [$database] SET SINGLE_USER WITH ROLLBACK IMMEDIATE; DROP DATABASE [$database]; END"
$code = Invoke-Sql 'master' -Query $drop
if ($code -ne 0) { exit $code }

$dacpac = Get-DacpacPath $TestsProject
$code = Invoke-SqlPackage @('/Action:Publish', "/SourceFile:$dacpac", "/TargetServerName:$Server",
    "/TargetDatabaseName:$database", '/TargetTrustServerCertificate:True', '/p:IncludeCompositeObjects=True', '/Quiet:True')
if ($code -ne 0) { Write-Host 'Publikacja bazy testowej nie powiodła się.' -ForegroundColor Red; exit $code }

# Dacpaki tSQLt kończą się na SQL Server 2019 i zapisują wersję 15. Instalator tSQLt.class.sql kończy się
# tym samym wywołaniem, które zapisuje wersję bieżącego serwera (LocalDB 2022/2025).
$code = Invoke-Sql $database -Query 'EXEC tSQLt.Private_CreateInstallationInfo;'
if ($code -ne 0) { exit $code }

$run = if ($TestClass) { "EXEC tSQLt.Run N'$TestClass';" } else { 'EXEC tSQLt.RunAll;' }
$code = Invoke-Sql $database -Query $run
if ($code -ne 0) { Write-Host 'Testy nie przechodzą.' -ForegroundColor Red; exit $code }
Write-Host 'Testy przechodzą.' -ForegroundColor Green
