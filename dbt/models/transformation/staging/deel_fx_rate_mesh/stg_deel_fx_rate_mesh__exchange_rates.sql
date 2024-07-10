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
        rate,
        -- Booleans
        -- Timestamps
        -- Dates
        date,
        -- Semi-structured data
        created_at,
        updated_at

    from {{ source('deel_fx_rate_mesh', 'exchange_rates') }}
    where
        _fivetran_deleted = false
)

select *
from final
