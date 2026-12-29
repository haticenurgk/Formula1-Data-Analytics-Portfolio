USE Formula1DB;
GO

-- FORMULA 1 GRAND PRIX DISTRIBUTION BY COUNTRY

SELECT

    c.country AS Country,

    COUNT(r.raceId) AS TotalRaces,

    COUNT(DISTINCT c.circuitId) AS TotalCircuits,

    COUNT(DISTINCT r.year) AS ActiveSeasons

FROM dbo.circuits AS c

INNER JOIN dbo.races AS r
    ON c.circuitId = r.circuitId

GROUP BY

    c.country

ORDER BY

    TotalRaces DESC,
    Country ASC;