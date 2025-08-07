-- int_entity_onboarding_pivoted.sql

{{
  config(
    materialized = 'table',
    schema = 'onboarding',
    unique_key = 'legal_entity_id',
    tags = ['hourly', 'onboarding']
  )
}}

{% set steps = dbt_utils.get_column_values(
        table=ref('int_entity_onboarding_steps'),
        column='current_step',
        default=['None']
) %}

{% set checklist_types = dbt_utils.get_column_values(
        table=ref('int_entity_onboarding_steps'),
        column='checklist_type',
        default=['None']
) %}

with peo_activation_dates as (
    select
        organization_id,
        min(created_at)::timestamp_ntz as peo_first_enabled_at
    from {{ ref('stg_deel_public__organization_events') }}
    where
        lower(event_type) = 'product_activation'
        and payload['activated']::boolean = true
        and lower(payload['product']::string) = 'deel_peo'
    group by
        all
),

entity_data as (
    select
        entity.external_id as legal_entity_id,
        entity.entity_id as entity_id,
        lower(entity.type) as profile_type
    from {{ ref('stg_deel_onboarding__entities') }} as entity
    where lower(entity.type) = 'legal_entity'
),

base_steps as (
    select
        product.product_slug as checklist_type,
        entity_data.legal_entity_id,
        step.completed_at as step_completed_at,
        de_step.is_dismissible,
        checklist.created_at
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
    where step.visible
    -- fetching the most recent checklist (temporary until product finds solution)
    qualify rank() over (
        partition by entity_data.legal_entity_id, product.product_slug
        order by checklist.created_at desc
    ) = 1
),

steps_completed as ( -- getting the count of mandatory total steps and completed steps for each organization
    select
        checklist_type,
        legal_entity_id,
        count(case
            when not is_dismissible then 1
        end) as total_steps,
        count(case
            when step_completed_at is not null and not is_dismissible then 1
        end) as completed_steps,
        max(case
            when not is_dismissible then step_completed_at
        end) as onboarding_completed_at
    from base_steps
    group by checklist_type, legal_entity_id
),

completed_checklists as ( -- getting the completed mandatory checklists for each organization
    select
        checklist_type,
        legal_entity_id,
        onboarding_completed_at
    from steps_completed
    where completed_steps >= total_steps
),

pivot_checklist_completions as (
    select
        legal_entity_id,
        {% for checklist_type in checklist_types %}
            max(case when checklist_type = '{{ checklist_type }}' then onboarding_completed_at end) as {{ checklist_type }}_completed_at
        {% if not loop.last %}, {% endif %}
        {% endfor %}
    from completed_checklists
    group by legal_entity_id
),

pivot_steps as (
    select
        legal_entity_id,
        organization_id,
        legal_entity_created_at,
        profile_type,
        {% for step in steps %}
            max(case when current_step = '{{ step }}' then current_step_completed_at end) as {{ step }}_step_at,
        {% endfor %}
        {% for step in steps %}
            {{ step }}_step_at is not null as is_{{ step }}_step_completed
        {% if not loop.last %}, {% endif %}
        {% endfor %}
    from
        {{ ref('int_entity_onboarding_steps') }}
    group by
        all
),

pre_final as (
    select
        pivot_steps.legal_entity_id,
        pivot_steps.organization_id,
        pivot_steps.profile_type,
        pivot_steps.legal_entity_created_at,
        {% for checklist_type in checklist_types %}
            pivot_checklist_completions.{{ checklist_type }}_completed_at,
        {% endfor %}
        {% for checklist_type in checklist_types %}
            pivot_checklist_completions.{{ checklist_type }}_completed_at is not null as is_{{ checklist_type }}_completed,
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
            on pivot_steps.legal_entity_id = pivot_checklist_completions.legal_entity_id
),

final as (
    select
        pre_final.legal_entity_id,
        pre_final.profile_type,
        pre_final.legal_entity_created_at,
        peo_activation.peo_first_enabled_at,
        pre_final.global_payroll_completed_at,
        pre_final.payroll_activation_completed_at,
        pre_final.peo_post_activation_completed_at,
        pre_final.is_global_payroll_completed,
        pre_final.is_payroll_activation_completed,
        pre_final.is_peo_post_activation_completed,
        pre_final.gp_activate_gp_step_at,
        pre_final.activate_payroll_step_at,
        pre_final.gp_add_people_step_at,
        pre_final.gp_upload_documents_step_at,
        pre_final.gp_first_payroll_cycle_step_at,
        pre_final.gp_pay_deposit_step_at,
        pre_final.gp_parallel_run_step_at,
        pre_final.peo_add_people_step_at,
        pre_final.peo_upload_documents_step_at,
        pre_final.peo_enroll_in_benefits_step_at,
        pre_final.is_gp_activate_gp_step_completed,
        pre_final.is_activate_payroll_step_completed,
        pre_final.is_gp_add_people_step_completed,
        pre_final.is_gp_upload_documents_step_completed,
        pre_final.is_gp_first_payroll_cycle_step_completed,
        pre_final.is_gp_pay_deposit_step_completed,
        pre_final.is_gp_parallel_run_step_completed,
        pre_final.is_peo_add_people_step_completed,
        pre_final.is_peo_upload_documents_step_completed,
        pre_final.is_peo_enroll_in_benefits_step_completed,
        datediff(minute, pre_final.payroll_activation_completed_at, pre_final.global_payroll_completed_at) as minutes_in_global_payroll,
        datediff(minute, pre_final.legal_entity_created_at, pre_final.payroll_activation_completed_at) as minutes_in_payroll_activation,
        datediff(minute, peo_activation.peo_first_enabled_at, pre_final.peo_post_activation_completed_at) as minutes_in_peo_post_activation
    from pre_final
        left join peo_activation_dates as peo_activation
            on pre_final.organization_id = peo_activation.organization_id
)

select *
from final
