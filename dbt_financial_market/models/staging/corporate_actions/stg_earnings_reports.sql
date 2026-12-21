{{ config(
    contract = { "enforced": true }
) }}

WITH extend_json AS (

    SELECT source,
           ingestion_ts,
           JSONB_ARRAY_ELEMENTS(json_list::JSONB) AS elem
    FROM {{ source('raw', 'earnings_reports') }}

),

renamed_and_typed AS (
    SELECT
       NULLIF( (elem->>'symbol'), '')::VARCHAR(50)                        AS symbol,
       NULLIF( (elem->>'date'), '')::DATE                                 AS date,
       TO_CHAR(NULLIF((elem->>'date'), '')::DATE, 'YYYYMMDD')::INTEGER    AS date_key,
       NULLIF( (elem->>'epsActual'), '')::NUMERIC(12,6)                   AS eps_actual,
       NULLIF( (elem->>'epsEstimated'), '')::NUMERIC(12,6)                AS eps_estimated,
       NULLIF( (elem->>'revenueActual'), '')::NUMERIC(20,2)               AS revenue_actual,
       NULLIF( (elem->>'revenueEstimated'), '')::NUMERIC(20,2)            AS revenue_estimated,
       NULLIF( (elem->>'lastUpdated'), '')::DATE                          AS last_updated,
       source,
       ingestion_ts
    FROM extend_json
)

SELECT *
FROM renamed_and_typed
WHERE symbol IS NOT NULL
    AND date_key IS NOT NULL