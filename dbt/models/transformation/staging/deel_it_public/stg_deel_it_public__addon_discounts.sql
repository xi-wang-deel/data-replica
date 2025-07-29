-- stg_deel_it_public__addon_discounts

{{
  config(
    materialized = 'view',
    schema = 'deel_it_public',
    tags = ['bi_daily']
  )
}}

with source as (

    select
        id,
        addon_id,
        durations_from,
        durations_to,
        coalesce(durations_to, durations_from, 0) - coalesce(durations_from, 0) as durations,
        trim(array_to_string(payment_schemas::array, ', '), '{}') as payment_schemas,
        discount / 100 as discount_percent
    from {{ source('deelit_public_stream', 'addon_discounts') }}
    -- Estuary ingestion column to remove soft deletes
    where "_meta/op" != 'd'

),

ranked_by_id as (

    select
        id,
        addon_id,
        durations_from,
        durations_to,
        durations,
        payment_schemas,
        discount_percent,
        row_number() over (
            partition by addon_id, durations, payment_schemas
            order by id desc
        ) as idx_desc
    from source

),

final as (

    select
        id,
        addon_id,
        durations_from,
        durations_to,
        durations,
        payment_schemas,
        discount_percent
    from ranked_by_id
    where idx_desc = 1

)

select *
from final
