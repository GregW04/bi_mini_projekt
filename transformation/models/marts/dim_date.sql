WITH review_bounds AS (
    SELECT CAST(MIN(review_date) AS DATE) AS min_date
    FROM {{ ref('stg_reviews') }}
),
calendar_bounds AS (
    SELECT CAST(MAX(calendar_date) AS DATE) AS max_date
    FROM {{ ref('stg_calendar') }}
),
date_bounds AS (
    SELECT r.min_date, c.max_date
    FROM review_bounds r
    CROSS JOIN calendar_bounds c
),
recursive_dates AS (
    SELECT min_date AS calendar_date, max_date
    FROM date_bounds

    UNION ALL

    SELECT DATEADD(DAY, 1, calendar_date), max_date
    FROM recursive_dates
    WHERE calendar_date < max_date
)
SELECT
    CAST(FORMAT(calendar_date, 'yyyyMMdd') AS INT) AS date_id,
    calendar_date AS [date],
    YEAR(calendar_date) AS calendar_year,
    DATEPART(QUARTER, calendar_date) AS quarter_number,
    MONTH(calendar_date) AS month_number,
    DATENAME(MONTH, calendar_date) AS month_name,
    DAY(calendar_date) AS day_of_month,
    DATENAME(WEEKDAY, calendar_date) AS day_of_week_name,
    CASE WHEN DATEPART(WEEKDAY, calendar_date) IN (1, 7) THEN 1 ELSE 0 END AS is_weekend,
    CASE
        WHEN MONTH(calendar_date) IN (12, 1, 2) THEN 'Winter'
        WHEN MONTH(calendar_date) IN (3, 4, 5) THEN 'Spring'
        WHEN MONTH(calendar_date) IN (6, 7, 8) THEN 'Summer'
        ELSE 'Autumn'
    END AS season
FROM recursive_dates
OPTION (MAXRECURSION 0)
