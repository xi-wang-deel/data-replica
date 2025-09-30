-- rpt_onboarding_contract_attribution.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'onboarding',
    tags = ['bi_daily'],
) }}

with

contracts_attributed_union as (
    select * 

    from {{ ref('int_onboarding_contract_attribution_core') }}

    union all

    select *

    from {{ ref('int_onboarding_contract_attribution_payroll') }}
),

final as (
    select
        -- IDs --
        contract_id,
        organization_id,
        legal_entity_id,
        attributed_opportunity_id,
        attributed_success_plan_id,

        -- Strings --
        primary_product_code,
        contract_type,
        attribution_strength,

        -- Booleans --
        is_strong_attribution,

        -- Dates / Timestamps --
        contract_attribution_date

    from
        contracts_attributed_union
)

select *

from final