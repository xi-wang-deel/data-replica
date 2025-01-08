-- int_entity_onboarding_pivoted.sql

{{
  config(
    materialized = 'table',
    schema = 'onboarding',
    unique_key = 'legal_entity_id',
    tags = ['hourly', 'onboarding']
  )
}}

{% set steps_raw = dbt_utils.get_column_values(
        table=ref('int_entity_onboarding_steps'),
        column='lower(current_step)',
        default=['None']
) %}

{% set steps_with_cleaned = [] %} -- This is very fragile logic due to upstream Eng changes in product, like a '-' column value. Adding this step as a fix for recurring pipeline errors
{% for step in steps_raw %}
    {% set _ = steps_with_cleaned.append({'raw': step, 'cleaned': step.replace('-', '_').replace('.', '_')}) %}
{% endfor %}

{% set checklist_types_raw = dbt_utils.get_column_values(
        table=ref('int_entity_onboarding_steps'),
        column='checklist_type',
        default=['None']
) %}

{% set checklist_types_with_cleaned = [] %} -- This is very fragile logic due to upstream Eng changes in product, like a '-' column value. Adding this step as a fix for recurring pipeline errors
{% for checklist_type in checklist_types_raw %}
    {% set _ = checklist_types_with_cleaned.append({'raw': checklist_type, 'cleaned': checklist_type.replace('-', '_').replace('.', '_')}) %}
{% endfor %}

with entity_data as (
    select
        entity.external_id as legal_entity_id,
        entity.entity_id as entity_id,
        lower(entity.type) as profile_type
    from {{ ref('stg_deel_onboarding__entities') }} as entity
    where lower(entity.type) = 'legal_entity'
),

base_steps as (
    select
        lower(replace(product.product_name, ' ', '_')) as checklist_type,
        entity_data.legal_entity_id as legal_entity_id,
        lower(replace(default_step.title, ' ', '_')) as step_name,
        step.completed_at as step_completed_at,
        step.visible as is_step_visible,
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
        inner join {{ ref('stg_deel_onboarding__default_steps') }} as default_step
            on step.default_step_id = default_step.default_step_id
),

completed_checklists as (
    select
        checklist_type,
        legal_entity_id,
        onboarding_completed_at
    from base_steps
    where onboarding_completed_at is not null
),

earliest_step_per_org as (
    select
        checklist_type,
        legal_entity_id,
        min(step_completed_at::timestamp) as earliest_step_completed_at
    from base_steps
    group by checklist_type, legal_entity_id
),

pivot_checklist_completions as (
    select
        legal_entity_id,
        max(case when checklist_type = 'product.global_payroll' then onboarding_completed_at end) as product_global_payroll_completed_at,
        max(case when checklist_type = 'product.payroll_activation' then onboarding_completed_at end) as product_payroll_activation_completed_at,
        max(case when checklist_type = 'product.peo_post_activation' then onboarding_completed_at end) as product_peo_post_activation_completed_at
    from completed_checklists
    group by legal_entity_id
),

pivot_earliest_step as (
    select
        legal_entity_id,
        max(case
            when checklist_type = 'product.global_payroll'
                then earliest_step_completed_at
        end)
            as earliest_product_global_payroll_step_completed_at,
        max(case
            when checklist_type = 'product.payroll_activation'
                then earliest_step_completed_at
        end)
            as earliest_product_payroll_activation_step_completed_at,
        max(case
            when checklist_type = 'product.peo_post_activation'
                then earliest_step_completed_at
        end)
            as earliest_product_peo_post_activation_step_completed_at
    from earliest_step_per_org
    group by legal_entity_id
),

pivot_steps as (
    select
        legal_entity_id,
        profile_type,
        legal_entity_created_at,
        {% for step in steps_with_cleaned %}
            max(case when current_step = '{{ step.raw }}' then current_step_completed_at end) as {{ step.cleaned }}_step_at,
        {% endfor %}
        {% for step in steps_with_cleaned %}
            {{ step.cleaned }}_step_at is not null as is_{{ step.cleaned }}_step_completed,
        {% endfor %}
        max(is_new_gp_onboarding) as is_new_gp_onboarding
    from
        {{ ref('int_entity_onboarding_steps') }}
    group by legal_entity_id, legal_entity_created_at, profile_type
),

pivot_visible_steps as (
    select
        legal_entity_id,
        {% for step in steps_with_cleaned %}
            boolor_agg(case when step_name = '{{ step.raw }}' then is_step_visible end) as is_{{ step.cleaned }}_step_visible
            {% if not loop.last %}, {% endif %}
        {% endfor %}
    from
        base_steps
    group by legal_entity_id
),

final as (
    select
        pivot_steps.legal_entity_id,
        pivot_steps.profile_type,
        pivot_steps.legal_entity_created_at,
        pivot_steps.is_new_gp_onboarding,
        {% for checklist_type in checklist_types_with_cleaned %}
            pivot_checklist_completions.{{ checklist_type.cleaned }}_completed_at,
        {% endfor %}
        {% for checklist_type in checklist_types_with_cleaned %}
            pivot_checklist_completions.{{ checklist_type.cleaned }}_completed_at is not null as is_{{ checklist_type.cleaned }}_completed,
        {% endfor %}
        {% for checklist_type in checklist_types_with_cleaned %}
            pivot_earliest_step.earliest_{{ checklist_type.cleaned }}_step_completed_at,
        {% endfor %}
        {% for step in steps_with_cleaned %}
            pivot_steps.{{ step.cleaned }}_step_at,
        {% endfor %}
        {% for step in steps_with_cleaned %}
            pivot_steps.is_{{ step.cleaned }}_step_completed,
        {% endfor %}
        {% for step in steps_with_cleaned %}
            pivot_visible_steps.is_{{ step.cleaned }}_step_visible
            {% if not loop.last %}, {% endif %}
        {% endfor %}
    from pivot_steps
        left join pivot_checklist_completions
            on pivot_steps.legal_entity_id = pivot_checklist_completions.legal_entity_id
        left join pivot_earliest_step
            on pivot_steps.legal_entity_id = pivot_earliest_step.legal_entity_id
        left join pivot_visible_steps
            on pivot_steps.legal_entity_id = pivot_visible_steps.legal_entity_id
)

select * from final
