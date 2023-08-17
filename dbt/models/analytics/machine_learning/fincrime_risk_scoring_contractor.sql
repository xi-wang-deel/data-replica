-- fincrime_risk_scoring_contractor.sql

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
        "score_legal_status",
        "score_login_recent",
        "score_duplicate_ic",
        "score_duplicate_eor",
        "score_duplicate_client",
        "score_onboarding_completed",
        "score_ever_blocked",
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
        "score_tax_residence_country",
        "score_address_country",
        "score_admin_tag",
        "score_kyc_status",
        "score_screening_type",
        "score_kyc_doc_type",
        "score_kyc_doc_expiration",
        "score_screening_sanctions",
        "score_changed_name_after_kyc"
    ]
%}

{%
    set contracts =
    [
        "score_recent_contract",
        "score_contract_type",
        "score_contract_status",
        "score_contract_scope",
        "score_number_of_active_contracts"
    ]
%}

{%
    set client_payments =
    [
        "score_payment_cycles",
        "score_risky_payment_method_used",
        "score_client_kyc",
        "score_client_exists",
        "score_failed_charge_back",
        "score_aborted_payments",
        "score_off_cycles"
    ]
%}

{%
    set deel_card =
    [
        "score_card_eligibility"
    ]
%}

{%
    set deel_advance =
    [
        "score_overdue_advances"
    ]
%}

{%
    set withdrawals =
    [
        "score_many_withdrawal_methods",
        "score_risky_withdrawal_method_added",
        "score_risky_withdrawal_method_used",
        "score_successful_withdrawals",
        "score_rfi",
        "score_auto_approve_withdrawal",
        "score_beneficiary_name",
        "score_early_withdrawal",
        "score_negative_balance"
    ]
%}

{%
    set scoring_columns =
            account_verification +
            basic_identity +
            identity +
            contracts +
            client_payments +
            deel_card +
            deel_advance +
            withdrawals
%}

{% set columns_string = scoring_columns | join(', ') %}

-- All information to be present in table - represents the risk scoring
select
    -- Information
    rs.profile_id,
    rs.is_blocked, -- To give max risk if blocked
    {{ columns_string }},
    {{ normalized_sum_of_columns(account_verification, 'rs.is_blocked', 'account_verification_normalized_risk_score') }},
    {{ normalized_sum_of_columns(basic_identity, 'rs.is_blocked', 'basic_identity_normalized_risk_score') }},
    {{ normalized_sum_of_columns(identity, 'rs.is_blocked', 'identity_normalized_risk_score') }},
    {{ normalized_sum_of_columns(contracts, 'rs.is_blocked', 'contracts_normalized_risk_score') }},
    {{ normalized_sum_of_columns(client_payments, 'rs.is_blocked', 'client_payments_normalized_risk_score') }},
    {{ normalized_sum_of_columns(deel_card, 'rs.is_blocked', 'deel_card_normalized_risk_score') }},
    {{ normalized_sum_of_columns(deel_advance, 'rs.is_blocked', 'deel_advance_normalized_risk_score') }},
    {{ normalized_sum_of_columns(withdrawals, 'rs.is_blocked', 'withdrawals_normalized_risk_score') }},
    {{ normalized_sum_of_columns(scoring_columns, 'rs.is_blocked', 'normalized_risk_score') }}
from {{ ref('fincrime_individual_risk_scoring_signals') }} rs
left join {{ ref('stg_deel_public__contract') }} c
    on c.contractor_profile_id = rs.profile_id 
        and c.contract_type = 'employee'
where c.contractor_profile_id is null -- To exclude EOR
