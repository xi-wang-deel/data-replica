-- int_entity_onboarding_steps.sql

{{
  config(
    materialized = 'table',
    schema = 'product',
    tags = ['hourly']
  )
}}

with new_onboarding_framework_events as ( -- obtaining the onboarding steps from the new onboarding framework as well as the checklist type (e.g. Set up basics, Global Payroll, Deel HR)
    select
        entity.external_id as entity_id,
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
        and lower(entity.type) = 'legal_entity'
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

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['all_events.entity_id','all_events.current_step']) }} as onboarding_step_id,
        entities.organization_id,
        all_events.entity_id,
        all_events.current_step,
        all_events.current_step_completed_at,
        all_events.checklist_type,
        entities.created_at as entity_created_at,
        dor.created_at::timestamp_ntz as organization_created_at,
        ios.cs_customer_tier
    from new_onboarding_framework_events as all_events
        left join {{ ref('stg_deel_public__legal_entities') }} as entities
            on all_events.entity_id = entities.legal_entity_id
        left join {{ ref('base_organization') }} as dor
            on entities.organization_id = dor.organization_id
        left join {{ ref('int_organization_salesforce') }} as ios
            on entities.organization_id = ios.organization_id

    -- removing orgs with deel client accounts (not created by a deel user and test accounts)
    where dor.organization_id not in (select organization_id from deel_organization_ids)
)

select * from final
