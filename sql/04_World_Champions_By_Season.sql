USE Formula1DB;
GO

-- FORMULA 1 WORLD CHAMPIONS BY SEASON
-- Analysis Period: 1950-2024

WITH RankedRaces AS (

    SELECT
        raceId,
        year,
        name AS FinalGrandPrix,
        [date] AS FinalRaceDate,

        ROW_NUMBER() OVER (
            PARTITION BY year
            ORDER BY [date] DESC, round DESC, raceId DESC
        ) AS RaceRank

    FROM dbo.races

),

LastRace AS (

    SELECT
        raceId,
        year,
        FinalGrandPrix,
        FinalRaceDate

    FROM RankedRaces
    WHERE RaceRank = 1

),

FinalStandings AS (

    SELECT

        lr.year AS Season,

        lr.FinalGrandPrix,

        lr.FinalRaceDate,

        d.driverId,

        CONCAT(d.forename, ' ', d.surname) AS Champion,

        d.nationality,

        ds.points AS ChampionshipPoints,

        ds.position AS ChampionshipPosition,

        ds.wins AS SeasonWins,

        ROW_NUMBER() OVER (
            PARTITION BY lr.year
            ORDER BY
                ds.position ASC,
                ds.points DESC,
                ds.wins DESC,
                d.driverId ASC
        ) AS ChampionRank

    FROM LastRace AS lr

    INNER JOIN dbo.driver_standings AS ds
        ON lr.raceId = ds.raceId

    INNER JOIN dbo.drivers AS d
        ON ds.driverId = d.driverId

)

SELECT

    Season,

    Champion,

    nationality AS Nationality,

    ChampionshipPoints,

    SeasonWins,

    FinalGrandPrix,

    FinalRaceDate

FROM FinalStandings

WHERE ChampionRank = 1

ORDER BY Season;