-- stg_deel_it_public__exchange_rates

{{
  config(
    materialized = 'view',
    schema = 'deel_it_public',
    tags = ['bi_daily'],
  )
}}

with final as (
    select
        id,
        from_currency,
        to_currency,
        apply_on,
        rate,
        rate_type
    from {{ source('deelit_public_stream', 'exchange_rates') }}
    -- Estuary ingestion column to remove soft deletes
    where "_meta/op" != 'd'
)

select *
from final
