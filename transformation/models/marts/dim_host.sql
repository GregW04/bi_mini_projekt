{{
    config(
        materialized='incremental',
        unique_key='host_id',
        incremental_strategy='delete+insert',
        on_schema_change='append_new_columns'
    )
}}

WITH source_data AS (
    SELECT
        host_id,
        host_name,
        host_since,
        host_is_superhost,
        host_response_time,
        host_response_rate,
        host_acceptance_rate,
        host_listings_count,
        host_total_listings_count,
        host_has_profile_pic,
        host_identity_verified,
        last_scraped
    FROM {{ ref('stg_listings') }}
    {% if is_incremental() %}
    WHERE last_scraped >= (
        SELECT COALESCE(MAX(s.last_scraped), '1900-01-01')
        FROM {{ ref('stg_listings') }} AS s
        WHERE EXISTS (
            SELECT 1 FROM {{ this }} AS d WHERE d.host_id = s.host_id
        )
    )
    {% endif %}
),

ranked AS (
    SELECT
        *,
        ROW_NUMBER() OVER (PARTITION BY host_id ORDER BY last_scraped DESC) AS rn
    FROM source_data
)

SELECT
    host_id,
    host_name,
    host_since,
    host_is_superhost,
    host_response_time,
    host_response_rate,
    host_acceptance_rate,
    host_listings_count,
    host_total_listings_count,
    host_has_profile_pic,
    host_identity_verified,
    CASE
        WHEN host_listings_count = 1 THEN 'single-listing'
        WHEN host_listings_count BETWEEN 2 AND 10 THEN 'multi-listing'
        WHEN host_listings_count > 10 THEN 'mega-portfolio'
        ELSE 'single-listing'
    END AS host_type
FROM ranked
WHERE rn = 1
