-- stg_deel_public__final_payments.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select

        -- Primary key
        id as final_payment_id,

        -- IDs
        contractid as contract_id,
        creatorid as creator_id,

        -- Strings
        calculationtype as calculation_type,

        -- Numerics
        dailyrate as daily_rate,
        workweekstart as work_week_start,
        workweekend as work_week_end,
        customamount as custom_amount,
        remainingdays as remaining_days,

        -- Booleans
        -- Dates

        -- Timestamps
        finalcyclestart::timestamp_tz as final_cycle_start,
        finalcycleend::timestamp_tz as final_cycle_end,
        createdat::timestamp_tz as created_at,
        updatedat::timestamp_tz as updated_at

        -- Semi-structured data

    from {{ source('deel_public_stream', 'finalpayments') }}

)

select *
from final
