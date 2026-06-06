SELECT
    c.listing_id,
    CAST(FORMAT(c.calendar_date, 'yyyyMMdd') AS INT) AS date_id,
    c.price,
    c.adjusted_price,
    c.available,
    c.minimum_nights,
    c.maximum_nights
FROM {{ ref('stg_calendar') }} c
