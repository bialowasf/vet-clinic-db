-- Historia wizyt 2020-2026: dwóch lekarzy, sloty co 30 minut od 8:00 do 15:30 (ok. 82 tys. wierszy).
-- Generowana tylko raz, gdy w tabeli nie ma jeszcze żadnej wizyty sprzed 2027 r.
IF NOT EXISTS (SELECT 1 FROM [dbo].[Appointments] WHERE [Start] < '2027-01-01')
BEGIN
    WITH [Numbers] AS (
        SELECT TOP (2557) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) - 1 AS [N]
        FROM sys.all_objects AS o1 CROSS JOIN sys.all_objects AS o2
    ),
    [Slots] AS (
        SELECT TOP (16) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) - 1 AS [S]
        FROM sys.all_objects
    )
    INSERT INTO [dbo].[Appointments] ([VetCode], [PetNm], [OwnerName], [Start], [DurationMinutes], [CreatedAt])
    SELECT
        v.[Code],
        CHOOSE((d.[N] + s.[S]) % 8 + 1, N'Burek', N'Mruczek', N'Reks', N'Azor', N'Figa', N'Luna', N'Puszek', N'Saba'),
        CHOOSE((d.[N] * 7 + s.[S]) % 10 + 1, N'Ewa Nowak', N'Jan Wiśniewski', N'Olga Maj', N'Piotr Lewandowski',
            N'Zofia Kowalczyk', N'Adam Zieliński', N'Maria Wójcik', N'Tomasz Kamiński', N'Katarzyna Lewicka', N'Paweł Dąbrowski'),
        DATEADD(MINUTE, 480 + s.[S] * 30, CAST(DATEADD(DAY, d.[N], CAST('2020-01-01' AS DATE)) AS DATETIME2(0))),
        CASE WHEN s.[S] % 3 = 0 THEN 45 ELSE 30 END,
        DATEADD(DAY, d.[N] - 7, CAST('2020-01-01' AS DATETIME2(0)))
    FROM [Numbers] AS d
    CROSS JOIN [Slots] AS s
    CROSS JOIN [dbo].[Vets] AS v
    WHERE v.[Code] IN (N'V01', N'V02');
END
