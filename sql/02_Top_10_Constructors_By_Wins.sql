USE Formula1DB;
GO

-- TOP 10 MOST SUCCESSFUL FORMULA 1 CONSTRUCTORS
-- Analysis Period: 1950-2024

SELECT TOP (10)

    c.constructorId,

    c.name AS ConstructorName,

    c.nationality,

    COUNT(*) AS GrandPrixWins,

    MIN(r.year) AS FirstWinSeason,

    MAX(r.year) AS LastWinSeason

FROM dbo.results AS res

INNER JOIN dbo.constructors AS c
    ON res.constructorId = c.constructorId

INNER JOIN dbo.races AS r
    ON res.raceId = r.raceId

WHERE res.positionOrder = 1

GROUP BY
    c.constructorId,
    c.name,
    c.nationality

ORDER BY
    GrandPrixWins DESC,
    ConstructorName ASC;