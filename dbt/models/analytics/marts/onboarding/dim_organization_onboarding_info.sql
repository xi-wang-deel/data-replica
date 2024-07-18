-- dim_organization_onboarding_info

{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["postgres_rds_dimensions", "hourly", "transform"]
) }}

with onboarding_steps as (
    select
        o.organization_id,
        min(case
            when o.current_step = 'USER_REGISTERED' then o.current_step_completed_at
        end) as signed_up_to_deel_datetime,
        min(case
            when o.current_step = 'PROVIDE_YOUR_COMPANY_DETAILS' then o.current_step_completed_at
        end) as company_details_provided_datetime,
        min(ct.created_at) as first_contract_created_datetime,
        min(case
            when o.current_step = 'SET_UP_A_PAYMENT_METHOD' then o.current_step_completed_at
        end) as payment_method_setup_datetime,
        iff(signed_up_to_deel_datetime is null, false, true) as is_signed_up_to_deel,
        iff(company_details_provided_datetime is null, false, true) as has_company_details_provided,
        iff(first_contract_created_datetime is null, false, true) as is_first_contract_created,
        iff(payment_method_setup_datetime is null, false, true) as is_payment_method_setup,
        iff(
            is_signed_up_to_deel = true
            and has_company_details_provided = true
            and is_first_contract_created = true
            and is_payment_method_setup = true, true, false
        ) as has_all_onboarding_steps_completed
    from
        {{ ref('dim_signup_and_onboarding_organization_steps') }} as o
        left join {{ ref('int_contracts') }} as ct
            on
                o.organization_id = ct.organization_id
                and ct.created_at is not null
    where o.profile_type = 'organization'
    group by 1
),

onboarding_start_date_per_account as (
    select
        account_id,
        -- Increment by 1 as partition_date represents the day before DAG run (original snapshot solution uses day of
        -- DAG run)
        min(partition_date) + 1 as first_onboarding_date
    from {{ ref('int_salesforce_accounts_daily') }}
    where stage in ('Onboarding')
    group by 1
)

select
    org.organization_id,
    sd.first_onboarding_date as onboarding_started_datetime,
    iff(org.sf_stage = 'Onboarding', datediff('days', sd.first_onboarding_date, current_date()), null) as days_in_onboarding,

    os.is_signed_up_to_deel,
    os.signed_up_to_deel_datetime,

    os.has_company_details_provided,
    os.company_details_provided_datetime,

    os.is_first_contract_created,
    os.first_contract_created_datetime,

    os.is_payment_method_setup,
    os.payment_method_setup_datetime,

    os.has_all_onboarding_steps_completed,
    org.first_payment_date,
    greatest(
        os.signed_up_to_deel_datetime,
        os.first_contract_created_datetime,
        os.payment_method_setup_datetime,
        os.company_details_provided_datetime
    ) as checklist_complete_datetime
from
    {{ ref('dim_organization') }} as org
    left join onboarding_start_date_per_account as sd
        on org.account_id = sd.account_id
    left join onboarding_steps as os
        on org.organization_id = os.organization_id
