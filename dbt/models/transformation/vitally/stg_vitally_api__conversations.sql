{{
  config(
    materialized = 'view',
    schema = 'dbt_vitally',
    tags = ['vitally', 'vitally_api'],
  )
}}

select
    -- IDs
    conversation_id,
    external_id,

    -- Strings
    subject,

    -- Numerics

    -- Booleans

    -- Dates

    -- Timestamps
    created_at,
    updated_at,
    dbt_updated_at

    -- JSON
from {{ ref('vitally_api_conversations') }}
