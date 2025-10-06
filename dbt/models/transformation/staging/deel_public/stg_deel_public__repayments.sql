-- stg_deel_public__repayments.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as repayment_id,
        advanceid as advance_id,
        advance_external_repayment_id,

        -- Strings

        -- Numerics
        lefttopay as left_to_pay,
        -- Booleans

        -- Dates

        -- Timestamps
        createdat::timestamp_tz as created_at,
        updatedat::timestamp_tz as updated_at,

        -- Semi-structured data
        exchange_fees,
        rates as currency_rates
    from {{ source('deel_public_stream', 'repayments') }}
    where
        "_meta/op" != 'd'
        and deletedat is null
)

select *
from final
