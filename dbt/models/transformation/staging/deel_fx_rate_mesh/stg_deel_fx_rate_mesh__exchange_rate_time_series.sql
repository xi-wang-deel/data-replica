-- stg_deel_fx_rate_mesh__exchange_rate_time_series

{{ config(
    materialized = 'view',
    schema = 'deel_fx_rate_mesh',
    unique_key = 'exchange_rate_time_series_id',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id as exchange_rate_time_series_id,

        -- Strings
        source_currency,
        destination_currency,
        provider,

        -- Numerics
        bid,
        ask,
        mid,

        -- Booleans

        -- Timestamps
        exchange_rate_timestamp as exchange_rate_at,
        created_at,
        updated_at

        -- Dates

        -- Semi-structured data


    from {{ source('deel_fx_rate_mesh', 'exchange_rate_time_series') }}
    where
        _fivetran_deleted = false
)

select *
from final
