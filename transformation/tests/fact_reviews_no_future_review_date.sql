SELECT *
FROM {{ ref('fact_reviews') }}
WHERE date_key > YEAR(GETDATE()) * 10000 + MONTH(GETDATE()) * 100 + DAY(GETDATE())
