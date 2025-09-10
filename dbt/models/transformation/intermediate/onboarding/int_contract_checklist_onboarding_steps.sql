-- int_contract_checklist_onboarding_steps.sql

{{
  config(
    materialized = 'table',
    schema = 'onboarding',
    unique_key = 'onboarding_step_id',
    tags = ['hourly']
  )
}}

with new_onboarding_framework_events as ( -- obtaining the onboarding steps from the new onboarding framework as well as the checklist type (e.g. Set up basics, Global Payroll, Deel HR)
    select
        entity.external_public_id as contract_oid,
        default_step.slug as current_step,
        step.completed_at::timestamp as current_step_completed_at,
        default_step.is_dismissible,
        product.product_slug as checklist_type,
        checklist.is_migrated,
        checklist.created_at
    from {{ ref('stg_deel_onboarding__checklists') }} as checklist
        inner join {{ ref('stg_deel_onboarding__steps') }} as step
            on checklist.checklist_id = step.checklist_id
        inner join {{ ref('stg_deel_onboarding__default_steps') }} as default_step
            on step.default_step_id = default_step.default_step_id
        inner join {{ ref('stg_deel_onboarding__entities') }} as entity
            on checklist.entity_id = entity.entity_id
        inner join {{ ref('stg_deel_onboarding__active_products') }} as active_product
            on checklist.active_product_id = active_product.active_product_id
        inner join {{ ref('stg_deel_onboarding__products') }} as product
            on active_product.product_id = product.product_id
    where
        lower(step.status) = 'done'
        and step.completed_at::timestamp is not null
        and lower(entity.type) = 'contract'
        and step.visible
    qualify rank() over (
        partition by step.default_step_id, entity.external_public_id
        order by checklist.created_at desc
    ) = 1
),

start_date as (
    select
        contract_oid,
        min(current_step_completed_at) as contract_created_at
    from new_onboarding_framework_events
    group by 1
),

base_data as (
    select
        replace(new_onboarding_framework_events.checklist_type, '_onboarding', '') as profile_type,
        new_onboarding_framework_events.contract_oid,
        new_onboarding_framework_events.current_step,
        new_onboarding_framework_events.current_step_completed_at,
        new_onboarding_framework_events.is_dismissible,
        new_onboarding_framework_events.checklist_type,
        new_onboarding_framework_events.is_migrated,
        least(con.created_at, sd.contract_created_at) as contract_created_at
    from new_onboarding_framework_events
        left join {{ ref('stg_deel_public__contract') }} as con
            on new_onboarding_framework_events.contract_oid = con.contract_oid
        left join start_date as sd
            on new_onboarding_framework_events.contract_oid = sd.contract_oid
),

step_durations as (
    select
        contract_oid,
        current_step,
        is_dismissible,
        checklist_type,
        is_migrated,
        current_step_completed_at,
        contract_created_at,
        profile_type,
        lag(current_step) over (partition by contract_oid order by current_step_completed_at asc) as previous_step,
        lag(current_step_completed_at) over (partition by contract_oid order by current_step_completed_at asc) as previous_step_completed_at,
        datediff(
            second,
            lag(current_step_completed_at) over (partition by contract_oid order by current_step_completed_at asc),
            current_step_completed_at
        ) as seconds_spent_at_each_step
    from base_data
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['contract_oid','current_step']) }} as onboarding_step_id,
        contract_oid,
        current_step,
        is_dismissible,
        checklist_type,
        is_migrated,
        current_step_completed_at,
        contract_created_at,
        profile_type,
        previous_step,
        previous_step_completed_at,
        seconds_spent_at_each_step,
        seconds_spent_at_each_step / 60 as minutes_spent_at_each_step,
        sum(coalesce(seconds_spent_at_each_step / 60, 0))
            over (partition by contract_oid order by current_step_completed_at asc)
            as total_time_spent_on_all_steps
    from
        step_durations
)

select *
from final
