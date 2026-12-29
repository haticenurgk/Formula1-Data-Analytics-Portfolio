USE Formula1DB;
GO

-- CONSTRUCTOR SEASONAL PERFORMANCE
-- Analysis Period: 1950-2024

WITH ConstructorSeasonTotals AS (

    SELECT

        r.year AS Season,

        c.constructorId,

        c.name AS ConstructorName,

        c.nationality,

        MAX(cs.points) AS SeasonPoints,

        MAX(cs.wins) AS SeasonWins

    FROM dbo.constructor_standings AS cs

    INNER JOIN dbo.races AS r
        ON cs.raceId = r.raceId

    INNER JOIN dbo.constructors AS c
        ON cs.constructorId = c.constructorId

    GROUP BY
        r.year,
        c.constructorId,
        c.name,
        c.nationality

),

RankedConstructors AS (

    SELECT

        *,

        DENSE_RANK() OVER (
            PARTITION BY Season
            ORDER BY SeasonPoints DESC, SeasonWins DESC
        ) AS SeasonRank,

        SUM(SeasonPoints) OVER (
            PARTITION BY Season
        ) AS TotalSeasonPoints

    FROM ConstructorSeasonTotals

)

SELECT

    Season,

    SeasonRank,

    ConstructorName,

    nationality AS Nationality,

    SeasonPoints,

    SeasonWins,

    TotalSeasonPoints

FROM RankedConstructors

WHERE SeasonRank <= 3

ORDER BY
    Season,
    SeasonRank,
    ConstructorName;