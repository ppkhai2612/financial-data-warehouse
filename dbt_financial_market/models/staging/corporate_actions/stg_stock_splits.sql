{{ config(
    contract = { "enforced": true }
) }}

WITH extend_json AS (

    SELECT source,
           ingestion_ts,
           JSONB_ARRAY_ELEMENTS(json_list::JSONB) AS elem
    FROM {{ source('raw', 'stock_splits') }}

),

renamed_and_typed AS (
    SELECT
       NULLIF( (elem->>'symbol'), '')::VARCHAR(50)                     AS symbol,
       NULLIF( (elem->>'date'), '')::DATE                              AS date,
       TO_CHAR(NULLIF((elem->>'date'), '')::DATE, 'YYYYMMDD')::INTEGER AS date_key,
       NULLIF( (elem->>'numerator'), '' )::INTEGER                     AS numerator,  
       NULLIF( (elem->>'denominator'), '' )::INTEGER                   AS denominator,
       source,
       ingestion_ts
    FROM extend_json
)

SELECT *
FROM renamed_and_typed
WHERE symbol IS NOT NULL
    AND date_key IS NOT NULL