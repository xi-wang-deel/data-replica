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

        processed_at,
        created_at,
        updated_at,
        _fivetran_synced
        -- Semi-structured data

    from {{ source('deel_mobility', 'payment_plans') }}
    where
        _fivetran_deleted = false
)

select *
from final
