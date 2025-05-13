-- stg_deel_public_stream__finalpayments_live

{{
  config(
    materialized = 'view',
    schema = 'deel_public_stream',
    tags = ['ddd_source']
  )
}}

with final as (
    select
        -- Primary Key
        id as final_payment_id,

        -- IDs
        creatorid,
        contractid,

        -- Strings
        "_meta/op" as meta_op,
        calculationtype,

        -- Numerics
        workweekstart,
        dailyrate,
        remainingdays,
        customamount,
        workweekend,

        -- Booleans

        -- Dates

        -- Timestamps

        -- Semi-structured data

        -- Other
        finalcyclestart,
        updatedat,
        createdat,
        finalcycleend,
        flow_published_at

    from {{ source('deel_public_stream', 'finalpayments_live') }}
    where "_meta/op" != 'd'
)

select *
from final
