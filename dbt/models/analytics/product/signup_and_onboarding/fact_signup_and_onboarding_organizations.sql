-- fact_signup_and_onboarding_organizations.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'product',
    tags = ['hourly', 'product']
) }}

{% set steps = dbt_utils.get_column_values(
        table=ref('stg_deel_public__organization_events'),
        column='onboarding_step'
) %}

with dim_signup_and_onboarding_steps_organizations as (
    select *
    from {{ ref('dim_signup_and_onboarding_steps_organizations') }}
),

invoice_data_orgs as (
    select
        organization_id,
        min(paid_at) as first_paid_invoice_at
    from {{ ref('base_invoices') }}
    where is_paid = true
    group by 1
),

signup_and_onboarding_completed_at as (
    select
        organization_id,
        max(case when current_step = upper('profile_completed') then current_step_completed_datetime end) as signup_completed_datetime,
        max(case when current_step = upper('onboarding_completed') then current_step_completed_datetime end) as onboarding_completed_datetime,
        datediff(minute, signup_completed_datetime, onboarding_completed_datetime) as minutes_in_onboarding
    from dim_signup_and_onboarding_steps_organizations
    group by 1
),

completed_signup_but_no_onboarding_started as (
    select
        organization_id,
        count(case when current_step = upper('profile_completed') then current_step end) as signup_completed,
        count(case when signup_or_onboarding_step = 'onboarding_step' then current_step end) as onboarding_steps,
        true as completed_signup_no_onboarding_started
    from dim_signup_and_onboarding_steps_organizations
    group by 1
    having onboarding_steps = 0 and signup_completed = 1
),

all_signup_and_onboarding_steps as (
    select
        o.organization_id,
        {% for step in steps %}
            min(case when o.current_step = '{{ step | upper }}' then o.current_step_completed_datetime end) as {{ step }}_step_datetime,
        {% endfor %}
        iff(create_a_contract_step_datetime is null, false, true) as is_first_contract_created,
        iff(first_team_created_step_datetime is null, false, true) as is_first_team_created,
        -- iff(link_services_step_datetime is null, false, true) as are_services_linked,
        iff(onboarding_completed_step_datetime is null, false, true) as is_onboarding_completed,
        iff(first_profile_completed_step_datetime is null, false, true) as is_profile_completed,
        iff(provide_your_company_details_step_datetime is null, false, true) as are_company_details_provided,
        iff(set_up_a_payment_method_step_datetime is null, false, true) as is_payment_method_set_up,
        iff(
            is_profile_completed = true
            and are_company_details_provided = true
            and is_first_contract_created = true
            and is_payment_method_set_up = true, true, false
        ) as all_onboarding_steps_completed
    from
        dim_signup_and_onboarding_steps_organizations as o
    where o.profile_type = 'organization'
    group by 1
),

remove_orgs_with_deel_accounts as (
    select distinct org.organization_id
    from {{ ref('dim_user') }} as user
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
    select distinct
        dso.organization_id,
        dso.created_date,
        dso.profile_type,
        soc.signup_completed_datetime,
        soc.onboarding_completed_datetime,
        ido.first_paid_invoice_at,
        soc.minutes_in_onboarding,
        case when datediff(minute, ido.first_paid_invoice_at, soc.onboarding_completed_datetime) <= 43200 then 'yes' end
            as activated_30days_after_onboarding,
        case when datediff(minute, ido.first_paid_invoice_at, soc.onboarding_completed_datetime) <= 86400 then 'yes' end
            as activated_60days_after_onboarding,
        nos.completed_signup_no_onboarding_started,
        {% for step in steps %}
            aso.{{ step }}_step_datetime,
        {% endfor %}
        aso.is_first_team_created,
        -- aso.are_services_linked,
        aso.is_profile_completed,
        aso.are_company_details_provided,
        aso.is_first_contract_created,
        aso.is_payment_method_set_up,
        aso.is_onboarding_completed,
        aso.all_onboarding_steps_completed
    from dim_signup_and_onboarding_steps_organizations as dso
        left join signup_and_onboarding_completed_at as soc
            on dso.organization_id = soc.organization_id
        left join invoice_data_orgs as ido
            on dso.organization_id = ido.organization_id
        left join completed_signup_but_no_onboarding_started as nos
            on dso.organization_id = nos.organization_id
        left join all_signup_and_onboarding_steps as aso
            on dso.organization_id = aso.organization_id
        left join remove_orgs_with_deel_accounts as rda
            on dso.organization_id = rda.organization_id
    where rda.organization_id is null -- removing orgs with deel client accounts (not created by a deel user and test accounts)
)

select * from final
