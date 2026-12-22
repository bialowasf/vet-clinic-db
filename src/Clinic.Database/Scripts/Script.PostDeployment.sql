/*
Post-deployment. Uruchamiany po każdej publikacji, więc każdy skrypt musi być idempotentny.
Zmienna SQLCMD $(GenerateHistory) = 1 dokłada historię wizyt z lat 2020-2026 (zadanie 4).
*/
:r .\Seed\Vets.sql
:r .\Seed\Appointments.sql

IF N'$(GenerateHistory)' = N'1'
BEGIN
:r .\Seed\History.sql
END
