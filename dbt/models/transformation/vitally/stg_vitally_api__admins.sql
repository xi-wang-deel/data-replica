{{
  config(
    materialized = 'view',
    schema = 'dbt_vitally',
    tags = ['vitally', 'vitally_api'],
  )
}}

select
    -- IDs
    user_id,

    -- Strings
    name,
    email,
    license_status,

    -- Numerics

    -- Booleans

    -- Dates

    -- Timestamps
    dbt_updated_at

    -- JSON
from {{ ref('vitally_api_admins') }}
