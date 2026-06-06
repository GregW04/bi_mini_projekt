WITH ranked AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY host_id
            ORDER BY last_scraped DESC, scrape_id DESC
        ) AS row_num
    FROM {{ ref('stg_listings') }}
)
SELECT
    host_id,
    COALESCE(host_name, 'UNKNOWN') AS host_name,
    host_since,
    host_is_superhost,
    COALESCE(host_response_time, 'UNKNOWN') AS host_response_time,
    host_response_rate,
    host_acceptance_rate,
    host_has_profile_pic,
    host_identity_verified,
    host_listings_count,
    host_total_listings_count,
    CASE
        WHEN host_listings_count = 1 THEN 'single-listing'
        WHEN host_listings_count < 10 THEN 'multi-listing'
        ELSE 'mega-portfolio'
    END AS host_type
FROM ranked
WHERE row_num = 1
