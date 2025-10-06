-- fact_eor_offboarding_cost_calculations.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'eor',
    tags = ['hourly'],
  )
}}

with final as (

    select

        oc.offboarding_cost_id,
        occ.offboarding_costs_calculation_id,
        oc.offboarding_costs_calculations_contract_id,
        oc.used_formula_id,
        occc.eor_contract_id,
        occ.requester_profile_id,


        -- Strings
        oc.name,
        oc.description,
        occc.termination_type,

        -- Numerics
        oc.amount,
        oc.amount_usd,
        occc.unused_days_to_be_paid,
        occc.total_amount as total_calculation_amount,
        occc.total_amount_usd as total_calculation_amount_usd,

        -- Booleans
        -- Dates
        occc.end_date,

        -- Timestamps
        oc.created_at,
        oc.updated_at

    from {{ ref('stg_deel_eor_experience__offboarding_costs') }} as oc
        left join {{ ref('stg_deel_eor_experience__offboarding_costs_calculations_contract') }} as occc
            on oc.offboarding_costs_calculations_contract_id = occc.offboarding_costs_calculations_contract_id
        left join {{ ref('stg_deel_eor_experience__offboarding_costs_calculations') }} as occ
            on occc.offboarding_costs_calculation_id = occ.offboarding_costs_calculation_id

)

select *
from final
