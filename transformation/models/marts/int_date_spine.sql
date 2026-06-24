{{
    config(
        materialized='view'
    )
}}

{% set min_date_expr %}
(
    SELECT CAST(MIN(bound_date) AS DATE)
    FROM (
        SELECT MIN(calendar_date) AS bound_date FROM {{ ref('stg_calendar') }}
        UNION ALL
        SELECT MIN(review_date) FROM {{ ref('stg_reviews') }}
        UNION ALL
        SELECT MIN(last_scraped) FROM {{ ref('stg_listings') }}
    ) AS all_bounds
)
{% endset %}

{% set max_date_expr %}
(
    SELECT DATEADD(DAY, 1, CAST(MAX(bound_date) AS DATE))
    FROM (
        SELECT MAX(calendar_date) AS bound_date FROM {{ ref('stg_calendar') }}
        UNION ALL
        SELECT MAX(review_date) FROM {{ ref('stg_reviews') }}
        UNION ALL
        SELECT MAX(last_scraped) FROM {{ ref('stg_listings') }}
    ) AS all_bounds
)
{% endset %}

{{ dbt_utils.date_spine(
    datepart="day",
    start_date=min_date_expr,
    end_date=max_date_expr
) }}
