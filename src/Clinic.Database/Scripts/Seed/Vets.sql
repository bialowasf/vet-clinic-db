MERGE [dbo].[Vets] AS target
USING (VALUES
    (N'V01', N'Anna Kot'),
    (N'V02', N'Marek Lis')
) AS source ([Code], [Name])
ON target.[Code] = source.[Code]
WHEN MATCHED AND target.[Name] <> source.[Name] THEN
    UPDATE SET [Name] = source.[Name]
WHEN NOT MATCHED BY TARGET THEN
    INSERT ([Code], [Name]) VALUES (source.[Code], source.[Name]);
