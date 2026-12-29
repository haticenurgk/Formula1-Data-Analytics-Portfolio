USE Formula1DB;
GO

-- FORMULA 1 RACE STATUS DISTRIBUTION

WITH StatusStatistics AS (

    SELECT

        s.statusId,
        s.status AS StatusName,

        COUNT(*) AS TotalRecords,

        COUNT(DISTINCT r.raceId) AS TotalRaces

    FROM dbo.results AS r

    INNER JOIN dbo.[status] AS s
        ON r.statusId = s.statusId

    GROUP BY
        s.statusId,
        s.status

)

SELECT

    StatusName,

    TotalRecords,

    TotalRaces,

    CAST(
        100.0 * TotalRecords /
        SUM(TotalRecords) OVER()
        AS DECIMAL(6,2)
    ) AS Percentage

FROM StatusStatistics

ORDER BY
    TotalRecords DESC;