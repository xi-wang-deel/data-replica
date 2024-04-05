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
        createdat as created_at,
        updatedat as updated_at,

        -- Semi-structured data
        exchange_fees,
        rates as currency_rates
    from {{ source('deel_public', 'repayments') }}
    where
        _fivetran_deleted = false
        and deletedat is null
)

select *
from final
