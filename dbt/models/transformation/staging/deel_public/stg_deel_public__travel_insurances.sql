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
        activated_at,
        created_at,
        cancelled_at


        -- Semi-structured data

    from {{ source('deel_public', 'travel_insurances') }}
    where _fivetran_deleted = false
    -- ToDo: remove this condition once the travel insurance has been correctly updated cf https://letsdeel.atlassian.net/browse/DP-1048
    and travel_insurance_id != 33890
)

select *
from final
