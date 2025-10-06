-- netsuite_currencies

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'accounting',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        currency_id,

        -- Strings
        currency_name,
        symbol,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        _fivetran_synced

        -- Semi-structured data

    from {{ ref('stg_netsuite_deel__currencies') }}
)

select *
from final
