{{ config(
    contract = { "enforced": true }
) }}

WITH extend_json AS (

    SELECT source,
           ingestion_ts,
           JSONB_ARRAY_ELEMENTS(json_list::JSONB) AS elem
    FROM {{ source('raw', 'stock_quotes') }}

),

renamed_and_typed AS (
    SELECT
       NULLIF( (elem->>'symbol'), '')::VARCHAR(50)                                               AS symbol,
       NULLIF( (elem->>'name'), '')::VARCHAR(200)                                                AS company_name,
       to_timestamp(NULLIF(elem->>'timestamp', '')::NUMERIC)::DATE                               AS date,
       TO_CHAR(to_timestamp(NULLIF(elem->>'timestamp', '')::NUMERIC)::DATE, 'YYYYMMDD')::INTEGER AS date_key,
       NULLIF( (elem->>'price'), '')::NUMERIC(20,2)                                              AS stock_price,
       NULLIF( (elem->>'changePercentage'), '')::NUMERIC(10,6)                                   AS price_change_pct,
       NULLIF( (elem->>'change'), '')::NUMERIC(10,6)                                             AS price_change,
       Round(NULLIF( (elem->>'volume'), '')::NUMERIC, 0)::BIGINT                                 AS trading_volume,
       NULLIF( (elem->>'dayLow'), '')::NUMERIC(10,2)                                             AS day_low,
       NULLIF( (elem->>'dayHigh'), '')::NUMERIC(10,2)                                            AS day_high,
       NULLIF( (elem->>'yearHigh'), '')::NUMERIC(10,2)                                           AS year_high,
       NULLIF( (elem->>'yearLow'), '')::NUMERIC(10,2)                                            AS year_low,
       Round(NULLIF( (elem->>'marketCap'), '')::NUMERIC ,0)::BIGINT                              AS market_cap,
       NULLIF( (elem->>'priceAvg50'), '')::NUMERIC(12,4)                                         AS price_avg_50d,
       NULLIF( (elem->>'priceAvg200'), '')::NUMERIC(12,4)                                        AS price_avg_200d,
       NULLIF( (elem->>'exchange'), '')::VARCHAR(100)                                            AS exchange_code,
       NULLIF( (elem->>'open'), '')::NUMERIC(12,4)                                               AS open_price,
       NULLIF( (elem->>'previousClose'), '')::NUMERIC(12,4)                                      AS last_close_price,

       source,
       ingestion_ts
    FROM extend_json
)

SELECT *
FROM renamed_and_typed
WHERE symbol IS NOT NULL
    AND date_key IS NOT NULL