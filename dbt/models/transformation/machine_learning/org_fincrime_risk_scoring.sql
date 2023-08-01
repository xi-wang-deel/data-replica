{{ config(
    materialized = "table",
    schema = "machine_learning",
    tags = ["daily"]
) }}

{%- set risky_withdrawal_methods = "('pay_pal', 'binance', 'coinbase')" -%}

with advances_info as (
    select
        profile_id,
        1 as score_overdue_advances
    from
        {{ ref('advances_snapshot') }}
    where
        status = 'overdue'
    group by
        profile_id
),

country_info as (
    select
        case
            when rating = 'Low' then -1
            when rating in ('High', 'Extreme') then 1
            else 0
        end as country_score,
        alpha_2
    from
        {{ ref('dim_country') }}
),

-- Deel balance scoring
balances as (
    select
        p.id as profile_id,
        date_trunc('day', t.created_at) as day,
        t.currency,
        sum(t.amount) as daily_amount
    from
        raw.deel_public.transaction t
    join
        raw.deel_public.profile p on p.id = t.user_id
    where
        t.deleted_at is null and p.profile_type = 'contractor' and p.id >= 0
    group by 1,2,3
),

accumulated_balances as (
    select
        b.*,
        sum(sum(daily_amount)) over (partition by profile_id, currency order by day) as cumulative_balance
    from balances b
    group by 1, 2, 3, 4
),

balance_info as (
    select
        case when max_by(cumulative_balance, day) < 0 then 1 else 0 end as score_negative_balance,
        profile_id
    from
        accumulated_balances
    group by profile_id
),

-- Card scoring
card_eligibility as (
    select
        profile_id,
        case
            when status = 'approved' then -1
            when status = 'rejected' then 1
            else 0
        end as score_card_eligibility
    from
        {{ ref('fact_poa_verifications') }}
),

-- Duplicates scoring
duplicate_profiles as (
    select
        d.profile_id,
        max(case when p.profile_type = 'client' then 1 else 0 end) as score_duplicate_client,
        max(case when p.profile_type = 'contractor' then 1 else 0 end) as score_duplicate_ic,
        max(case when p.is_eor = true then 1 else 0 end) as score_duplicate_eor
    from
        {{ source('machine_learning_analytics_deel', 'fincrime_duplicate_profiles') }} d
        join {{ ref('stg_deel_public__profile') }} p on d.duplicate_id = p.profile_id
    where
        p.profile_type in ('client', 'contractor')
    group by
        d.profile_id
),

-- Blocked scoring
ever_blocked as (
    select
        user_id,
        1 as score_ever_blocked
    from
        {{ ref('user_snapshot') }}
    group by
        user_id
    having
        max(is_blocked) = true
),

-- User info
user_info as (
    select
        user_id,
        case when password_changed_at >= dateadd(week, -1, current_date()) then 1 else 0 end as score_changed_password,
        is_blocked
    from
        {{ active_snapshot('user_snapshot') }}
),

-- Info change scoring
email_changed as (
    select
        user_id,
        1 as score_changed_email
        -- case when count(distinct email) > 1 then 1 else 0 end as score_changed_email -- replace having with this if more features to check
    from
        {{ ref('user_snapshot') }}
    where
        updated_at >= dateadd(week, -1, current_date())
    group by
        user_id
    having
        count(distinct email) > 1
),

name_changed as (
    select
        id as profile_id,
        1 as score_changed_name_after_kyc
    from
        {{ ref('deel_public__profile_snapshot') }}
    where
        lower(kyc) = 'approved'
    group by
        id
    having count(distinct name) > 1
),

-- RFI scoring
rfi_info as (
    select
        tr.profile_id,
        1 as score_rfi
    from {{ ref('withdrawal_notifications') }} wn
        left join {{ ref('fact_payments') }} pa
            on wn.payment_id = pa.payment_id
        left join {{ ref('transactions_snapshot') }} tr
            on pa.transaction_id = tr.transaction_id
    where
        wn.rfi_type = 'rfi'
    group by
        tr.profile_id
    having
        count(tr.profile_id) > 3
),

