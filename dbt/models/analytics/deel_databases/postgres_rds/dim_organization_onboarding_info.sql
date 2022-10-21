{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["postgres_rds_dimensions", "hourly", "transform"]
) }}

with onboarding_steps as (
    select
        organization_id,
        min(case
                when current_step = 'USER_REGISTERED' then current_step_completed_datetime
            end) as signed_up_to_deel_datetime,
        min(case
                when current_step = 'PROVIDE_YOUR_COMPANY_DETAILS' then current_step_completed_datetime
            end) as company_details_provided_datetime,
        min(case
                when current_step = 'CREATE_A_CONTRACT' then current_step_completed_datetime
            end) as first_contract_created_datetime,
        min(case
                when current_step = 'SET_UP_A_PAYMENT_METHOD' then current_step_completed_datetime
            end) as payment_method_setup_datetime,
        min(current_step_completed_datetime) as onboarding_started_datetime,
        max(current_step_completed_datetime) as latest_step_completed_datetime,
        datediff(hours, onboarding_started_datetime, latest_step_completed_datetime) as onboarding_duration_hours,
        datediff(hours, onboarding_started_datetime, current_timestamp()) as time_from_onboaring_started_till_now_hours,
        iff(signed_up_to_deel_datetime is null, false, true) as is_signed_up_to_deel,
        iff(company_details_provided_datetime is null, false, true) as has_company_details_provided,
        iff(first_contract_created_datetime is null, false, true) as is_first_contract_created,
        iff(payment_method_setup_datetime is null, false, true) as is_payment_method_setup,
        case
            when is_signed_up_to_deel = true
                and has_company_details_provided = true
                and is_first_contract_created = true
                and is_payment_method_setup = true then true
            else false
        end as has_all_onboarding_steps_completed
    from
        {{ ref('dim_signup_and_onboarding_steps_organizations') }}
    where profile_type = 'organization'
    group by 1
)

select
    org.organization_id,
    'https://admin.deel.network/organizations/' || org.organization_id || '/overview' as admin_org_link,
    org.account_id as sf_account_id,
    org.name as organization_name,
    org.cs_customer_tier as admin_customer_tier,
    org.created_date as admin_created_date,
    asa.onboarding_status_c as sf_onboarding_status,
    asa.cs_customer_tier_c as sf_customer_tier,
    asa.stage_c as sf_stage,
    asa.onboarding_manager_account_owner_c,
    os.signed_up_to_deel_datetime,
    os.company_details_provided_datetime,
    os.first_contract_created_datetime,
    os.payment_method_setup_datetime,
    os.onboarding_started_datetime,
    os.latest_step_completed_datetime,
    os.onboarding_duration_hours,
    os.time_from_onboaring_started_till_now_hours,
    os.is_signed_up_to_deel,
    os.has_company_details_provided,
    os.is_first_contract_created,
    os.is_payment_method_setup,
    os.has_all_onboarding_steps_completed


from
    {{ ref('dim_organization') }} org
left join {{ ref('sf_accounts_snapshot') }} asa on asa.account_id = org.account_id and asa.dbt_valid_to is null
left join onboarding_steps os on os.organization_id = org.organization_id
where org.created_date >= '2022-09-22' -- Onboarding steps are available starting 22 Sept 2022