-- Rezerwacja wizyty. Przeniesione z AppointmentBook.Book() w 2019 r.
-- Zwraca jeden wiersz: Status (OK, INVALID, PAST, UNKNOWN, CONFLICT), Message, Id.
-- Gdy @AsOf nie jest podane, procedura porównuje start z bieżącym czasem serwera.
CREATE PROCEDURE [dbo].[usp_BookAppointment]
    @VetCode NVARCHAR(10),
    @PetName NVARCHAR(100),
    @OwnerName NVARCHAR(200),
    @Start DATETIME2(7),
    @DurationMinutes INT,
    @AsOf DATETIME2(7) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF @AsOf IS NULL SET @AsOf = SYSDATETIME();

    SET @Start = DATETIME2FROMPARTS(YEAR(@Start), MONTH(@Start), DAY(@Start),
        DATEPART(HOUR, @Start), DATEPART(MINUTE, @Start), 0, 0, 7);

    IF TRIM(ISNULL(@PetName, N'')) = N'' OR TRIM(ISNULL(@OwnerName, N'')) = N''
        OR @DurationMinutes IS NULL OR @DurationMinutes <= 0
    BEGIN
        SELECT N'INVALID' AS [Status], N'Podaj zwierzę, opiekuna i dodatni czas wizyty.' AS [Message], 0 AS [Id];
        RETURN;
    END

    IF @Start < @AsOf
    BEGIN
        SELECT N'PAST' AS [Status], N'Nie można rezerwować wizyty w przeszłości.' AS [Message], 0 AS [Id];
        RETURN;
    END

    IF NOT EXISTS (SELECT 1 FROM [dbo].[Vets] WHERE [Code] = @VetCode)
    BEGIN
        SELECT N'UNKNOWN' AS [Status], N'Nie ma takiego weterynarza.' AS [Message], 0 AS [Id];
        RETURN;
    END

    IF EXISTS (SELECT 1 FROM [dbo].[Appointments] WHERE [VetCode] = @VetCode AND [Start] = @Start)
    BEGIN
        SELECT N'CONFLICT' AS [Status], N'Ten weterynarz ma już wizytę o tej godzinie rozpoczęcia.' AS [Message], 0 AS [Id];
        RETURN;
    END

    INSERT INTO [dbo].[Appointments] ([VetCode], [PetNm], [OwnerName], [Start], [DurationMinutes])
    VALUES (@VetCode, TRIM(@PetName), TRIM(@OwnerName), @Start, @DurationMinutes);

    SELECT N'OK' AS [Status], N'Zarezerwowano wizytę.' AS [Message], CAST(@@IDENTITY AS INT) AS [Id];
END
