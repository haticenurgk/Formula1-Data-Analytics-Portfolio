USE Formula1DB;
GO

-- FORMULA 1 RACE STATISTICS BY SEASON
-- Analysis Period: 1950-2024

WITH RacesPerSeason AS (

    SELECT
        s.year AS Season,

        COUNT(r.raceId) AS GrandPrixCount

    FROM dbo.seasons AS s

    LEFT JOIN dbo.races AS r
        ON s.year = r.year

    GROUP BY
        s.year
)

SELECT

    Season,

    GrandPrixCount,

    SUM(GrandPrixCount) OVER (
        ORDER BY Season
        ROWS BETWEEN UNBOUNDED PRECEDING
        AND CURRENT ROW
    ) AS CumulativeRaces

FROM RacesPerSeason

ORDER BY Season;