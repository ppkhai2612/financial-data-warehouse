{{
    config(
        post_hook = create_index('date_key')
    )
}}

SELECT *
FROM {{ ref('stg_dim_date') }}