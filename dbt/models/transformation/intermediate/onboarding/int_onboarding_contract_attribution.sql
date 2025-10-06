-- int_onboarding_contract_attribution.sql

{{
  config(
    materialized = 'table',
    schema = 'onboarding',
    tags = ['bi_daily']
  )
}}

with

contracts_attributed_union as (
    select * exclude(attributed_opportunity_id, attribution_strength, is_strong_attribution)

    from {{ ref('int_onboarding_contract_attribution_core') }}

    union all

    select * exclude(attributed_opportunity_id, attribution_strength, is_strong_attribution)

    from {{ ref('int_onboarding_contract_attribution_payroll') }}
),

final as (
    select
        -- IDs --
        contract_id,
        organization_id,
        legal_entity_id,
        attributed_success_plan_id,

        -- Strings --
        primary_product_code,
        contract_type,

        -- Booleans --

        -- Dates / Timestamps --
        contract_attribution_date

    from
        contracts_attributed_union
)

select *

from final