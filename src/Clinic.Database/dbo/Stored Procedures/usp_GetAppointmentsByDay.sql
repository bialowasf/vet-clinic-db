-- Plan dnia dla recepcji. Porównanie tekstowe zostało z czasów, gdy Start był kolumną tekstową.
CREATE PROCEDURE [dbo].[usp_GetAppointmentsByDay]
    @Day DATE
AS
BEGIN
    SET NOCOUNT ON;

    SELECT *
    FROM [dbo].[vAppointmentsWithEnd]
    WHERE CONVERT(CHAR(10), [Start], 126) = CONVERT(CHAR(10), @Day, 126)
    ORDER BY [Start], [VetCode];
END
