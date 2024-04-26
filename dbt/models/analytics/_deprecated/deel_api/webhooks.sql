-- webhooks.sql

{{
  config(
    materialized = 'table',
    unique_key = 'webhook_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'product',
    tags = ['hourly'],
    enabled = false
  )
}}

-- DEPRECATED: DO NOT USE!
with final as (
    select
        -- IDs
        webhook_id,
        organization_id,
        signing_key,

        -- Strings
        description,
        api_version,
        url,
        name,
        events,
        status,

        -- Numerics

        -- Booleans
        is_internal,
        is_hidden,

        -- Dates

        -- Timestamps
        created_at,
        updated_at,
        deleted_at

        -- Semi-structured data
    from {{ ref('stg_deel_oauth2__webhooks') }}
)

select *
from final
