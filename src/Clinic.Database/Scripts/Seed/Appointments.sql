INSERT INTO [dbo].[Appointments] ([VetCode], [PetNm], [OwnerName], [Start], [DurationMinutes])
SELECT s.[VetCode], s.[PetNm], s.[OwnerName], s.[Start], s.[DurationMinutes]
FROM (VALUES
    (N'V01', N'Burek', N'Ewa Nowak', CAST('2027-03-12T09:00:00' AS DATETIME2(0)), 30),
    (N'V01', N'Mruczek', N'Jan Wiśniewski', CAST('2027-03-12T10:00:00' AS DATETIME2(0)), 45),
    (N'V01', N'Reks', N'Olga Maj', CAST('2027-03-12T11:00:00' AS DATETIME2(0)), 30),
    (N'V02', N'Azor', N'Piotr Lewandowski', CAST('2027-03-12T10:00:00' AS DATETIME2(0)), 30)
) AS s ([VetCode], [PetNm], [OwnerName], [Start], [DurationMinutes])
WHERE NOT EXISTS (
    SELECT 1 FROM [dbo].[Appointments] AS a
    WHERE a.[VetCode] = s.[VetCode] AND a.[Start] = s.[Start]);
