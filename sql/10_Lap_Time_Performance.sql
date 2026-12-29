USE Formula1DB;
GO

-- TOP 3 FASTEST DRIVERS IN EACH GRAND PRIX

WITH DriverLapRanking AS (

    SELECT
        lt.raceId,
        lt.driverId,
        lt.lap,
        lt.milliseconds,

        ROW_NUMBER() OVER (
            PARTITION BY lt.raceId, lt.driverId
            ORDER BY lt.milliseconds ASC, lt.lap ASC
        ) AS DriverLapRank

    FROM dbo.lap_times AS lt

    WHERE lt.milliseconds > 0

),

BestLapPerDriver AS (

    SELECT
        raceId,
        driverId,
        lap,
        milliseconds

    FROM DriverLapRanking

    WHERE DriverLapRank = 1

),

RaceRanking AS (

    SELECT
        *,

        DENSE_RANK() OVER (
            PARTITION BY raceId
            ORDER BY milliseconds ASC
        ) AS RaceRank

    FROM BestLapPerDriver

)

SELECT

    r.year AS Season,
    r.round AS RoundNumber,
    r.name AS GrandPrix,

    CONCAT(d.forename, ' ', d.surname) AS DriverName,

    br.lap AS LapNumber,

    br.milliseconds AS LapMilliseconds,

    CAST(
        br.milliseconds / 1000.0
        AS DECIMAL(10,3)
    ) AS LapSeconds,

    br.RaceRank

FROM RaceRanking AS br

INNER JOIN dbo.races AS r
    ON br.raceId = r.raceId

INNER JOIN dbo.drivers AS d
    ON br.driverId = d.driverId

WHERE br.RaceRank <= 3

ORDER BY
    r.year,
    r.round,
    br.RaceRank;

USE Formula1DB;
GO

-- MOST FASTEST RECORDED LAPS IN FORMULA 1 HISTORY

WITH RankedLaps AS (

    SELECT

        lt.raceId,
        lt.driverId,
        lt.lap,
        lt.milliseconds,

        RANK() OVER (
            PARTITION BY lt.raceId
            ORDER BY lt.milliseconds ASC
        ) AS LapRank

    FROM dbo.lap_times AS lt

    WHERE lt.milliseconds > 0

)

SELECT TOP (10)

    d.driverId,

    CONCAT(d.forename, ' ', d.surname) AS DriverName,

    d.nationality,

    COUNT(*) AS FastestLapRecords,

    MIN(r.year) AS FirstFastestLapSeason,

    MAX(r.year) AS LastFastestLapSeason

FROM RankedLaps AS rl

INNER JOIN dbo.drivers AS d
    ON rl.driverId = d.driverId

INNER JOIN dbo.races AS r
    ON rl.raceId = r.raceId

WHERE rl.LapRank = 1

GROUP BY

    d.driverId,
    d.forename,
    d.surname,
    d.nationality

ORDER BY

    FastestLapRecords DESC,
    DriverName ASC;