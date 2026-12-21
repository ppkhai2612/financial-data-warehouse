{{ config(
    contract = { "enforced": true }
) }}

WITH extend_json AS (

    SELECT source,
           ingestion_ts,
           JSONB_ARRAY_ELEMENTS(json_list::JSONB) AS elem
    FROM {{ source('raw', 'company_dividends') }}

),

renamed_and_typed AS (
    SELECT
       NULLIF( (elem->>'symbol'), '')::VARCHAR(50)                       AS symbol,
       NULLIF( (elem->>'date'), '')::DATE                                AS date,
       TO_CHAR(NULLIF((elem->>'date'), '')::DATE, 'YYYYMMDD')::INTEGER   AS date_key,
       NULLIF( (elem->>'recordDate'), '')::DATE                          AS record_date,
       NULLIF( (elem->>'paymentDate'), '')::DATE                         AS payment_date,
       NULLIF( (elem->>'declarationDate'), '')::DATE                     AS declaration_date,
       NULLIF( (elem->>'adjDividend'), '')::NUMERIC(10,8)                AS adj_dividend,
       NULLIF( (elem->>'dividend'), '')::NUMERIC(10,8)                   AS dividend,
       NULLIF( (elem->>'yield'), '')::NUMERIC(12,8)                      AS yield,
       NULLIF( (elem->>'frequency'), '')::VARCHAR(50)                    AS frequency,
       source,
       ingestion_ts
    FROM extend_json
)

SELECT *
FROM renamed_and_typed
WHERE symbol IS NOT NULL
    AND date_key IS NOT NULL