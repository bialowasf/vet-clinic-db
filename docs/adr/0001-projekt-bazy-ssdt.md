# 0001. Projekt bazy w klasycznym formacie SSDT

## Status

Zaakceptowana

## Kontekst

Baza przychodni jest utrzymywana przez zespół, który pracuje w Visual Studio i zna SQL Server Data Tools. Schemat zmienia się kilka razy w miesiącu, a wdrożenia na serwery przychodni wykonuje SqlPackage z gotowego pliku `.dacpac`. Zmiany schematu muszą przechodzić przez review tak samo jak kod aplikacji.

## Decyzja

Schemat bazy jest opisany deklaratywnie w projekcie `src/Clinic.Database/Clinic.Database.sqlproj` w klasycznym formacie SSDT (MSBuild, .NET Framework). Każdy obiekt ma własny plik `.sql` ze stanem docelowym. Dane słownikowe i startowe są w skryptach post-deployment. Testy jednostkowe procedur są pisane w tSQLt w osobnym projekcie `tests/Clinic.Database.Tests`.

Rozważaliśmy ręcznie pisane skrypty migracji numerowane kolejno. Odrzuciliśmy je, bo zespół musiałby sam pilnować kolejności i stanu każdej bazy, a SqlPackage wylicza różnicę automatycznie.

## Konsekwencje

- Review obejmuje pełną definicję obiektu, a nie tylko zmianę.
- SqlPackage blokuje wdrożenie, które może usunąć dane (`BlockOnPossibleDataLoss`).
- Minus: build wymaga MSBuild z Visual Studio i komponentu SSDT, więc nie działa przez `dotnet build` ani na agentach bez Windows.
- Minus: zmiana nazwy obiektu wymaga wpisu w pliku `.refactorlog`, inaczej SqlPackage traktuje ją jako usunięcie i utworzenie obiektu.
