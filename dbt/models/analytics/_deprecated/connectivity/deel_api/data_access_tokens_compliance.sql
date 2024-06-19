-- data_access_tokens_compliance.sql

{{
  config(
    materialized = 'table',
    unique_key = 'access_token_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'product',
    tags = ['hourly'],
    enabled = false
  )
}}

with final as (
    select
        -- IDs
        access_token_id,
        organization_id,
        user_id,
        profile_id,
        client_id,

        -- Strings
        status,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at

        -- Semi-structured data
    from {{ ref('stg_deel_oauth2__data_access_tokens_compliance') }}
)

select *
from final
