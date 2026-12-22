CREATE TABLE [dbo].[Appointments]
(
    [Id] INT IDENTITY(1, 1) NOT NULL,
    [VetCode] NVARCHAR(10) NOT NULL,
    [PetNm] NVARCHAR(100) NOT NULL,
    [OwnerName] NVARCHAR(200) NOT NULL,
    [Start] DATETIME2(0) NOT NULL,
    [DurationMinutes] INT NOT NULL,
    [CreatedAt] DATETIME2(0) NOT NULL CONSTRAINT [DF_Appointments_CreatedAt] DEFAULT (SYSDATETIME()),
    CONSTRAINT [PK_Appointments] PRIMARY KEY CLUSTERED ([Id]),
    CONSTRAINT [FK_Appointments_Vets] FOREIGN KEY ([VetCode]) REFERENCES [dbo].[Vets] ([Code])
);
