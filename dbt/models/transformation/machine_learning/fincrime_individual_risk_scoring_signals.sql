-- fincrime_individual_risk_scoring_signals.sql

{{ config(
    materialized = 'table',
    schema = 'machine_learning',
    tags = ['daily']
) }}

{%- set risky_withdrawal_methods = "('pay_pal', 'binance', 'coinbase')" -%}

-- All information to be present in table - represents the risk scoring
select
    -- General
    profile_id,
    is_blocked, -- To give max risk if blocked

    ------------ Features ------------
    -- Profile
    score_recent,
    score_login_recent,
    score_kyc_status,
    score_legal_status,
    score_auto_approve_withdrawal,

    -- Onboarding
    case when funnel_steps_number >= 3 then -1 else 0 end as score_user_verified, -- step 3 = USER_VERIFIED
    case when onboarding_current_step = 'ONBOARDING_COMPLETED' then -1 else 0 end as score_onboarding_completed,

    -- Screening
    score_screening_type,
    score_screening_sanctions,
    score_kyc_doc_expiration,
    score_kyc_doc_type,

    -- Client
    score_client_exists,
    score_client_kyc,

    -- Contracts
    score_recent_contract,
    score_contract_scope,
    score_contract_type,
    score_contract_status,
    case when num_of_active_contracts > 5 then 1 else 0 end as score_number_of_active_contracts,

    -- Withdrawals
    used_risky_withdrawal_method_last_3_months as score_risky_withdrawal_method_used,
    case when num_of_successful_withdrawals > 3 then -1 else 1 end as score_successful_withdrawals,
    case when first_withdrawal_date < dateadd(day, +7, created_at) then 1 else 0 end as score_early_withdrawal,

    -- Withdrawal Methods
    case when num_of_withdrawal_methods > 5 then 1 else 0 end as score_many_withdrawal_methods,
    added_risky_withdrawal_method_last_month as score_risky_withdrawal_method_added,
    score_beneficiary_name,

    -- Admin tag
    score_admin_tag,

    -- Invoices / Payments
    score_failed_charge_back_last_7_months as score_failed_charge_back,
    case -- assumption that it is unlikely that a contractor has 3 new contracts at once
        when num_of_payment_cycles_up_to_7 < 3 then 1
        when num_of_payment_cycles_up_to_7 > 6 then -1
        else 0
    end as score_payment_cycles,
    used_risky_payment_method_last_7_months as score_risky_payment_method_used,
    case -- if more than 2 aborted in that period
            when num_of_aborted_payments_last_7_months > 3 then 1
            else 0
    end as score_aborted_payments,
    case when num_of_off_cycles_last_7_months > 0 then 1 else 0 end as score_off_cycles,

    -- RFI
    score_rfi,

    -- Changed info
    score_changed_email_last_week as score_changed_email,
    score_changed_password_last_week as score_changed_password,
    score_changed_name_after_kyc,

    -- Blocked
    score_ever_blocked,

    -- Duplicate profiles
    case when num_of_duplicate_client > 0 then 1 else 0 end as score_duplicate_client,
    case when num_of_duplicate_ic > 0 then 1 else 0 end as score_duplicate_ic,
    case when num_of_duplicate_eor > 0 then 1 else 0 end as score_duplicate_eor,

    -- Deel Card
    case
        when card_status = 'approved' then -1
        when card_status = 'rejected' then 1
        else 0
    end as score_card_eligibility,

    -- Balance
    score_negative_balance,

    -- Deel Advances
    case when num_of_overdue_advances > 0 then 1 else 0 end as score_overdue_advances,

    -- Location
    case
        when tax_residence_country_risk = 'Low' then -1
        when tax_residence_country_risk in ('High', 'Extreme') then 1
        else 0
    end as score_tax_residence_country,
    case
        when address_country_risk = 'Low' then -1
        when address_country_risk in ('High', 'Extreme') then 1
        else 0
    end as score_address_country,
    case
        when citizen_country_risk = 'Low' then -1
        when citizen_country_risk in ('High', 'Extreme') then 1
        when citizen_country_risk = 'Max' then 2
        else 0
    end as score_citizen_country
from
    {{ ref('fincrime_profile_risk_scoring_features') }}
where profile_type = 'contractor'