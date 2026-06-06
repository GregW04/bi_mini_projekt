SELECT
    CAST(listing_id AS BIGINT) AS listing_id,
    CAST([date] AS DATE) AS calendar_date,
    CAST(available AS BIT) AS available,
    CAST(price AS DECIMAL(10, 2)) AS price,
    CAST(adjusted_price AS DECIMAL(10, 2)) AS adjusted_price,
    CAST(minimum_nights AS INT) AS minimum_nights,
    CAST(maximum_nights AS INT) AS maximum_nights
FROM {{ source('extract', 'Calendar') }}
