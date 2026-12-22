CREATE PROCEDURE [dbo].[sp_ListVets]
AS
BEGIN
    SET NOCOUNT ON;

    SELECT [Code], [Name]
    FROM [dbo].[Vets]
    ORDER BY [Code];
END
