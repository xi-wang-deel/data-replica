-- fincrime_risk_scoring_client.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'machine_learning',
    tags = ['daily']
) }}

-- Define the scoring column names
{%
    set account_verification =
    [
        "score_user_verified",
        "score_recent",
        "score_login_recent",
        "score_duplicate_ic",
        "score_duplicate_eor",
        "score_onboarding_completed",
        "score_ever_blocked",
        "score_edd1_status",
        "score_edd2_status",
        "score_first_invoice_review",
        "score_changed_email",
        "score_changed_password"
    ]
%}

{%
    set basic_identity =
    [
        "score_citizen_country"
    ]
%}

{%
    set identity =
    [
        "score_admin_tag",
        "score_kyc_status",
        "score_changed_name_after_kyc"
    ]
%}

{%
    set contracts =
    [
        "score_aborted_contracts",
        "score_number_of_active_contracts",
        "score_aborted_contracts_rate"
    ]
%}

{%
    set client_payments =
    [
        "score_risky_payment_method_used",
        "score_client_kyc",
        "score_failed_charge_back",
        "score_periodic_automation_rule",
        "score_number_of_payment_methods",
        "score_paid_invoices",
        "score_periodic_failed_invoices",
        "score_periodic_canceled_invoices",
        "score_last_month_payment",
        "score_due_payments_rate",
        "score_has_chargebacks",
        "score_failed_payments_rate",
        "score_large_offcycles_rate",
        "score_first_successful_payment",
        "score_successful_payments_contract_ratio"
    ]
%}

{%
    set scoring_columns =
            account_verification +
            basic_identity +
            identity +
            contracts +
            client_payments
%}

{% set columns_string = scoring_columns | join(', ') %}

with signals as (
    select
        profile_id,
        is_blocked,

        -- Onboarding
        case when funnel_steps_number >= 3 then -1 else 0 end as score_user_verified, -- step 3 = USER_VERIFIED
        case when onboarding_current_step = 'ONBOARDING_COMPLETED' then -1 else 0 end as score_onboarding_completed,

        -- Profile
        score_recent,
        score_login_recent,
        score_kyc_status,

        -- Location
        case
            when citizen_country_risk = 'Low' then -1
            when citizen_country_risk in ('High', 'Extreme') then 1
            else 0
        end as score_citizen_country,
    
        -- Duplicate profiles
        case when num_of_duplicate_ic > 0 then 1 else 0 end as score_duplicate_ic,
        case when num_of_duplicate_eor > 0 then 1 else 0 end as score_duplicate_eor,

        -- Admin tag
        score_admin_tag,

        -- Invoices / Payments
        used_risky_payment_method_last_7_months as score_risky_payment_method_used,
        score_failed_charge_back_last_7_months as score_failed_charge_back,
        score_first_invoice_review,
        case when number_of_paid_invoices > 3 then -1 else 0 end as score_paid_invoices,
        -- case when number_of_failed_invoices > 3 then 1 else 0 end as score_failed_invoices,
        -- case when number_of_canceled_invoices > 3 then 1 else 0 end as score_canceled_invoices,
        case when successful_payments_last_month > 1 then -1 else 1 end as score_last_month_payment,
        -- Rates | avoid devision by zero
        case when total_number_of_invoices > 0 then number_of_dued_payments / total_number_of_invoices else 0 end as score_due_payments_rate,
        -- case when total_number_of_invoices > 0 then number_of_chargebacks / total_number_of_invoices else 0 end as score_chargebacks_rate,
        case when number_of_chargebacks > 0 then 1 else 0 end as score_has_chargebacks,
        case when total_number_of_invoices > 0 then number_of_failed_invoices / total_number_of_invoices else 0 end as score_failed_payments_rate,
        case when total_number_of_invoices > 0 then number_of_large_offcycles / total_number_of_invoices else 0 end as score_large_offcycles_rate,
        case when first_successfull_payment < dateadd(month, -6, current_date()) then -1 else 1 end as score_first_successful_payment,
        case
            when div0null(average_monthly_successful_payments, total_number_of_contracts) > 1 then 1
            when div0null(average_monthly_successful_payments, total_number_of_contracts) > 5 then 1.5
            else 0
        end as score_successful_payments_contract_ratio,
        -- div0null(number_of_paid_invoices, number_of_active_contracts) as score_successful_payments_contract_ratio,
        
        -- Periodic variables
        round(has_automation_rule_last_month + has_automation_rule_last_6months + has_automation_rule_lifetime, 1) as score_periodic_automation_rule,
        round(has_failed_last_month + has_failed_last_6months + has_failed_lifetime, 1) as score_periodic_failed_invoices,
        round(has_canceled_last_month + has_canceled_last_6months + has_canceled_lifetime, 1) as score_periodic_canceled_invoices,

        -- Client
        score_client_kyc,

        -- Contracts
        case when total_number_of_contracts > 5 then 1 else 0 end as score_number_of_active_contracts,
        case when number_of_aborted_contracts > 1 then 1 else 0 end as score_aborted_contracts,
        -- Rates | avoid devision by zero
        case when total_number_of_contracts > 0 then number_of_aborted_contracts / total_number_of_contracts else 0 end as score_aborted_contracts_rate,

        
        -- Blocked
        score_ever_blocked,

        -- Changed info
        score_changed_email_last_week as score_changed_email,
        score_changed_password_last_week as score_changed_password,
        score_changed_name_after_kyc,

        -- Screening
        score_edd1_status,
        score_edd2_status,

        -- Payment methods
        case when number_of_payment_methods >= 5 then 1 else 0 end as score_number_of_payment_methods
    from
        {{ ref('fincrime_risk_scoring_client_features') }}
)

-- All information to be present in table - represents the risk scoring
select
    -- Information
    profile_id,
    is_blocked, -- To give max risk if blocked
    {{ columns_string }},
    {{ normalized_sum_of_columns(account_verification, 'is_blocked', 'account_verification_normalized_risk_score') }},
    {{ normalized_sum_of_columns(basic_identity, 'is_blocked', 'basic_identity_normalized_risk_score') }},
    {{ normalized_sum_of_columns(identity, 'is_blocked', 'identity_normalized_risk_score') }},
    {{ normalized_sum_of_columns(contracts, 'is_blocked', 'contracts_normalized_risk_score') }},
    {{ normalized_sum_of_columns(client_payments, 'is_blocked', 'client_payments_normalized_risk_score') }},
    {{ normalized_sum_of_columns(scoring_columns, 'is_blocked', 'normalized_risk_score') }}
from
    signals



