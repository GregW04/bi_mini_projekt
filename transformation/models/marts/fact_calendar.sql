{{
    config(
        materialized='incremental',
        unique_key='calendar_key',
        incremental_strategy='delete+insert',
        on_schema_change='append_new_columns'
    )
}}

SELECT
    {{ dbt_utils.generate_surrogate_key(['listing_id', 'calendar_date']) }} AS calendar_key,
    listing_id,
    calendar_date,
    YEAR(calendar_date) * 10000 + MONTH(calendar_date) * 100 + DAY(calendar_date) AS date_key,
    available,
    price,
    adjusted_price,
    minimum_nights,
    maximum_nights
FROM {{ ref('stg_calendar') }}
{% if is_incremental() %}
WHERE YEAR(calendar_date) * 10000 + MONTH(calendar_date) * 100 + DAY(calendar_date) >= (
    SELECT COALESCE(MAX(date_key), 0) FROM {{ this }}
)
{% endif %}
