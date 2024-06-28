-- int_organization_onboarding_steps.sql

{{
  config(
    materialized = 'table',
    schema = 'product',
    tags = ['hourly']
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
        coalesce(step.completed_at::timestamp, checklist.completed_at::timestamp) as current_step_completed_at,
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
        and coalesce(step.completed_at::timestamp, checklist.completed_at::timestamp) is not null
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

deel_organization_ids as ( -- obtaining the organization IDs of the deel client accounts
    select distinct org.organization_id
    from {{ ref('stg_deel_public__users') }} as user
        left join {{ ref('stg_deel_public__profile') }} as profile
            on user.user_id = profile.user_id
        left join {{ ref('stg_deel_public__organizations') }} as org
            on profile.last_organization_id = org.organization_id
    where
        (contains(user.email, 'deel.com') or contains(user.email, 'deel.wtf'))
        and org.organization_id is not null
        and profile.profile_type = 'client'
),

all_events as ( -- combining the setup steps with the new onboarding framework steps
    select * from base_org_events
    union all
    select * from new_onboarding_framework_org_events
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['all_events.organization_id','all_events.current_step']) }} as onboarding_step_id,
        all_events.organization_id,
        all_events.current_step,
        all_events.current_step_completed_at,
        all_events.checklist_type,
        dor.created_at::timestamp_ntz as organization_created_at,
        ios.cs_customer_tier
    from all_events
        left join {{ ref('base_organization') }} as dor
            on all_events.organization_id = dor.organization_id
        left join {{ ref('int_organization_salesforce') }} as ios
            on all_events.organization_id = ios.organization_id

    -- removing orgs with deel client accounts (not created by a deel user and test accounts)
    where all_events.organization_id not in (select organization_id from deel_organization_ids)
)

select * from final
