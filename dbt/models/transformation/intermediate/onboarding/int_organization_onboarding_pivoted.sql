{{
  config(
    materialized = 'table',
    schema = 'onboarding',
    tags = ['hourly', 'onboarding']
  )
}}

{% set steps = dbt_utils.get_column_values(
        table=ref('int_organization_onboarding_steps'),
        column='lower(current_step)',
        default=['None']
) %}

{% set checklist_types = dbt_utils.get_column_values(
        table=ref('int_organization_onboarding_steps'),
        column='checklist_type',
        where="checklist_type != 'signup_step'",
        default=['None']
) %}

with entity_data as (
    select
        entity.external_id as organization_id,
        entity.entity_id as entity_id,
        lower(entity.type) as profile_type
    from {{ ref('stg_deel_onboarding__entities') }} as entity
    where lower(entity.type) = 'organization'
),

base_steps as (
    select
        lower(replace(product.product_name, ' ', '_')) as checklist_type,
        entity_data.organization_id,
        step.completed_at as step_completed_at,
        checklist.completed_at as onboarding_completed_at
    from {{ ref('stg_deel_onboarding__checklists') }} as checklist
        inner join {{ ref('stg_deel_onboarding__active_products') }} as active_product
            on checklist.active_product_id = active_product.active_product_id
        inner join {{ ref('stg_deel_onboarding__products') }} as product
            on active_product.product_id = product.product_id
        inner join entity_data
            on checklist.entity_id = entity_data.entity_id
        inner join {{ ref('stg_deel_onboarding__steps') }} as step
            on checklist.checklist_id = step.checklist_id
        inner join {{ ref('stg_deel_onboarding__default_steps') }} as de_step
            on step.default_step_id = de_step.default_step_id
    where de_step.title != 'Create client account'
),

invoice_data_orgs as (
    select
        organization_id,
        min(paid_at) as first_paid_invoice_at
    from {{ ref('base_invoices') }}
    where is_paid = true
    group by organization_id
),

completed_checklists as (
    select
        checklist_type,
        organization_id,
        onboarding_completed_at
    from base_steps
    where onboarding_completed_at is not null
),

earliest_step_per_org as (
    select
        checklist_type,
        organization_id,
        min(coalesce(step_completed_at::timestamp, onboarding_completed_at::timestamp)) as earliest_step_completed_at
    from base_steps
    group by checklist_type, organization_id
),

pivot_checklist_completions as (
    select
        organization_id,
        {% for checklist_type in checklist_types %}
            max(case when checklist_type = '{{ checklist_type }}' then onboarding_completed_at end) as {{ checklist_type }}_completed_at
        {% if not loop.last %}, {% endif %}
        {% endfor %}
    from completed_checklists
    group by organization_id
),

pivot_earliest_step as (
    select
        organization_id,
        {% for checklist_type in checklist_types %}
            max(case when checklist_type = '{{ checklist_type }}' then earliest_step_completed_at end)
                as earliest_{{ checklist_type }}_step_completed_at
        {% if not loop.last %}, {% endif %}
        {% endfor %}
    from earliest_step_per_org
    group by organization_id
),

pivot_steps as (
    select
        organization_id,
        organization_created_at,
        profile_type,
        {% for step in steps %}
            max(case when current_step = '{{ step }}' then current_step_completed_at end) as {{ step }}_step_at,
        {% endfor %}
        {% for step in steps %}
            {{ step }}_step_at is not null as is_{{ step }}_step_completed,
        {% endfor %}
        max(current_step = 'first_profile_completed') as is_signup_completed,
        max(current_step != 'link_your_services' and checklist_type = 'set_up_basics' and is_new_setup_basics_onboarding)
            as is_onboarded_using_new_framework,
        max(checklist_type = 'deel_hr' and is_new_deel_hr_onboarding) as is_deel_hr_onboarded_using_new_framework
    from
        {{ ref('int_organization_onboarding_steps') }}
    group by
        organization_id, organization_created_at, profile_type
),

final as (
    select
        pivot_steps.organization_id,
        pivot_steps.organization_created_at,
        pivot_steps.profile_type,
        pivot_steps.is_onboarded_using_new_framework,
        pivot_steps.is_deel_hr_onboarded_using_new_framework,
        invoice_data_orgs.first_paid_invoice_at,
        {% for checklist_type in checklist_types %}
            pivot_checklist_completions.{{ checklist_type }}_completed_at,
        {% endfor %}
        {% for checklist_type in checklist_types %}
            pivot_checklist_completions.{{ checklist_type }}_completed_at is not null as is_{{ checklist_type }}_completed,
        {% endfor %}
        {% for checklist_type in checklist_types %}
            pivot_earliest_step.earliest_{{ checklist_type }}_step_completed_at,
        {% endfor %}
        {% for step in steps %}
            pivot_steps.{{ step }}_step_at,
        {% endfor %}
        {% for step in steps %}
            pivot_steps.is_{{ step }}_step_completed
        {% if not loop.last %}, {% endif %}
        {% endfor %}
    from pivot_steps
        left join pivot_checklist_completions
            on pivot_steps.organization_id = pivot_checklist_completions.organization_id
        left join pivot_earliest_step
            on pivot_steps.organization_id = pivot_earliest_step.organization_id
        left join invoice_data_orgs
            on pivot_steps.organization_id = invoice_data_orgs.organization_id
)

select * from final
