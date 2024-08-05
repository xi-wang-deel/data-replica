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
        'signup_step' as checklist_type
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
        lower(replace(default_step.title, ' ', '_')) as current_step,
        step.completed_at::timestamp as current_step_completed_at,
        lower(replace(product.product_name, ' ', '_')) as checklist_type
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
        and lower(entity.type) = 'organization'
    -- fetching the most recent step
    qualify
        row_number()
            over (
                partition by entity.external_id, default_step.title
                order by coalesce(step.created_at::timestamp, checklist.completed_at::timestamp) asc
            )
        = 1
),

all_events as ( -- combining the setup steps with the new onboarding framework steps
    select * from base_org_events
    union all
    select * from new_onboarding_framework_org_events
),

onboarding_type as (
    select
        organization_id,
        max(iff(product = 'deel hr', 1, 0)) = 1 as deel_hr_new,
        max(iff(product = 'setup basics', 1, 0)) = 1 as sub_new,
        min(event_at) as first_new_onboarding
    from
        {{ ref('int_amplitude_events') }}
    where
        event_action = 'View Product Recommendation'
    group by
        1
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['all_events.organization_id','all_events.current_step']) }} as onboarding_step_id,
        'organization' as profile_type,
        all_events.organization_id,
        all_events.current_step,
        all_events.current_step_completed_at,
        all_events.checklist_type,
        dor.platform_created_at::timestamp_ntz as organization_created_at,

        coalesce(ot.sub_new, false) as is_new_setup_basics_onboarding,
        coalesce(ot.deel_hr_new, false) as is_new_deel_hr_onboarding


    from all_events
        left join {{ ref('base_organization') }} as dor
            on all_events.organization_id = dor.organization_id
        left join onboarding_type as ot
            on
                all_events.organization_id = ot.organization_id
                and all_events.current_step_completed_at >= ot.first_new_onboarding
)

select * from final
