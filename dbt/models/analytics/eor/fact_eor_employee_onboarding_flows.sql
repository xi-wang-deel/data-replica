{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "eor",
    tags = ["hourly", "eor"]
) }}

select
    eof.onboarding_id,
    eof.eor_contract_id,
    case
        when eof.state_machine_instance['value'] = 'Active' then 'Active'
        when eof.state_machine_instance['value'] = 'NotStarted' then 'NotStarted'
        when eof.state_machine_instance['value'] = 'Cancelled' then 'Cancelled'
        when eof.state_machine_instance['value'] = 'PostOnboarding' then 'PostOnboarding'
        when eof.state_machine_instance['value'] = 'Onboarded' then 'Onboarded'
        when eof.state_machine_instance['value']['Onboarding'] is not null then 'Onboarding'
        when eof.state_machine_instance['value']['AwaitingCountersign'] is not null then 'AwaitingCountersign'
        else 'Other'
    end as current_step,

--Onboarding step
    eof.state_machine_instance['done'] as is_completed,
    eof.state_machine_instance['historyValue']['states']['Onboarding']['states']['ComplianceDocs']['current']::text as onboarding_compliance_docs_status,
    eof.state_machine_instance['historyValue']['states']['Onboarding']['states']['PayrollComplianceDetails']['current']::text as onboarding_payroll_and_compliance_details_status,
    eof.state_machine_instance['historyValue']['states']['Onboarding']['states']['WorkEligibility']['current']::text as onboarding_work_eligibility_status,
    eof.state_machine_instance['historyValue']['states']['Onboarding']['states']['EA']['current']::text as onboarding_ea_general_status,
    eof.state_machine_instance['historyValue']['states']['Onboarding']['states']['EA']['states']['EAAdditionalDetails']['current']::text as onboarding_ea_additional_details_status,
    eof.state_machine_instance['historyValue']['states']['Onboarding']['states']['EA']['states']['EASigning']['current']::text as onboarding_ea_signing_status,

--Awaiting Countersign step
    eof.state_machine_instance['historyValue']['states']['AwaitingEACounterSign']['current']['AffiliateCountersign']::text as awaiting_countersign_affiliate_status,
    eof.state_machine_instance['historyValue']['states']['AwaitingEACounterSign']['current']['BankDetails']::text as awaiting_countersign_bank_details_status,
    eof.state_machine_instance['historyValue']['states']['AwaitingEACounterSign']['current']['Deposit']::text as awaiting_countersign_deposit_status,
    created_at,
    updated_at

from
    {{ active_snapshot('eor_employee_onboarding_flows_snapshot') }} eof
