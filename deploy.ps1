# Publikuje Clinic.Database na LocalDB albo pokazuje, co publikacja by zrobiła.
#   .\deploy.ps1                    build i publikacja na (localdb)\MSSQLLocalDB, baza ClinicDb
#   .\deploy.ps1 -GenerateHistory   jak wyżej, z historią wizyt 2020-2026 (zadanie 4)
#   .\deploy.ps1 -Report            bez publikacji: raport i skrypt wdrożenia w artifacts\
#   .\deploy.ps1 -Database ClinicDb_Kopia   inna baza docelowa
param(
    [string]$Database = 'ClinicDb',
    [switch]$GenerateHistory,
    [switch]$Report,
    [switch]$NoBuild
)

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'scripts\Common.ps1')

if (-not $NoBuild) {
    $code = Invoke-Build -Target $MainProject
    if ($code -ne 0) { Write-Host 'Build nie powiódł się, publikacja przerwana.' -ForegroundColor Red; exit $code }
}

Start-LocalDb
$dacpac = Get-DacpacPath $MainProject
$history = if ($GenerateHistory) { '1' } else { '0' }
$common = @("/SourceFile:$dacpac", "/Profile:$PublishProfile", "/TargetDatabaseName:$Database", "/v:GenerateHistory=$history")

if (-not $Report) {
    $code = Invoke-SqlPackage (@('/Action:Publish') + $common)
    if ($code -ne 0) { Write-Host 'Publikacja nie powiodła się. Przeczytaj komunikat SqlPackage powyżej.' -ForegroundColor Red; exit $code }
    Write-Host "Opublikowano $Database na $Server." -ForegroundColor Green
    exit 0
}

New-Item -ItemType Directory -Force $ArtifactsDir | Out-Null
$reportFile = Join-Path $ArtifactsDir 'deploy-report.xml'
$scriptFile = Join-Path $ArtifactsDir 'deploy-script.sql'

$code = Invoke-SqlPackage (@('/Action:DeployReport', "/OutputPath:$reportFile", '/OverwriteFiles:True') + $common)
if ($code -ne 0) { exit $code }
$code = Invoke-SqlPackage (@('/Action:Script', "/OutputPath:$scriptFile", '/OverwriteFiles:True') + $common)
if ($code -ne 0) { exit $code }

[xml]$xml = Get-Content -LiteralPath $reportFile -Raw
$ns = New-Object System.Xml.XmlNamespaceManager($xml.NameTable)
$ns.AddNamespace('r', $xml.DocumentElement.NamespaceURI)

Write-Host ''
Write-Host "Raport wdrożenia na $Database" -ForegroundColor Cyan
$operations = $xml.SelectNodes('//r:Operations/r:Operation', $ns)
if ($operations.Count -eq 0) { Write-Host '  Brak zmian w schemacie.' }
foreach ($op in $operations) {
    foreach ($item in $op.SelectNodes('r:Item', $ns)) {
        $color = if ($op.Name -in @('Drop', 'TableRebuild')) { 'Red' } else { 'Gray' }
        Write-Host ("  {0,-14} {1} ({2})" -f $op.Name, $item.Value, $item.Type) -ForegroundColor $color
    }
}
$alerts = $xml.SelectNodes('//r:Alerts/r:Alert', $ns)
foreach ($alert in $alerts) {
    foreach ($issue in $alert.SelectNodes('r:Issue', $ns)) {
        Write-Host ("  UWAGA {0}: {1}" -f $alert.Name, $issue.Value) -ForegroundColor Yellow
    }
}
Write-Host ''
Write-Host "Raport: $reportFile"
Write-Host "Skrypt: $scriptFile"
