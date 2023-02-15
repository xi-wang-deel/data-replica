{{
  config(
    materialized = 'view',
    schema = 'vitally_deel',
    tags = ['hourly'],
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
