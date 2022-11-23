{{
  config(
    materialized = 'view',
    schema = 'dbt_vitally',
    tags = ['vitally', 'vitally_api'],
  )
}}

select
    -- IDs
    categoryid as category_id,

    -- Strings
    trim(regexp_replace(name, '[^[:ascii:]]')) as name,

    -- Numerics

    -- Booleans

    -- Dates

    -- Timestamps
    created_at,
    updated_at,
    dbt_updated_at

    -- JSON
from {{ ref('vitally_api_category') }}
