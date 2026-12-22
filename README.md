# Technical Requirements and Setup

## Requirements

- Windows
- Visual Studio 2026 with the SQL Server Data Tools (SSDT) component
- SQL Server Express LocalDB
- Windows PowerShell 5.1 or PowerShell 7

The database project targets SQL Server 2022 (SQL Server Data Tools platform `Sql160`). The test project uses tSQLt. Internet access may be required during setup to download missing tools and tSQLt.

## Set up the environment

Install SSDT and SQL Server Express LocalDB using Visual Studio Installer if they are not already installed. Then run the setup script from the project directory:

```powershell
powershell -ExecutionPolicy Bypass -File .\setup.ps1
```

The script checks for the required components, starts or creates the `MSSQLLocalDB` instance, and installs or downloads available dependencies when needed. It then builds the projects, publishes the database locally, and runs the tests.

## Build, publish, and test

Open `Clinic.Database.slnx` in Visual Studio, or use these scripts from PowerShell:

```powershell
.\build.ps1
.\deploy.ps1
.\test.ps1
```

The database is published to `(localdb)\MSSQLLocalDB` as `ClinicDb`. Tests run against a separate `ClinicDb_Tests` database. `.\build.ps1 -CodeAnalysis` enables T-SQL code analysis, and `.\deploy.ps1 -Report` generates a deployment report and script without publishing changes.
