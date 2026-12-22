-- Wyszukiwanie wizyt po fragmencie nazwiska opiekuna (okno „Szukaj” w recepcji).
CREATE PROCEDURE [dbo].[usp_FindAppointmentsByOwner]
    @Fragment NVARCHAR(200)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT a.[Id], a.[VetCode], a.[PetNm], a.[OwnerName], a.[Start], a.[DurationMinutes]
    FROM [dbo].[Appointments] AS a
    WHERE a.[OwnerName] LIKE N'%' + @Fragment + N'%'
    ORDER BY a.[Start] DESC;
END
