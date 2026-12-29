USE Formula1DB;
GO

-- TOP 10 MOST SUCCESSFUL FORMULA 1 DRIVERS
-- Analysis Period: 1950-2024

SELECT TOP (10)

    d.driverId,

    CONCAT(d.forename, ' ', d.surname) AS DriverName,

    d.nationality,

    COUNT(*) AS GrandPrixWins,

    MIN(r.year) AS FirstWinSeason,

    MAX(r.year) AS LastWinSeason

FROM dbo.results AS res

INNER JOIN dbo.drivers AS d
    ON res.driverId = d.driverId

INNER JOIN dbo.races AS r
    ON res.raceId = r.raceId

WHERE res.positionOrder = 1

GROUP BY
    d.driverId,
    d.forename,
    d.surname,
    d.nationality

ORDER BY
    GrandPrixWins DESC,
    DriverName ASC;