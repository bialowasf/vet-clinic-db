# Wspólne funkcje skryptów build.ps1, deploy.ps1, test.ps1 i setup.ps1.

$script:Root = Split-Path -Parent $PSScriptRoot
$script:Server = '(localdb)\MSSQLLocalDB'
$script:MainProject = Join-Path $Root 'src\Clinic.Database\Clinic.Database.sqlproj'
$script:TestsProject = Join-Path $Root 'tests\Clinic.Database.Tests\Clinic.Database.Tests.sqlproj'
$script:Solution = Join-Path $Root 'Clinic.Database.slnx'
$script:PublishProfile = Join-Path $Root 'src\Clinic.Database\Clinic.Database.LocalDB.publish.xml'
$script:TSQLtDir = Join-Path $Root 'tools\tSQLt'
$script:ArtifactsDir = Join-Path $Root 'artifacts'

function Get-VisualStudioPath {
    $vswhere = Join-Path ${env:ProgramFiles(x86)} 'Microsoft Visual Studio\Installer\vswhere.exe'
    if (-not (Test-Path $vswhere)) { return $null }
    $path = & $vswhere -latest -prerelease -products * -requires Microsoft.VisualStudio.Component.SQL.SSDT -property installationPath
    if ($path) { return ($path | Select-Object -First 1) }
    return $null
}

function Get-MSBuildPath {
    $vs = Get-VisualStudioPath
    if (-not $vs) { return $null }
    $msbuild = Join-Path $vs 'MSBuild\Current\Bin\MSBuild.exe'
    if (Test-Path $msbuild) { return $msbuild }
    return $null
}

function Get-SqlPackagePath {
    $cmd = Get-Command 'sqlpackage' -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    $vs = Get-VisualStudioPath
    if ($vs) {
        $bundled = Join-Path $vs 'Common7\IDE\Extensions\Microsoft\SQLDB\DAC\SqlPackage.exe'
        if (Test-Path $bundled) { return $bundled }
    }
    $tool = Join-Path $env:USERPROFILE '.dotnet\tools\sqlpackage.exe'
    if (Test-Path $tool) { return $tool }
    return $null
}

function Get-SqlcmdPath {
    $cmd = Get-Command 'sqlcmd' -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    return $null
}

function Get-DacpacPath([string]$Project, [string]$Configuration = 'Debug') {
    $dir = Split-Path -Parent $Project
    $name = [IO.Path]::GetFileNameWithoutExtension($Project)
    return Join-Path $dir "bin\$Configuration\$name.dacpac"
}

function Assert-Tool([string]$Path, [string]$Name) {
    if (-not $Path) {
        throw "Nie znaleziono: $Name. Uruchom .\setup.ps1, który sprawdzi i doinstaluje wymagane narzędzia."
    }
}

function Start-LocalDb {
    sqllocaldb start MSSQLLocalDB | Out-Null
    if ($LASTEXITCODE -ne 0) { throw 'Nie udało się uruchomić instancji LocalDB MSSQLLocalDB.' }
}

function Invoke-Sql([string]$Database, [string]$Query, [string]$InputFile) {
    $sqlcmd = Get-SqlcmdPath
    Assert-Tool $sqlcmd 'sqlcmd'
    $argList = @('-S', $Server, '-E', '-b', '-I', '-d', $Database, '-f', '65001')
    if ($InputFile) { $argList += @('-i', $InputFile) } else { $argList += @('-Q', $Query) }
    & $sqlcmd @argList | Out-Host
    return $LASTEXITCODE
}

function Invoke-Build([string]$Configuration = 'Debug', [switch]$CodeAnalysis, [string]$Target = $Solution) {
    $msbuild = Get-MSBuildPath
    Assert-Tool $msbuild 'MSBuild z Visual Studio z komponentem SQL Server Data Tools'
    $argList = @($Target, '/nologo', '/v:minimal', "/p:Configuration=$Configuration")
    if ($CodeAnalysis) { $argList += '/p:RunSqlCodeAnalysis=True' }
    $projects = if ($Target -eq $Solution) { @($MainProject, $TestsProject) } else { @($Target) }
    foreach ($project in $projects) { Remove-Item -LiteralPath (Get-DacpacPath $project $Configuration) -ErrorAction SilentlyContinue }
    $started = Get-Date
    & $msbuild @argList | Out-Host
    if ($LASTEXITCODE -ne 0) { return $LASTEXITCODE }
    foreach ($project in $projects) {
        $dacpac = Get-DacpacPath $project $Configuration
        if (-not (Test-Path $dacpac) -or (Get-Item $dacpac).LastWriteTime -lt $started.AddSeconds(-2)) {
            Write-Host "MSBuild nie utworzył aktualnego $dacpac." -ForegroundColor Red
            return 1
        }
    }
    return 0
}

function Invoke-SqlPackage([string[]]$Arguments) {
    $sqlpackage = Get-SqlPackagePath
    Assert-Tool $sqlpackage 'SqlPackage'
    & $sqlpackage @Arguments | Out-Host
    return $LASTEXITCODE
}
