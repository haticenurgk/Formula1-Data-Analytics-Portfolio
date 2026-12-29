USE Formula1DB;
GO

-- DRIVER PERFORMANCE AND POINT PROGRESSION
-- Analysis Period: 1950-2024

WITH DriverSeasonProgress AS (

    SELECT

        r.year AS Season,
        r.round AS RoundNumber,
        r.raceId,
        r.name AS GrandPrix,
        r.[date] AS RaceDate,

        d.driverId,
        CONCAT(d.forename, ' ', d.surname) AS DriverName,

        ds.points AS CumulativePoints,
        ds.position AS ChampionshipPosition,
        ds.wins AS SeasonWins

    FROM dbo.driver_standings AS ds

    INNER JOIN dbo.races AS r
        ON ds.raceId = r.raceId

    INNER JOIN dbo.drivers AS d
        ON ds.driverId = d.driverId

),

ProgressComparison AS (

    SELECT

        *,

        LAG(CumulativePoints) OVER (
            PARTITION BY driverId, Season
            ORDER BY RoundNumber, raceId
        ) AS PreviousPoints,

        LAG(ChampionshipPosition) OVER (
            PARTITION BY driverId, Season
            ORDER BY RoundNumber, raceId
        ) AS PreviousPosition,

        LEAD(CumulativePoints) OVER (
            PARTITION BY driverId, Season
            ORDER BY RoundNumber, raceId
        ) AS NextPoints,

        LEAD(ChampionshipPosition) OVER (
            PARTITION BY driverId, Season
            ORDER BY RoundNumber, raceId
        ) AS NextPosition

    FROM DriverSeasonProgress

)

SELECT

    Season,
    RoundNumber,
    GrandPrix,
    DriverName,

    CumulativePoints,

    PreviousPoints,

    CumulativePoints - PreviousPoints
        AS PointsGainedSincePreviousRecord,

    ChampionshipPosition,

    PreviousPosition,

    PreviousPosition - ChampionshipPosition
        AS PositionChange,

    NextPoints,
    NextPosition,

    SeasonWins

FROM ProgressComparison

ORDER BY
    Season,
    DriverName,
    RoundNumber;