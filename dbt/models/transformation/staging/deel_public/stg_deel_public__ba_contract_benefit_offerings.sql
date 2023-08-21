-- stg_deel_public__ba_contract_benefit_offerings.sql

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
        id as ba_contract_benefit_offering_id,
        ba_contract_benefit_id,
        provider_id,
        plan_id
        -- Strings
        -- Numerics
        -- Booleans
        -- Dates
        -- Timestamps
        -- Semi-structured data
    from 
        {{ source('deel_public', 'ba_contract_benefit_offerings') }}
    where _fivetran_deleted = false

)

select *
from final
