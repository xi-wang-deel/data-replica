-- stg_deel_eor_experience__offboarding_costs.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_eor_experience',
    tags = ['hourly']
  )
}}


with final as (
    select
        -- IDs
        id as offboarding_cost_id,
        offboarding_costs_calculations_contract_id,
        used_formula_id,


        -- Strings
        name,
        description,

        -- Numerics
        amount,
        amount_usd,

        -- Booleans
        -- Dates

        -- Timestamps
        created_at,
        updated_at

        -- Semi-structured data

    from
        {{ source('deel_eor_experience', 'offboarding_costs') }}
    where _fivetran_deleted = false

)

select *
from final
