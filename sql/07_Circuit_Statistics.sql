USE Formula1DB;
GO

-- FORMULA 1 CIRCUIT STATISTICS
-- Analysis Period: 1950-2024

WITH CircuitStatistics AS (

    SELECT

        c.circuitId,

        c.name AS CircuitName,

        c.location AS Location,

        c.country AS Country,

        COUNT(r.raceId) AS TotalRaces,

        COUNT(DISTINCT r.year) AS ActiveSeasons,

        MIN(r.year) AS FirstRaceSeason,

        MAX(r.year) AS LastRaceSeason

    FROM dbo.circuits AS c

    LEFT JOIN dbo.races AS r
        ON c.circuitId = r.circuitId

    GROUP BY

        c.circuitId,
        c.name,
        c.location,
        c.country

)

SELECT TOP (10)

    CircuitName,

    Location,

    Country,

    TotalRaces,

    ActiveSeasons,

    FirstRaceSeason,

    LastRaceSeason

FROM CircuitStatistics

ORDER BY

    TotalRaces DESC,
    CircuitName ASC;