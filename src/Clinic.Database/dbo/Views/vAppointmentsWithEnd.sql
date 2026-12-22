CREATE VIEW [dbo].[vAppointmentsWithEnd]
AS
SELECT
    a.[Id],
    a.[VetCode],
    v.[Name] AS [VetName],
    a.[PetNm] AS [PetName],
    a.[OwnerName],
    a.[Start],
    a.[DurationMinutes],
    DATEADD(MINUTE, a.[DurationMinutes], a.[Start]) AS [End]
FROM [dbo].[Appointments] AS a
JOIN [dbo].[Vets] AS v ON v.[Code] = a.[VetCode];
