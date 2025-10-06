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
        try_to_number(amount::varchar) as amount,
        try_to_number(amount_usd::varchar) as amount_usd,

        -- Booleans
        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

        -- Semi-structured data

    from
        {{ source('deel_eor_experience_stream', 'offboarding_costs') }}
    where "_meta/op" != 'd'

)

select *
from final
