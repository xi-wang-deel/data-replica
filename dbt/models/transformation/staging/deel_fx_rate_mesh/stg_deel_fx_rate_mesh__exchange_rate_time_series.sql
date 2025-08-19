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
        bid::number as bid,
        ask::number as ask,
        mid::number as mid,

        -- Booleans

        -- Timestamps
        exchange_rate_timestamp::timestamp_tz as exchange_rate_at,
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

        -- Dates

        -- Semi-structured data


    from {{ source('deel_fx_rate_mesh_stream', 'exchange_rate_time_series') }}
    where
        "_meta/op" != 'd'
)

select *
from final
