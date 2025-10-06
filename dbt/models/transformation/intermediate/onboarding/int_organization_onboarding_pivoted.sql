--int_organization_onboarding_pivoted.sql
{{
  config(
    materialized = 'table',
    schema = 'onboarding',
    tags = ['hourly', 'onboarding']
  )
}}

{% set steps = dbt_utils.get_column_values(
        table=ref('int_organization_onboarding_steps'),
        column='current_step',
        default=['None']
) %}

{% set steps = steps | reject('equalto', 'basic_create_client_account') | list %}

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
        product.product_slug as checklist_type,
        entity_data.organization_id,
        case
            when step.description = 'step.basic_create_client_account.description' then step.created_at
            else step.completed_at
        end as step_completed_at,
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
),

steps_completed as ( -- getting the count of mandatory total steps and completed steps for each organization
    select
        checklist_type,
        organization_id,
        count(case
            when checklist_type != 'setup_basic' or not is_dismissible then 1
        end) as total_steps,
        count(case
            when step_completed_at is not null and (checklist_type != 'setup_basic' or not is_dismissible) then 1
        end) as completed_steps,
        max(case
            when checklist_type != 'setup_basic' or not is_dismissible then step_completed_at
        end) as onboarding_completed_at
    from base_steps
    group by checklist_type, organization_id
),

completed_checklists as ( -- getting the completed mandatory checklists for each organization
    select
        checklist_type,
        organization_id,
        onboarding_completed_at
    from steps_completed
    where completed_steps >= total_steps
),

invoices as (
    select
        child.organization_id,
        min(child.paid_at) as first_paid_invoice_at
    from {{ ref('int_child_invoices') }} as child
    where child.is_paid = true
    group by all

    union all

    select
        payment_s.organization_id,
        min(payment_s.paid_at) as first_paid_invoice_at
    from {{ ref('int_payment_statements') }} as payment_s
    where payment_s.is_paid = true
    group by all
),

invoice_data_orgs as ( -- getting the first paid invoice date for each organization
    select
        organization_id,
        min(first_paid_invoice_at) as first_paid_invoice_at
    from invoices
    group by organization_id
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
        max(case when current_step = 'first_profile_completed' then current_step_completed_at end) as first_profile_completed_at,
        -- Override 'basic_create_client_account' step logic
        organization_created_at as basic_create_client_account_step_at,
        basic_create_client_account_step_at is not null as is_basic_create_client_account_step_completed
    from
        {{ ref('int_organization_onboarding_steps') }}
    group by
        organization_id, organization_created_at, profile_type
),

at_least_one_client as (
    select
        org_profiles.organization_id,
        min(profile_onboarding.current_step_completed_at) as at_least_one_client_completed_at
    from {{ ref('int_signup_and_onboarding') }} as profile_onboarding
        inner join {{ ref('stg_deel_public__organization_profiles') }} as org_profiles
            on profile_onboarding.profile_id = org_profiles.profile_id
    where lower(profile_onboarding.current_step) = 'profile_completed' or lower(profile_onboarding.current_step) = 'onboarding_completed'
    group by org_profiles.organization_id
),

ats_enabled as (
    select
        org.organization_id,
        f.created_at as enabled_timestamp
    from {{ ref('stg_deel_ats__organization_features') }} as f
        left join {{ ref('base_organization') }} as org
            on f.organization_id = org.organization_uuid
        inner join {{ ref('stg_deel_ats__features') }} as d
            on f.feature_id = d.features_id
    where
        d.slug = 'ats_base'
    qualify
        row_number() over (partition by f.organization_id order by f.created_at desc) = 1 and f.deleted_at is null
),

pre_final as (
    select
        pivot_steps.organization_id,
        pivot_steps.organization_created_at,
        pivot_steps.profile_type,
        -- 1. prefer the first_profile_completed_at date from pivot_steps if it's available
        -- 2. if first_profile_completed_at from pivot_steps is not available, use the at_least_one_client_completed_at date
        --    if at least one client belonging to the organization has completed their profile
        --    or onboarding step in their profile onboarding funnel
        coalesce(pivot_steps.first_profile_completed_at, at_least_one_client.at_least_one_client_completed_at) as signup_completed_at,
        invoice_data_orgs.first_paid_invoice_at,
        pivot_steps.basic_create_client_account_step_at,
        pivot_steps.is_basic_create_client_account_step_completed,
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
            on pivot_steps.organization_id = pivot_checklist_completions.organization_id
        left join invoice_data_orgs
            on pivot_steps.organization_id = invoice_data_orgs.organization_id
        left join at_least_one_client
            on pivot_steps.organization_id = at_least_one_client.organization_id
),

