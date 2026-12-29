USE Formula1DB;
GO

-- PIT STOP PERFORMANCE BY SEASON

SELECT

    r.year AS Season,

    COUNT(*) AS TotalPitStops,

    CAST(
        AVG(CAST(p.milliseconds AS DECIMAL(18,2))) / 1000.0
        AS DECIMAL(10,3)
    ) AS AveragePitStopSeconds,

    CAST(
        MIN(p.milliseconds) / 1000.0
        AS DECIMAL(10,3)
    ) AS FastestPitStopSeconds,

    CAST(
        MAX(p.milliseconds) / 1000.0
        AS DECIMAL(10,3)
    ) AS LongestPitStopSeconds

FROM dbo.pit_stops AS p

INNER JOIN dbo.races AS r
    ON p.raceId = r.raceId

WHERE p.milliseconds > 0

GROUP BY
    r.year

ORDER BY
    Season;

USE Formula1DB;
GO

-- TOP 10 FASTEST PIT STOPS

SELECT TOP (10)

    r.year AS Season,

    r.name AS GrandPrix,

    CONCAT(d.forename, ' ', d.surname) AS DriverName,

    p.stop AS StopNumber,

    p.lap AS LapNumber,

    p.duration AS OriginalDuration,

    p.milliseconds AS PitStopMilliseconds,

    CAST(
        p.milliseconds / 1000.0
        AS DECIMAL(10,3)
    ) AS PitStopSeconds

FROM dbo.pit_stops AS p

INNER JOIN dbo.races AS r
    ON p.raceId = r.raceId

INNER JOIN dbo.drivers AS d
    ON p.driverId = d.driverId

WHERE p.milliseconds > 0

ORDER BY
    p.milliseconds ASC;