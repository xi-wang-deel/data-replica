--int_organization_onboarding_pivoted.sql
{{
  config(
    materialized = 'table',
    schema = 'onboarding',
    tags = ['hourly', 'onboarding']
  )
}}

{% set steps_raw = dbt_utils.get_column_values(
        table=ref('int_organization_onboarding_steps'),
        column='lower(current_step)',
        default=['None']
) %}

{% set steps_with_cleaned = [] %} -- This is very fragile logic due to upstream Eng changes in product, like a '-' column value. Adding this step as a fix for recurring pipeline errors
{% for step in steps_raw %}
    {% set _ = steps_with_cleaned.append({'raw': step, 'cleaned': step.replace('-', '_').replace('.', '_')}) %}
{% endfor %}

{% set checklist_types_raw = dbt_utils.get_column_values(
        table=ref('int_organization_onboarding_steps'),
        column='checklist_type',
        where="checklist_type != 'signup_step'",
        default=['None']
) %}

{% set checklist_types_with_cleaned = [] %} -- This is very fragile logic due to upstream Eng changes in product, like a '-' column value. Adding this step as a fix for recurring pipeline errors
{% for checklist_type in checklist_types_raw %}
    {% set _ = checklist_types_with_cleaned.append({'raw': checklist_type, 'cleaned': checklist_type.replace('-', '_').replace('.', '_')}) %}
{% endfor %}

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
        de_step.is_dismissible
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
    -- filtering out instances of steps with no completion date when there is a duplicate with a completion date
    qualify row_number() over (
        partition by entity_data.organization_id, checklist_type, de_step.title
        order by decode(step_completed_at, null, 1, 0)
    ) = 1
),

mandatory_steps_completed as ( -- getting the count of mandatory total steps and completed steps for each organization
    select
        checklist_type,
        organization_id,
        -- count only mandatory steps for 'set_up_basics' but all steps for other checklist types
        -- since 'set_up_basics' has optional steps but most orgs don't complete them
        count(case
            when checklist_type = 'set_up_basics' and not is_dismissible then 1
            when checklist_type != 'set_up_basics' then 1
        end) as total_steps,
        count(case
            when step_completed_at is not null and not is_dismissible then 1
        end) as completed_steps,
        max(case
            when not is_dismissible then step_completed_at
        end) as onboarding_completed_at
    from base_steps
    group by checklist_type, organization_id
),