final as (
    select
        pre_final.organization_id,
        pre_final.organization_created_at,
        pre_final.profile_type,
        pre_final.signup_completed_at,
        pre_final.first_paid_invoice_at,

        -- Checklist completion timestamps
        pre_final.setup_basic_completed_at,
        pre_final.hris_activation_list_completed_at,
        pre_final.deel_ats_completed_at,

        -- Checklist completion flags
        pre_final.is_setup_basic_completed,
        pre_final.is_hris_activation_list_completed,
        pre_final.is_deel_ats_completed,

        -- Step completion timestamps
        pre_final.basic_create_client_account_step_at,
        pre_final.first_user_verified_step_at,
        pre_final.first_team_created_step_at,
        pre_final.basic_company_details_step_at,
        pre_final.first_profile_completed_step_at,
        pre_final.basic_add_people_step_at,
        pre_final.basic_setup_payment_step_at,
        pre_final.first_personal_details_completed_step_at,
        pre_final.basic_setup_time_off_step_at,
        pre_final.tell_us_about_your_organization_step_at,
        coalesce(pre_final.hris_activation_setup_time_off_step_at, pre_final.hris_activation_setup_time_off_section_step_at)
            as hris_activation_setup_time_off_step_at,
        coalesce(pre_final.hris_activation_invite_admins_step_at, pre_final.hris_activation_invite_admins_section_step_at)
            as hris_activation_invite_admins_step_at,
        pre_final.hris_activation_add_more_people_step_at,
        pre_final.hris_activation_create_workflow_step_at,
        pre_final.hris_activation_customize_worker_data_step_at,
        coalesce(pre_final.hris_activation_create_documents_step_at, pre_final.hris_activation_create_documents_section_step_at)
            as hris_activation_create_documents_step_at,
        pre_final.hris_activation_create_custom_report_step_at,
        pre_final.hris_activation_setup_worker_relations_step_at,
        pre_final.hris_activation_create_custom_widget_step_at,
        pre_final.hris_activation_setup_accounting_integrations_step_at,
        pre_final.hris_activation_setup_approval_policies_step_at,
        pre_final.hris_activation_upload_logo_step_at,
        pre_final.hris_activation_send_invites_step_at,
        pre_final.hris_activation_add_direct_employees_step_at,
        pre_final.deel_ats_explore_ats_step_at,
        pre_final.deel_ats_set_up_admin_step_at,
        pre_final.deel_ats_grant_worker_access_step_at,

        -- Step completion flags
        pre_final.is_basic_create_client_account_step_completed,
        pre_final.is_first_user_verified_step_completed,
        pre_final.is_first_team_created_step_completed,
        pre_final.is_basic_company_details_step_completed,
        pre_final.is_first_profile_completed_step_completed,
        pre_final.is_basic_add_people_step_completed,
        pre_final.is_basic_setup_payment_step_completed,
        pre_final.is_first_personal_details_completed_step_completed,
        pre_final.is_basic_setup_time_off_step_completed,
        pre_final.is_tell_us_about_your_organization_step_completed,
        coalesce(pre_final.is_hris_activation_setup_time_off_step_completed, pre_final.is_hris_activation_setup_time_off_section_step_completed)
            as is_hris_activation_setup_time_off_step_completed,
        coalesce(pre_final.is_hris_activation_invite_admins_step_completed, pre_final.is_hris_activation_invite_admins_section_step_completed)
            as is_hris_activation_invite_admins_step_completed,
        pre_final.is_hris_activation_add_more_people_step_completed,
        pre_final.is_hris_activation_create_workflow_step_completed,
        pre_final.is_hris_activation_customize_worker_data_step_completed,
        coalesce(pre_final.is_hris_activation_create_documents_step_completed, pre_final.is_hris_activation_create_documents_section_step_completed)
            as is_hris_activation_create_documents_step_completed,
        pre_final.is_hris_activation_create_custom_report_step_completed,
        pre_final.is_hris_activation_setup_worker_relations_step_completed,
        pre_final.is_hris_activation_create_custom_widget_step_completed,
        pre_final.is_hris_activation_setup_accounting_integrations_step_completed,
        pre_final.is_hris_activation_setup_approval_policies_step_completed,
        pre_final.is_hris_activation_upload_logo_step_completed,
        pre_final.is_hris_activation_send_invites_step_completed,
        pre_final.is_hris_activation_add_direct_employees_step_completed,
        pre_final.is_deel_ats_explore_ats_step_completed,
        pre_final.is_deel_ats_set_up_admin_step_completed,
        pre_final.is_deel_ats_grant_worker_access_step_completed,
        -- Calculated metrics
        datediff(minute, pre_final.signup_completed_at, pre_final.setup_basic_completed_at) as minutes_in_onboarding,
        datediff(day, pre_final.first_paid_invoice_at, pre_final.setup_basic_completed_at) <= 30 as is_activated_30days_after_onboarding,
        datediff(day, pre_final.first_paid_invoice_at, pre_final.setup_basic_completed_at) <= 60 as is_activated_60days_after_onboarding,
        datediff(minute, ats_enabled.enabled_timestamp, pre_final.deel_ats_completed_at) as minutes_in_deel_ats
    from pre_final
        left join ats_enabled
            on pre_final.organization_id = ats_enabled.organization_id
)

select *
from final
