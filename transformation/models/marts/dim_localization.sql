{{
    config(
        materialized='incremental',
        unique_key='localization_key',
        incremental_strategy='delete+insert',
        on_schema_change='append_new_columns'
    )
}}

WITH listing_localities AS (
    SELECT
        neighbourhood_group_cleansed AS neighbourhood_group,
        neighbourhood_cleansed AS neighbourhood
    FROM {{ ref('stg_listings') }}
    {% if is_incremental() %}
    WHERE last_scraped >= (
        SELECT COALESCE(MAX(s.last_scraped), '1900-01-01')
        FROM {{ ref('stg_listings') }} AS s
        WHERE EXISTS (
            SELECT 1
            FROM {{ this }} AS d
            WHERE d.neighbourhood_group = s.neighbourhood_group_cleansed
              AND d.neighbourhood = s.neighbourhood_cleansed
        )
    )
    {% endif %}
),

reference_localities AS (
    SELECT
        neighbourhood_group,
        neighbourhood
    FROM {{ ref('stg_neighbourhoods') }}
),

combined AS (
    SELECT neighbourhood_group, neighbourhood FROM listing_localities
    UNION
    SELECT neighbourhood_group, neighbourhood FROM reference_localities
)

SELECT
    {{ dbt_utils.generate_surrogate_key(['neighbourhood_group', 'neighbourhood']) }} AS localization_key,
    neighbourhood_group,
    neighbourhood
FROM combined