completed_checklists as ( -- getting the completed checklists for each organization
    select
        checklist_type,
        organization_id,
        onboarding_completed_at
    from mandatory_steps_completed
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

earliest_step_per_org as ( -- getting the earliest step completed date for each organization
    select
        checklist_type,
        organization_id,
        min(step_completed_at::timestamp) as earliest_step_completed_at
    from base_steps
    group by checklist_type, organization_id
),

pivot_checklist_completions as (
    select
        organization_id,
        {% for checklist_type in checklist_types_with_cleaned %}
            max(case when checklist_type = '{{ checklist_type.raw }}' then onboarding_completed_at end) as {{ checklist_type.cleaned }}_completed_at
        {% if not loop.last %}, {% endif %}
        {% endfor %}
    from completed_checklists
    group by organization_id
),

pivot_earliest_step as (
    select
        organization_id,
        {% for checklist_type in checklist_types_with_cleaned %}
            max(case when checklist_type = '{{ checklist_type.raw }}' then earliest_step_completed_at end)
                as earliest_{{ checklist_type.cleaned }}_step_completed_at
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
        {% for step in steps_with_cleaned %}
            max(case when current_step = '{{ step.raw }}' then current_step_completed_at end) as {{ step.cleaned }}_step_at,
        {% endfor %}
        {% for step in steps_with_cleaned %}
            {{ step.cleaned }}_step_at is not null as is_{{ step.cleaned }}_step_completed,
        {% endfor %}
        max(case when current_step = 'first_profile_completed' then current_step_completed_at end) as first_profile_completed_at,
        max(current_step != 'connect_integrations' and checklist_type = 'set_up_basics' and is_new_setup_basics_onboarding)
            as is_onboarded_using_new_framework,
        max(checklist_type = 'deel_hr' and is_new_deel_hr_onboarding) as is_deel_hr_onboarded_using_new_framework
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

pre_final as (
    select
        pivot_steps.organization_id,
        pivot_steps.organization_created_at,
        pivot_steps.profile_type,
        -- 1. prefer the first_profile_completed_at date from pivot_steps if it's available
        -- 2. if first_profile_completed_at from pivot_steps is not available, use the at_least_one_client_completed_at date
        --    if at least one client belonging to the organization has completed their profile
        --    or onboarding step in their profile onboarding funnel
        case
            when pivot_steps.first_profile_completed_at is not null then pivot_steps.first_profile_completed_at
            when
                pivot_steps.first_profile_completed_at is null and at_least_one_client.at_least_one_client_completed_at is not null
                then at_least_one_client.at_least_one_client_completed_at
        end as signup_completed_at,
        pivot_steps.is_onboarded_using_new_framework,
        pivot_steps.is_deel_hr_onboarded_using_new_framework,
        invoice_data_orgs.first_paid_invoice_at,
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
            pivot_steps.is_{{ step.cleaned }}_step_completed
        {% if not loop.last %}, {% endif %}
        {% endfor %}
    from pivot_steps
        left join pivot_checklist_completions
            on pivot_steps.organization_id = pivot_checklist_completions.organization_id
        left join pivot_earliest_step
            on pivot_steps.organization_id = pivot_earliest_step.organization_id
        left join invoice_data_orgs
            on pivot_steps.organization_id = invoice_data_orgs.organization_id
        left join at_least_one_client
            on pivot_steps.organization_id = at_least_one_client.organization_id
),

final as (
    select
        organization_id,
        organization_created_at,
        profile_type,
        signup_completed_at,
        is_onboarded_using_new_framework,
        is_deel_hr_onboarded_using_new_framework,
        first_paid_invoice_at,
        product_setup_basic_completed_at,
        product_hris_completed_at,
        product_hris_activation_list_completed_at,
        is_product_setup_basic_completed,
        is_product_hris_completed,
        is_product_hris_activation_list_completed,
        earliest_product_setup_basic_step_completed_at,
        earliest_product_hris_step_completed_at,
        earliest_product_hris_activation_list_step_completed_at,
        step_basic_create_client_account_title_step_at,
        first_user_verified_step_at,
        first_team_created_step_at,
        step_basic_company_details_title_step_at,
        first_profile_completed_step_at,
        step_basic_add_people_title_step_at,
        step_deel_hr_setup_time_off_title_step_at,
        step_basic_setup_payment_title_step_at,
        step_deel_hr_add_people_title_step_at,
        first_personal_details_completed_step_at,
        connect_integrations_step_at,
        set_your_org_structure_step_at,
        step_hris_activation_setup_time_off_title_step_at,
        step_hris_activation_add_more_people_title_step_at,
        step_hris_activation_create_workflow_title_step_at,
        step_hris_activation_customize_worker_data_title_step_at,
        step_hris_activation_setup_worker_relations_title_step_at,
        is_step_basic_create_client_account_title_step_completed,
        is_first_user_verified_step_completed,
        is_first_team_created_step_completed,
        is_step_basic_company_details_title_step_completed,
        is_first_profile_completed_step_completed,
        is_step_basic_add_people_title_step_completed,
        is_step_deel_hr_setup_time_off_title_step_completed,
        is_step_basic_setup_payment_title_step_completed,
        is_step_deel_hr_add_people_title_step_completed,
        is_first_personal_details_completed_step_completed,
        is_connect_integrations_step_completed,
        is_set_your_org_structure_step_completed,
        is_step_hris_activation_setup_time_off_title_step_completed,
        is_step_hris_activation_add_more_people_title_step_completed,
        is_step_hris_activation_create_workflow_title_step_completed,
        is_step_hris_activation_customize_worker_data_title_step_completed,
        is_step_hris_activation_setup_worker_relations_title_step_completed
   from pre_final
)

select *
from final
