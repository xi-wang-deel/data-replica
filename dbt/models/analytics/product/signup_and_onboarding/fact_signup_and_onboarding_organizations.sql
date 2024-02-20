-- fact_signup_and_onboarding_organizations.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'product',
    tags = ['hourly', 'product']
) }}

with invoice_data_orgs as (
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
        max(case when current_step = 'PROFILE_COMPLETED' then current_step_completed_datetime end) as signup_completed_datetime,
        max(case when current_step = 'ONBOARDING_COMPLETED' then current_step_completed_datetime end) as onboarding_completed_datetime,
        datediff(minute, signup_completed_datetime, onboarding_completed_datetime) as minutes_in_onboarding
    from {{ ref('dim_signup_and_onboarding_steps_organizations') }}
    group by 1
),

completed_signup_but_no_onboarding_started as (
    select
        organization_id,
        count(case when current_step = 'PROFILE_COMPLETED' then current_step end) as signup_completed,
        count(case when signup_or_onboarding_step = 'onboarding_step' then current_step end) as onboarding_steps,
        true as completed_signup_no_onboarding_started
    from {{ ref('dim_signup_and_onboarding_steps_organizations') }}
    group by 1
    having onboarding_steps = 0 and signup_completed = 1
    order by 1
),

all_signup_and_onboarding_steps as (
    select
        o.organization_id,
        min(case
            when o.current_step = 'USER_REGISTERED' then o.current_step_completed_datetime
        end) as user_registered_step_datetime,
        min(case
            when o.current_step = 'USER_VERIFIED' then o.current_step_completed_datetime
        end) as user_verified_step_datetime,
        min(case
            when o.current_step = 'FIRST_TEAM_CREATED' then o.current_step_completed_datetime
        end) as first_team_created_step_datetime,
        min(case
            when o.current_step = 'PROFILE_COMPLETED' then o.current_step_completed_datetime
        end) as profile_completed_step_datetime,
        min(case
            when o.current_step = 'PROVIDE_YOUR_COMPANY_DETAILS' then o.current_step_completed_datetime
        end) as provide_your_company_details_step_datetime,
        min(case
            when o.current_step = 'CREATE_A_CONTRACT' then o.current_step_completed_datetime
        end) as create_a_contract_step_datetime,
        min(case
            when o.current_step = 'SET_UP_A_PAYMENT_METHOD' then o.current_step_completed_datetime
        end) as set_up_a_payment_method_step_datetime,
        min(case
            when o.current_step = 'ONBOARDING_COMPLETED' then o.current_step_completed_datetime
        end) as onboarding_completed_step_datetime,
        iff(user_registered_step_datetime is null, false, true) as is_user_registered,
        iff(user_verified_step_datetime is null, false, true) as is_user_verified,
        iff(first_team_created_step_datetime is null, false, true) as is_first_team_created,
        iff(profile_completed_step_datetime is null, false, true) as is_profile_completed,
        iff(provide_your_company_details_step_datetime is null, false, true) as are_company_details_provided,
        iff(create_a_contract_step_datetime is null, false, true) as is_first_contract_created,
        iff(set_up_a_payment_method_step_datetime is null, false, true) as is_payment_method_set_up,
        iff(onboarding_completed_step_datetime is null, false, true) as is_onboarding_completed,
        iff(
            is_profile_completed = true
            and are_company_details_provided = true
            and is_first_contract_created = true
            and is_payment_method_set_up = true, true, false
        ) as all_onboarding_steps_completed
    from
        {{ ref('dim_signup_and_onboarding_steps_organizations') }} as o
    where o.profile_type = 'organization'
    group by 1
),

remove_orgs_with_deel_accounts as (
    select distinct dorg.organization_id
    from {{ ref('dim_user') }} as du
        left join {{ ref('stg_deel_public__profile') }} as dp on du.user_id = dp.user_id
        left join {{ ref('stg_deel_public__organizations') }} as dorg on dp.last_organization_id = dorg.organization_id
    where
        (du.email like '%deel.com%' or du.email like '%deel.wtf%')
        and dorg.organization_id is not null
        and dp.profile_type = 'client'
)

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
    aso.user_registered_step_datetime,
    aso.user_verified_step_datetime,
    aso.first_team_created_step_datetime,
    aso.profile_completed_step_datetime,
    aso.provide_your_company_details_step_datetime,
    aso.create_a_contract_step_datetime,
    aso.set_up_a_payment_method_step_datetime,
    aso.onboarding_completed_step_datetime,
    aso.is_user_registered,
    aso.is_user_verified,
    aso.is_first_team_created,
    aso.is_profile_completed,
    aso.are_company_details_provided,
    aso.is_first_contract_created,
    aso.is_payment_method_set_up,
    aso.is_onboarding_completed,
    aso.all_onboarding_steps_completed
from {{ ref('dim_signup_and_onboarding_steps_organizations') }} as dso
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
order by 1
