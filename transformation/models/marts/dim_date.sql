{{
    config(
        materialized='incremental',
        unique_key='date_key',
        incremental_strategy='delete+insert',
        on_schema_change='append_new_columns'
    )
}}

SELECT
    YEAR(date_day) * 10000 + MONTH(date_day) * 100 + DAY(date_day) AS date_key,
    CAST(date_day AS DATE) AS full_date,
    YEAR(date_day) AS year,
    DATEPART(QUARTER, date_day) AS quarter,
    MONTH(date_day) AS month,
    DATENAME(MONTH, date_day) AS month_name,
    DAY(date_day) AS day,
    (DATEDIFF(DAY, 0, date_day) % 7) + 1 AS day_of_week,
    DATENAME(WEEKDAY, date_day) AS day_name,
    DATEPART(ISO_WEEK, date_day) AS week_of_year,
    CAST(CASE WHEN (DATEDIFF(DAY, 0, date_day) % 7) IN (5, 6) THEN 1 ELSE 0 END AS BIT) AS is_weekend,
    CASE
        WHEN MONTH(date_day) IN (12, 1, 2) THEN 'Winter'
        WHEN MONTH(date_day) IN (3, 4, 5) THEN 'Spring'
        WHEN MONTH(date_day) IN (6, 7, 8) THEN 'Summer'
        ELSE 'Autumn'
    END AS season
FROM {{ ref('int_date_spine') }}
{% if is_incremental() %}
WHERE date_day > (SELECT COALESCE(MAX(full_date), '1900-01-01') FROM {{ this }})
{% endif %}
