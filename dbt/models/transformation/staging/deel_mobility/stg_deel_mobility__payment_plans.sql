-- stg_deel_mobility__payment_plans.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_mobility',
    unique_key = 'payment_plan_id',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as payment_plan_id,
        process_quote_id,
        invoice_id,
        invoice_public_id,


        -- Strings
        payment_status,


        -- Numerics
        split,
        amount,
        percentage,

        -- Booleans

        -- Dates

        -- Timestamps

        processed_at::timestamp_tz as processed_at,
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        _record_merged_at::timestamp_tz as _fivetran_synced
        -- Semi-structured data

    from {{ source('deel_mobility_stream', 'payment_plans') }}
    where
        "_meta/op" != 'd'
)

select *
from final
