{{ config(
    contract = { "enforced": true }
) }}

WITH extend_json AS (

    SELECT source,
           ingestion_ts,
           JSONB_ARRAY_ELEMENTS(json_list::JSONB) AS elem
    FROM {{ source('raw', 'shares_float') }}

),

renamed_and_typed AS (
    SELECT
       NULLIF( (elem->>'symbol'), '')::VARCHAR(50)                                AS symbol,
       NULLIF( (elem->>'date'), '')::TIMESTAMP::DATE                              AS date,
       TO_CHAR(NULLIF((elem->>'date'), '')::TIMESTAMP::DATE, 'YYYYMMDD')::INTEGER AS date_key,
       NULLIF( (elem->>'freeFloat'), '' )::NUMERIC(12,6)                          AS free_float_pct,  
       Round(NULLIF((elem->>'floatShares'), '')::NUMERIC ,0)::BIGINT              AS float_shares,
       Round(NULLIF((elem->>'outstandingShares'), '')::NUMERIC, 0)::BIGINT        AS outstanding_shares,
       source,
       ingestion_ts
    FROM extend_json
)

SELECT *
FROM renamed_and_typed
WHERE symbol IS NOT NULL
    AND date_key IS NOT NULL