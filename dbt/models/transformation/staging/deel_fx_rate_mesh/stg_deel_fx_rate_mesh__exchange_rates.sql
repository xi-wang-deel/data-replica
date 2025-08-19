-- stg_deel_fx_rate_mesh__exchange_rates.sql

{{ config(
    materialized = 'view',
    schema = 'deel_fx_rate_mesh',
    unique_key = 'exchange_rates_id',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id as exchange_rates_id,
        -- Strings
        source_currency,
        destination_currency,
        provider,
        -- Numerics
        rate::number as rate,
        -- Booleans
        -- Timestamps
        -- Dates
        date,
        -- Semi-structured data
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

    from {{ source('deel_fx_rate_mesh_stream', 'exchange_rates') }}
    where
        "_meta/op" != 'd'
)

select *
from final
