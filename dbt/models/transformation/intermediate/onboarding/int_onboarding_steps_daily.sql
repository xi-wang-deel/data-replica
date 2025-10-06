-- int_onboarding_steps_daily.sql

{{ config(
    materialized = 'incremental',
    unique_key = ['unique_key'],
    schema = 'onboarding',
    tags = ['onboarding', 'daily'],
    transient = false,
    full_refresh = false
) }}

with org_steps as (
    select
        current_step,
        checklist_type,
        'organization' as step_type
    from {{ ref('int_organization_onboarding_steps') }}
    group by all
),

entity_steps as (
    select
        current_step,
        checklist_type,
        'entity' as step_type
    from {{ ref('int_entity_onboarding_steps') }}
    group by all
),

contract_steps as (
    select
        current_step,
        checklist_type,
        'contract' as step_type
    from {{ ref('int_contract_checklist_onboarding_steps') }}
    group by all
),

unioned as (
    select * from org_steps
    union all
    select * from entity_steps
    union all
    select * from contract_steps
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['current_step', 'checklist_type', 'step_type', 'current_timestamp()']) }} as unique_key,
        current_step,
        checklist_type,
        step_type,
        current_timestamp() as run_date
    from unioned
)

select * from final
