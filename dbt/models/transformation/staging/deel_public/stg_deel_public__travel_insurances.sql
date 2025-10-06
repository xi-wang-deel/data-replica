-- stg_deel_public__travel_insurances.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['daily']
  )
}}

with final as (
    select
        -- IDs
        id as travel_insurance_id,
        public_id,
        hris_profile_id,
        contract_id,

        -- Strings
        pricing_plan,
        status,

        -- Numerics

        -- Booleans

        -- Dates
        next_invoicing_date,

        -- Timestamps
        activated_at::timestamp_tz as activated_at,
        created_at::timestamp_tz as created_at,
        cancelled_at::timestamp_tz as cancelled_at


        -- Semi-structured data

    from {{ source('deel_public_stream', 'travel_insurances') }}
    where "_meta/op" != 'd'
)

select *
from final