-- Offcycles scoring
offcycle_contracts as (
    select contract_id
    from
        {{ active_snapshot('eor_off_cycles_snapshot') }} -- eor? maybe need to change
    where
        created_at > dateadd(month, -3, current_date()) -- last 3 months
    group by
        contract_id
    having
        count(contract_id) > 2
),

-- Invoices scoring
invoices_info as (
    select
        i.profile_id,
        max(case -- max will tell if at least one
                when 
                    i.status = 'failed'
                    and i.charge_back is not null
                    then 1.5
            else 0 
        end) as score_failed_charge_back,
        case -- assumption that it is unlikely that a contractor has 3 new contracts at once
            when count(i.profile_id) < 3 then 1
            when count(i.profile_id) > 6 then -1
            else 0
        end as score_payment_cycles,
        max(case -- max will give a risk point and ignore reliable one if both exist
                when
                    i.payment_method in ('stripe_ach', 'stripe_sepa_debit', 'stripe_bacs_debit', 'stripe_card', 'bt_card')
                    then 1
                else 0
        end) as score_payment_method,
        case -- if more than 2 aborted in that period
            when sum(case when 
                        i.status in ('refunded', 'failed', 'cancelled')
                        then 1 else 0 end) > 3
                    then 1
            else 0
        end as score_aborted_payments,
        max(case when oc.contract_id is not null then 1 else 0 end) as score_off_cycles
    from
        {{ active_snapshot('invoices_snapshot') }} i
    left join
        offcycle_contracts oc on i.contract_id = oc.contract_id
    where
        i.issued_at > dateadd(month, -3, current_date()) -- last 3 months
    group by
        i.profile_id
),

-- Admin tags scoring
admin_tag_info as (
    select
        profile_id,
        max(case
                when
                    tag_name in ('friend of deel', 'vip', 'deeler')
                        then -1
                when
                    tag_name in ('pep', 'blacklisted', 'reduced trust', 'sanctions review')
                        then 1
        end) as score_admin_tag
from
    {{ ref('product_admin_tags') }}
where
    profile_id is not null
group by
    profile_id
),

-- Withdrawal methods scoring
withdrawal_method_info as (
    select
        p.profile_id,
        case when count(wm.profile_id) > 5 then 1 else 0 end as score_many_withdrawal_methods,
        max(case when 
                wm.payment_method in {{ risky_withdrawal_methods }}
                and wm.created_at > dateadd(month, -1, current_date())
                    then 1
                else 0
        end) as score_risky_withdrawal_method_added,
        max(case
                when (wm.payload['legalType'] = 'BUSINESS' and wm.payload['name'] != p.name)
                    then 1
                when (wm.payload['legalType'] = 'PRIVATE' and wm.payload['name'] != p.name)
                    then 0.5
                else 0
        end) as score_beneficiary_name
    from {{ ref('stg_deel_public__profile') }} p
        left join {{ active_snapshot('withdraw_method_snapshot') }} wm
            on wm.profile_id = p.profile_id
    where
        p.profile_type = 'contractor'
            and wm.deleted_at is null
    group by
        p.profile_id
),

-- Withdrawals scoring
withdrawal_info as (
    select
        withdrawer_profile_id,
        max(case when payment_method in {{ risky_withdrawal_methods }} then 1 else 0 end) as score_risky_withdrawal_method_used,
        case when sum(case when status = 'paid' then 1 else 0 end) > 3 then -1 else 1 end as score_successful_withdrawals,
        min(created_at) as first_withdrawal
    from
        {{ ref('withdrawals') }}
    where
        created_at > dateadd(month, -3, current_date())
    group by
        withdrawer_profile_id
),

