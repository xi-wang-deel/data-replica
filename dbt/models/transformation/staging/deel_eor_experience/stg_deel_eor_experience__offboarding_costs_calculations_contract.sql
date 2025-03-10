-- stg_deel_eor_experience__offboarding_costs_calculations_contract.sql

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
        id as offboarding_costs_calculations_contract_id,
        offboarding_costs_calculation_id,
        eor_contract_id,

        -- Strings
        termination_type,

        -- Numerics
        unused_days_to_be_paid,
        total_amount,
        total_amount_usd,

        -- Booleans
        -- Dates
        end_date,

        -- Timestamps
        created_at,
        updated_at

        -- Semi-structured data

    from
        {{ source('deel_eor_experience', 'offboarding_costs_calculations_contract') }}
    where _fivetran_deleted = false

)

select *
from final
