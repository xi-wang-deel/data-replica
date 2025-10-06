-- int_organization_onboarding_steps.sql

{{
  config(
    materialized = 'table',
    schema = 'onboarding',
    tags = ['hourly', 'onboarding']
  )
}}


{% set signup_steps = [
    'first_user_verified',
    'first_team_created',
    'first_personal_details_completed',
    'first_profile_completed'
] %}


with base_org_events as ( -- obtaining the setup onboarding steps (these must be completed before proceeding to the onboarding checklists)
    select
        organization_id,
        lower(onboarding_step) as current_step,
        created_at as current_step_completed_at,
        'signup_step' as checklist_type,
        false as is_dismissible
    from {{ ref('stg_deel_public__organization_events') }}
    where
        lower(event_type) = 'onboarding_step_completed'
        and lower(onboarding_step) in ('{{ signup_steps | join("', '") }}')
    -- eliminating duplicates
    qualify row_number() over (partition by organization_id, lower(onboarding_step) order by created_at desc) = 1
),

new_onboarding_framework_org_events as ( -- obtaining the onboarding steps from the new onboarding framework as well as the checklist type (e.g. Set up basics, Global Payroll, Deel HR)
    select
        entity.external_id as organization_id,
        default_step.slug as current_step,
        case
            when step.description = 'step.basic_create_client_account.description' then step.created_at
            else step.completed_at::timestamp
        end as current_step_completed_at,
        product.product_slug as checklist_type,
        default_step.is_dismissible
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
        and (
            step.completed_at::timestamp is not null
            or (step.completed_at::timestamp is null and step.description = 'step.basic_create_client_account.description')
        )
        and lower(entity.type) = 'organization'
        and step.visible
),

all_events as ( -- combining the setup steps with the new onboarding framework steps
    select * from base_org_events
    union all
    select * from new_onboarding_framework_org_events
),

base as (
    select
        {{ dbt_utils.generate_surrogate_key(['all_events.organization_id','all_events.current_step']) }} as onboarding_step_id,
        'organization' as profile_type,
        all_events.organization_id,
        all_events.current_step,
        all_events.is_dismissible,
        all_events.checklist_type,
        dor.platform_created_at::timestamp_ntz as organization_created_at,
        case
            when all_events.checklist_type = 'signup_step'
                then all_events.current_step_completed_at -- For signup steps, use the original timestamp
            else greatest(all_events.current_step_completed_at, dor.platform_created_at::timestamp_ntz) -- For all others, apply the fix
        end as current_step_completed_at

    from all_events
        left join {{ ref('base_organization') }} as dor
            on all_events.organization_id = dor.organization_id
),

step_lag as (
    select
        *,
        coalesce(
            lag(current_step)
                over (partition by organization_id order by current_step_completed_at asc),
            'organization_created'
        ) as previous_step,
        coalesce(
            lag(current_step_completed_at)
                over (partition by organization_id order by current_step_completed_at asc),
            organization_created_at
        ) as previous_step_completed_at

    from base
),

step_durations as (
    select
        *,
        datediff(
            second,
            previous_step_completed_at,
            current_step_completed_at
        ) as seconds_spent_at_each_step
    from step_lag
),

final as (
    select
        onboarding_step_id,
        organization_id,
        current_step,
        is_dismissible,
        checklist_type,
        current_step_completed_at,
        organization_created_at,
        datediff(minute, organization_created_at, current_step_completed_at) as minutes_spent_since_org_creation,
        profile_type,
        previous_step,
        previous_step_completed_at,
        seconds_spent_at_each_step,
        seconds_spent_at_each_step / 60 as minutes_spent_at_each_step,
        sum(coalesce(seconds_spent_at_each_step / 60, 0))
            over (partition by organization_id order by current_step_completed_at asc)
            as total_time_spent_on_all_steps
    from
        step_durations
)

select * from final