-- Contracts scoring
contract_info_per_contract as (
    select
        -- contract_id,
        contractor_profile_id,
        case
            when created_at > dateadd(month, -3, current_date()) then 1
            when created_at < dateadd(year, -1, current_date()) then -1
            else 0
        end as score_recent_contract,
        -- case when created_at > dateadd(month, -3, current_date()) then 1 else 0 end as score_recent_contract,
        case when description is null then 1 else 0 end as score_contract_scope,
        case when status = 'in_progress' then 1 else 0 end as is_active,
        -- contract_type,
        case when contract_type in ('eor', 'pay_as_you_go_time_based') then 1
            else 0
        end as score_contract_type,
        -- status as contract_status,
        case when status in ('cancelled', 'user_cancelled', 'rejected') then 1
            else 0
        end as score_contract_status,
        client_profile_id
    from
        {{ active_snapshot('contract_snapshot') }}
    where
        contractor_profile_id is not null
),

contract_info as ( -- from contract level to profile level
    select
        contractor_profile_id,
        max(score_recent_contract) as score_recent_contract,
        max(score_contract_scope) as score_contract_scope,
        max(score_contract_type) as score_contract_type,
        max(score_contract_status) as score_contract_status,
        case when sum(is_active) > 5 then 1 else 0 end as score_number_of_active_contracts
    from
        contract_info_per_contract
    -- where
        -- status = 'in_progress'  --????
    group by
        contractor_profile_id
),

-- Client scoring
client_info as (
    select
        c.contractor_profile_id,
        min(0) as score_client_exists,
        max(case when p.kyc = 'approved' then 0 else 1 end) as score_client_kyc
    from
        contract_info_per_contract c
    left join
        {{ ref('stg_deel_public__profile') }} p
            on c.client_profile_id = p.profile_id
    group by
        c.contractor_profile_id
),

-- Screening Parsing
screening_parsing as (
    select
        response['verification']['document']['type']::varchar as kyc_doc_type,
        response['verification']['document']['validUntil']::varchar as kyc_doc_expiration,
        entity_id,
        type,
        status
    from
        {{ active_snapshot('screenings_snapshot') }}
    where
        entity_type = 'Profile'
),

-- Screening scoring
screening_info as (
    select 
        entity_id,
        max(case when type = 'customVerification' then 1 else 0 end) as score_screening_type, --highest risk for veriff
        max(case when (type = 'sanctionsIO' and status = 'failed') then 1 else 0 end) as score_screening_sanctions, --highest risk for sanction if failed
        max(case when kyc_doc_expiration > dateadd(year, +3, current_date()) then 1 else 0 end) as score_kyc_doc_expiration,
        max(case when kyc_doc_type = 'OTHER' then 1 else 0 end) as score_kyc_doc_type
    from 
        screening_parsing
    group by entity_id
),

-- Onboarding scoring
onboarding_info as (
    select
        profile_id,
        case when funnel_steps_number >= 3 then -1 else 0 end as score_user_verified, -- step 3 = USER_VERIFIED
        case when current_step = 'ONBOARDING_COMPLETED' then -1 else 0 end as score_onboarding_completed,
        row_number() over (partition by profile_id order by funnel_steps_number desc) as row_num
    from 
        {{ ref('dim_signup_and_onboarding_steps') }}
    where 
        profile_type = 'contractor'
    qualify row_num = 1 -- for every onboarding status keep the last one
),

-- Profile scoring
profile_info as (
    select
        profile_id,
        user_id,
        case when has_auto_approve_withdrawal = true then -1 else 0 end as score_auto_approve_withdrawal,
        case when created_at > dateadd(month, -1, current_date()) then 1 else -1 end as score_recent,
        case when last_login > dateadd(month, -1, current_date()) then -1 else 0 end as score_login_recent,
        case when kyc = 'approved' then -1 when kyc = 'rejected' then 1 else 0 end as score_kyc_status,
        case when company_type != 'individual' then 0.5 else 0 end as score_legal_status,
        created_at,
        tax_residence_country,
        residential_country,
        citizen_country
    from
        {{ ref('stg_deel_public__profile') }}
    where
        profile_type = 'contractor' --and profile_id > 800000
),

