-- int_entity_onboarding_steps.sql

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
        entity.external_id as legal_entity_id,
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

onboarding_type as (
    select
        organization_id,
        min(event_at) as first_new_onboarding
    from
        {{ ref('int_amplitude_events') }}
    where
        event_action = 'View Product Recommendation'
        and
        product = 'gp'
    group by
        1
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['new_onboarding_framework_events.legal_entity_id','new_onboarding_framework_events.current_step']) }}
            as onboarding_step_id,
        entities.organization_id,
        'legal_entity' as profile_type,
        new_onboarding_framework_events.legal_entity_id,
        new_onboarding_framework_events.current_step,
        new_onboarding_framework_events.current_step_completed_at,
        new_onboarding_framework_events.checklist_type,
        entities.created_at as legal_entity_created_at,
        onboarding_type.organization_id is not null as is_new_gp_onboarding
    from new_onboarding_framework_events
        left join {{ ref('stg_deel_public__legal_entities') }} as entities
            on new_onboarding_framework_events.legal_entity_id = entities.legal_entity_id
        left join onboarding_type
            on
                entities.organization_id = onboarding_type.organization_id
                and new_onboarding_framework_events.current_step_completed_at >= onboarding_type.first_new_onboarding
)

select * from final
