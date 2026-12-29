USE Formula1DB;
GO

-- RACE COMPLETION AND RETIREMENT ANALYSIS
-- Analysis Period: 1950-2024

WITH RaceOutcomes AS (

    SELECT

        r.year AS Season,

        s.status AS StatusName,

        CASE

            WHEN s.status = 'Finished'
                 OR s.status LIKE '+%Lap%'
                THEN 'Classified Finisher'

            WHEN s.status LIKE '%Accident%'
                 OR s.status LIKE '%Collision%'
                THEN 'Accident / Collision'

            WHEN s.status LIKE '%Engine%'
                 OR s.status LIKE '%Gearbox%'
                 OR s.status LIKE '%Transmission%'
                 OR s.status LIKE '%Electrical%'
                 OR s.status LIKE '%Hydraulic%'
                 OR s.status LIKE '%Fuel%'
                 OR s.status LIKE '%Oil%'
                 OR s.status LIKE '%Water%'
                 OR s.status LIKE '%Clutch%'
                 OR s.status LIKE '%Suspension%'
                 OR s.status LIKE '%Brake%'
                 OR s.status LIKE '%Tyre%'
                 OR s.status LIKE '%Wheel%'
                 OR s.status LIKE '%Turbo%'
                 THEN 'Mechanical / Technical Failure'

            WHEN s.status IN ('Disqualified', 'Excluded')
                THEN 'Disqualified / Excluded'

            WHEN s.status IN (
                'Did not start',
                'Did not qualify',
                'Did not prequalify',
                'Withdrew'
            )
                THEN 'Did Not Start / Qualify / Withdrew'

            ELSE 'Other Non-Classified'

        END AS OutcomeCategory

    FROM dbo.results AS res

    INNER JOIN dbo.races AS r
        ON res.raceId = r.raceId

    INNER JOIN dbo.[status] AS s
        ON res.statusId = s.statusId

),

OutcomeStatistics AS (

    SELECT

        Season,

        OutcomeCategory,

        COUNT(*) AS TotalResults

    FROM RaceOutcomes

    GROUP BY
        Season,
        OutcomeCategory

)

SELECT

    Season,

    OutcomeCategory,

    TotalResults,

    SUM(TotalResults) OVER (
        PARTITION BY Season
    ) AS TotalSeasonResults,

    CAST(
        100.0 * TotalResults /
        SUM(TotalResults) OVER (
            PARTITION BY Season
        )
        AS DECIMAL(6,2)
    ) AS OutcomePercentage

FROM OutcomeStatistics

ORDER BY
    Season,
    TotalResults DESC;