-- Profile pre-combined information
/*
This CTE is to join information with profile and use that in the case statement.
Reason is to improve efficiency by:
- avoid using same case twice in final select (select + risk equation)
- or avoid 2x profile join with the right-side info.
*/
profile_pre_combined_info as (
    select
        p.*,
        w.*,
        case when w.first_withdrawal < dateadd(day, +7, p.created_at) then 1 else 0 end as score_early_withdrawal,
        cs1.country_score as score_tax_residence_country,
        cs2.country_score as score_address_country,
        cs3.country_score as score_citizen_country
    from
        profile_info p
        left join withdrawal_info w on p.profile_id = w.withdrawer_profile_id
        left join country_info cs1 on p.tax_residence_country = cs1.alpha_2
        left join country_info cs2 on p.residential_country = cs2.alpha_2
        left join country_info cs3 on p.citizen_country = cs3.alpha_2
),

-- All information to be present in table - represents the risk scoring
scoring as (
    select
        u.is_blocked, -- To give max risk if blocked
        -- Scores
        p.profile_id,
        p.score_recent,
        p.score_login_recent,
        p.score_kyc_status,
        p.score_legal_status,
        p.score_auto_approve_withdrawal,
        ifnull(o.score_onboarding_completed, 0) as score_onboarding_completed,
        ifnull(o.score_user_verified, 0) as score_user_verified,
        ifnull(s.score_screening_type, 0) as score_screening_type,
        ifnull(s.score_screening_sanctions, 0) as score_screening_sanctions,
        ifnull(s.score_kyc_doc_expiration, 0) as score_kyc_doc_expiration,
        ifnull(s.score_kyc_doc_type, 0) as score_kyc_doc_type,
        ifnull(c.score_recent_contract, 0) as score_recent_contract,
        ifnull(c.score_contract_scope, 0) as score_contract_scope,
        ifnull(c.score_contract_type, 0) as score_contract_type,
        ifnull(c.score_contract_status, 0) as score_contract_status,
        ifnull(c.score_number_of_active_contracts, 0) as score_number_of_active_contracts,
        ifnull(p.score_successful_withdrawals, 0) as score_successful_withdrawals,
        ifnull(p.score_risky_withdrawal_method_used, 0) as score_risky_withdrawal_method_used,
        ifnull(p.score_early_withdrawal, 0) as score_early_withdrawal,
        ifnull(p.score_tax_residence_country, 0) as score_tax_residence_country,
        ifnull(p.score_address_country, 0) as score_address_country,
        ifnull(p.score_citizen_country, 0) as score_citizen_country,
        ifnull(wm.score_many_withdrawal_methods, 0) as score_many_withdrawal_methods,
        ifnull(wm.score_risky_withdrawal_method_added, 0) as score_risky_withdrawal_method_added,
        ifnull(wm.score_beneficiary_name, 0) as score_beneficiary_name,
        ifnull(t.score_admin_tag, 0) as score_admin_tag,
        ifnull(i.score_failed_charge_back, 0) as score_failed_charge_back,
        ifnull(i.score_payment_cycles, 0) as score_payment_cycles,
        ifnull(i.score_payment_method, 0) as score_payment_method,
        ifnull(i.score_aborted_payments, 0) as score_aborted_payments,
        ifnull(i.score_off_cycles, 0) as score_off_cycles,
        ifnull(r.score_rfi, 0) as score_rfi,
        ifnull(cl.score_client_exists, 1) as score_client_exists,
        ifnull(cl.score_client_kyc, 0) as score_client_kyc,
        ifnull(ec.score_changed_email, 0) as score_changed_email,
        ifnull(u.score_changed_password, 0) as score_changed_password,
        ifnull(nc.score_changed_name_after_kyc, 0) as score_changed_name_after_kyc,
        ifnull(eb.score_ever_blocked, 0) as score_ever_blocked,
        ifnull(d.score_duplicate_client, 0) as score_duplicate_client,
        ifnull(d.score_duplicate_ic, 0) as score_duplicate_ic,
        ifnull(d.score_duplicate_eor, 0) as score_duplicate_eor,
        ifnull(ce.score_card_eligibility, 0) as score_card_eligibility,
        ifnull(bi.score_negative_balance, 0) as score_negative_balance,
        ifnull(ai.score_overdue_advances, 0) as score_overdue_advances,
        -- Risk Score
            (
            p.score_recent
            + p.score_login_recent
            + p.score_kyc_status
            + p.score_legal_status
            + p.score_auto_approve_withdrawal
            + coalesce(o.score_onboarding_completed, 0)
            + coalesce(o.score_user_verified, 0)
            + coalesce(s.score_screening_type, 0)
            + coalesce(s.score_screening_sanctions, 0)
            + coalesce(s.score_kyc_doc_expiration, 0)
            + coalesce(s.score_kyc_doc_type, 0)
            + coalesce(c.score_recent_contract, 0)
            + coalesce(c.score_contract_scope, 0)
            + coalesce(c.score_contract_type, 0)
            + coalesce(c.score_contract_status, 0)
            + coalesce(c.score_number_of_active_contracts, 0)
            + coalesce(p.score_successful_withdrawals, 0)
            + coalesce(p.score_risky_withdrawal_method_used, 0)
            + coalesce(p.score_early_withdrawal, 0)
            + coalesce(p.score_tax_residence_country, 0)
            + coalesce(p.score_address_country, 0)
            + coalesce(p.score_citizen_country, 0)
            + coalesce(wm.score_many_withdrawal_methods, 0)
            + coalesce(wm.score_risky_withdrawal_method_added, 0)
            + coalesce(wm.score_beneficiary_name, 0)
            + coalesce(t.score_admin_tag, 0)
            + coalesce(i.score_failed_charge_back, 0)
            + coalesce(i.score_payment_cycles, 0)
            + coalesce(i.score_payment_method, 0)
            + coalesce(i.score_aborted_payments, 0)
            + coalesce(i.score_off_cycles, 0)
            + coalesce(r.score_rfi, 0)
            + coalesce(cl.score_client_exists, 1)
            + coalesce(cl.score_client_kyc, 0)
            + coalesce(ec.score_changed_email, 0)
            + coalesce(u.score_changed_password, 0)
            + coalesce(nc.score_changed_name_after_kyc, 0)
            + coalesce(eb.score_ever_blocked, 0)
            + coalesce(d.score_duplicate_client, 0)
            + coalesce(d.score_duplicate_ic, 0)
            + coalesce(d.score_duplicate_eor, 0)
            + coalesce(ce.score_card_eligibility, 0)
            + coalesce(bi.score_negative_balance, 0)
            + coalesce(ai.score_overdue_advances, 0)
            )
        as risk_score
    from
        profile_pre_combined_info p
        left join onboarding_info o on p.profile_id = o.profile_id
        left join screening_info s on p.profile_id = s.entity_id
        left join contract_info c on p.profile_id = c.contractor_profile_id
        left join withdrawal_method_info wm on p.profile_id = wm.profile_id
        left join admin_tag_info t on p.profile_id = t.profile_id
        left join invoices_info i on p.profile_id = i.profile_id
        left join rfi_info r on p.profile_id = r.profile_id
        left join client_info cl on p.profile_id = cl.contractor_profile_id
        left join email_changed ec on p.user_id = ec.user_id
        left join user_info u on p.user_id = u.user_id
        left join name_changed nc on p.profile_id = nc.profile_id
        left join ever_blocked eb on p.user_id = eb.user_id
        left join duplicate_profiles d on p.profile_id = d.profile_id
        left join card_eligibility ce on p.profile_id = ce.profile_id
        left join balance_info bi on p.profile_id = bi.profile_id
        left join advances_info ai on p.profile_id = ai.profile_id
),

-- Get all scoring columns & calculate min and max (See above ECT for included columns)
scores_min_max as (
    select
        *,
        min(risk_score) over () as min_score,
        max(risk_score) over () as max_score
    from scoring
)

--  Create normalized score column using MinMax
select
    smm.* exclude (min_score, max_score, risk_score),
    case when
            is_blocked = true then 1
        else
            round((risk_score - min_score) / (max_score - min_score), 2) end as normalized_risk_score
from
    scores_min_max smm
