-- data_clients_compliance.sql

{{
  config(
    materialized = 'table',
    unique_key = 'client_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'product',
    tags = ['hourly'],
    enabled = false
  )
}}

with final as (
    select
        -- IDs
        client_id,
        organization_id,
        consumer_id,

        -- Strings
        name,
        status,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at

        -- Semi-structured data
    from {{ ref('stg_deel_oauth2__data_clients_compliance') }}
)

select *
from final
