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
        try_to_number(unused_days_to_be_paid::varchar) as unused_days_to_be_paid,
        try_to_number(total_amount::varchar) as total_amount,
        try_to_number(total_amount_usd::varchar) as total_amount_usd,

        -- Booleans
        -- Dates
        end_date,

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

        -- Semi-structured data

    from
        {{ source('deel_eor_experience_stream', 'offboarding_costs_calculations_contract') }}
    where "_meta/op" != 'd'

)

select *
from final
