-- stg_deel_benefits__contract_benefit_offerings.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_benefits',
    tags = ['hourly']
  )
}}

with final as (

    select
        -- IDs
        id as ba_contract_benefit_offering_id,
        ba_contract_benefit_id,
        provider_id,
        plan_id,
        ended_at,
        deleted_at::timestamp_tz as deleted_at,
        offered_at::timestamp_tz as offered_at
        -- Strings
        -- Numerics
        -- Booleans
        -- Dates
        -- Timestamps
        -- Semi-structured data
    from
        {{ source('deel_benefits_stream', 'contract_benefit_offerings') }}
    where "_meta/op" != 'd'

)

select *
from final
