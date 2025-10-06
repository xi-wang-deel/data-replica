-- fincrime_profile_risk_scoring_features.sql

{{ config(
    materialized = 'table',
    schema = 'machine_learning',
    tags = ['daily']
) }}

{%- set risky_withdrawal_methods = "('pay_pal', 'binance', 'coinbase')" -%}

{%- set risky_countries = "(
    'Ukraine', 'Afghanistan', 'Algeria', 'Angola', 'Belarus', 'Bosnia and Herzegovina', 'Burundi',
    'Cambodia', 'Central African Republic', 'Cuba', 'Democratic Republic of the Congo', 'Egypt', 'Eritrea',
    'Serbia', 'Guinea', 'Guinea-Bissau', 'Guyana', 'Haiti', 'Indonesia', 'Iran', 'Iraq',
    'Ivory Coast (Cote D’Ivoire)', 'Kuwait', 'Lao PDR', 'Lebanon', 'Liberia', 'Libya',
    'Myanmar (formerly Burma)', 'Namibia', 'Nicaragua', 'North Korea', 'Pakistan', 'Panama',
    'Papua New Guinea', 'Russia', 'Somalia', 'South Sudan', 'Sudan', 'Syria', 'Tunisia',
    'Turkey', 'Turkmenistan', 'Uganda', 'Uzbekistan', 'Venezuela', 'Yemen', 'Zimbabwe'
)" -%}

-- Location / country
with country_info as (
    select
        rating as country_score,
        case
            when name in {{ risky_countries }} then 'Max'
            else rating
        end as country_score_with_max,
        alpha_2 as country_code
    from
        {{ ref('stg_seeds_countries') }}
),

-- Deel advance
advances_historical_overdue_info as (
    select
        profileid as profile_id,
        count(distinct id) as num_of_overdue_advances
    from
        {{ ref('deel_public__advances_snapshot') }}
    where
        status = 'overdue'
    group by
        profile_id
),

-- Deel balance scoring
balances as (
    select
        t.currency,
        p.id as profile_id,
        date_trunc('day', t.created_at) as day,
        sum(try_to_number(t.amount::varchar)) as daily_amount
    from
        {{ source('deel_public_stream', 'transaction') }} as t
        inner join
            {{ source('deel_public', 'profile') }} as p
            on t.user_id = p.id
    where
        t.deleted_at is null and p.profile_type = 'contractor' and p.id >= 0
    group by profile_id, day, t.currency
),

accumulated_balances as (
    select
        *,
        sum(sum(daily_amount))
            over (partition by profile_id, currency order by day)
            as cumulative_balance
    from balances
    group by profile_id, day, currency, daily_amount
),

balance_info as (
    select
        profile_id,
        case when max_by(cumulative_balance, day) < 0 then 1 else 0 end
            as score_negative_balance
    from
        accumulated_balances
    group by profile_id
),

-- Card scoring
card_eligibility as (
    select
        profile_id,
        status as card_status
    from
        {{ ref('stg_deel_public__proof_of_address_verifications') }}
    qualify row_number() over (partition by profile_id order by created_at desc) = 1
),

-- Duplicates scoring
duplicate_profiles as (
    select
        d.profile_id,
        sum(case when p.profile_type = 'client' then 1 else 0 end)
            as num_of_duplicate_client,
        sum(case when p.profile_type = 'contractor' then 1 else 0 end)
            as num_of_duplicate_ic,
        sum(case when p.is_eor = true then 1 else 0 end) as num_of_duplicate_eor
    from
        {{ ref('stg_data_science_deel__fincrime_duplicate_profiles') }}
            as d
        inner join
            {{ ref('stg_deel_public__profile') }} as p
            on d.duplicate_id = p.profile_id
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

-- User info / Password
user_info as (
    select
        user_id,
        is_blocked,
        case
            when
                password_changed_at >= dateadd(week, -1, current_date())
                then 1
            else 0
        end as score_changed_password_last_week
    from
        {{ ref('stg_deel_public__users') }}
),

-- Info change scoring
email_changed as (
    select
        user_id,
        1 as score_changed_email_last_week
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
        kyc = 'approved'
    group by
        id
    having count(distinct name) > 1
),

-- RFI scoring
rfi_info as (
    select
        tr.profile_id,
        1 as score_rfi
    from {{ ref('fact_withdrawal_notifications') }} as wn
        left join {{ ref('int_payments') }} as pa
            on wn.payment_id = pa.payment_id
        left join {{ ref('int_transactions') }} as tr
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
        {{ ref('stg_deel_public__off_cycles') }} -- Is it eor only thing?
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
                then 1
            else 0
        end) as score_failed_charge_back_last_7_months,
        count(i.profile_id) as num_of_payment_cycles_up_to_7,
        -- max will give a risk point and ignore reliable one if both exist
        max(case
            when
                i.payment_method in (
                    'stripe_ach',
                    'stripe_sepa_debit',
                    'stripe_bacs_debit',
                    'stripe_card',
                    'bt_card'
                )
                then 1
            else 0
        end) as used_risky_payment_method_last_7_months,
        sum(
            case
                when
                    i.status in ('refunded', 'failed', 'cancelled')
                    then 1
                else 0
            end
        ) as num_of_aborted_payments_last_7_months,
        count(case when oc.contract_id is not null then 1 else 0 end)
            as num_of_off_cycles_last_7_months
    from
        {{ ref('stg_deel_public__invoice') }} as i
        left join offcycle_contracts as oc
            on i.contract_id = oc.contract_id
    where
        i.issued_at > dateadd(month, -7, current_date()) -- last 7 months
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
                tag_name in (
                    'pep', 'blacklisted', 'reduced trust', 'sanctions review'
                )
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
        count(pm.payment_method_id) as num_of_withdrawal_methods,
        max(case
            when
                pm.payment_method in {{ risky_withdrawal_methods }}
                and pm.created_at > dateadd(month, -1, current_date())
                then 1
            else 0
        end) as added_risky_withdrawal_method_last_month,
        max(case
            when
                (
                    pm.data['legalType'] = 'BUSINESS'
                    and pm.data['name'] != p.name
                )
                then 1
            when
                (
                    pm.data['legalType'] = 'PRIVATE'
                    and pm.data['name'] != p.name
                )
                then 0.5
            else 0
        end) as score_beneficiary_name
    from
        {{ ref('stg_deel_public__profile') }} as p
        left join {{ ref('stg_deel_payments__method') }} as pm
        -- forcing cast in join since even when filtering out these values the join was throwing an error
            on p.profile_id::varchar = pm.client_ref::varchar
    where
        p.profile_type = 'contractor'
        and pm.deleted_at is null
        and pm.archived_at is not null
        and pm.status = 'APPROVED'
    group by
        p.profile_id
),

-- Withdrawals scoring
withdrawal_info as (
    select
        withdrawer_profile_id,
        max(
            case
                when
                    payment_method in {{ risky_withdrawal_methods }}
                    then 1
                else 0
            end
        ) as used_risky_withdrawal_method_last_3_months,
        sum(case when status = 'paid' then 1 else 0 end)
            as num_of_successful_withdrawals,
        min(created_at) as first_withdrawal_date
    from
        {{ ref('fact_withdrawals') }}
    where
        created_at > dateadd(month, -3, current_date())
    group by
        withdrawer_profile_id
),

-- Contracts scoring
contract_info_per_contract as (
    select
        contractor_profile_id,
        client_profile_id,
        case
            when created_at > dateadd(month, -3, current_date()) then 1
            when created_at < dateadd(year, -1, current_date()) then -1
            else 0
        end as score_recent_contract,
        case when description is null then 1 else 0 end as score_contract_scope,
        case when status = 'in_progress' then 1 else 0 end as is_active,
        case
            when
                contract_type in ('milestone', 'pay_as_you_go_time_based')
                then 1
            when contract_type = 'eor' then 0.5
            else 0
        end as score_contract_type,
        case
            when status in ('cancelled', 'user_cancelled', 'rejected') then 1
            else 0
        end as score_contract_status
    from
        {{ ref('stg_deel_public__contract') }}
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
        sum(is_active) as num_of_active_contracts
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
        contract_info_per_contract as c
        left join {{ ref('stg_deel_public__profile') }} as p
            on c.client_profile_id = p.profile_id
    group by
        c.contractor_profile_id
),

-- Screening Parsing
screening_parsing as (
    select
        response['verification']['document']['type']::varchar as kyc_doc_type,
        response['verification']['document']['validUntil']::varchar
            as kyc_doc_expiration,
        entity_id,
        type,
        status
    from
        {{ ref('stg_deel_public__screenings') }}
    where
        entity_type = 'Profile'
),

-- Screening scoring
screening_info as (
    select
        entity_id,
        --highest risk for veriff
        max(case when type = 'customVerification' then 1 else 0 end)
            as score_screening_type,
        --highest risk for sanction if failed
        max(
            case
                when (type = 'sanctionsIO' and status = 'failed') then 1 else 0
            end
        ) as score_screening_sanctions,
        max(
            case
                when
                    kyc_doc_expiration > dateadd(year, +3, current_date())
                    then 1
                else 0
            end
        ) as score_kyc_doc_expiration,
        max(case when kyc_doc_type = 'OTHER' then 1 else 0 end)
            as score_kyc_doc_type
    from
        screening_parsing
    group by entity_id
),

-- Onboarding scoring
profile_onboarding_info as (
    select
        profile_id,
        current_step as onboarding_current_step
    from
        {{ ref('int_signup_and_onboarding_pivoted') }}
    where
        profile_type in ('contractor', 'client')
),

profile_steps_onboarding_info as (
    select
        count(profile_id) as number_of_steps_completed,
        profile_id
    from
        {{ ref('int_signup_and_onboarding') }}
    where
        profile_type in ('contractor', 'client')
    group by profile_id, profile_type
),

-- Profile scoring
profile_info as (
    select
        profile_id,
        user_id,
        profile_type,
        created_at,
        tax_residence_country,
        residential_country,
        citizen_country,
        case
            when created_at > dateadd(month, -1, current_date()) then 1 else -1
        end as score_recent,
        case
            when last_login > dateadd(month, -1, current_date()) then -1 else 0
        end as score_login_recent,
        case
            when kyc = 'approved' then -1 when kyc = 'rejected' then 1 else 0
        end as score_kyc_status,
        case when company_type != 'individual' then 0.5 else 0 end
            as score_legal_status,
        case when has_auto_approve_withdrawal = true then -1 else 0 end
            as score_auto_approve_withdrawal
    from
        {{ ref('stg_deel_public__profile') }}
    where
        profile_type in ('contractor', 'client')
        and domain not in ('deel', 'letsdeel')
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
        cs1.country_score as tax_residence_country_risk,
        cs2.country_score as address_country_risk,
        cs3.country_score_with_max as citizen_country_risk,
        case
            when
                w.first_withdrawal_date < dateadd(day, +7, p.created_at)
                then 1
            else 0
        end as score_early_withdrawal
    from
        profile_info as p
        left join withdrawal_info as w
            on p.profile_id = w.withdrawer_profile_id
        left join country_info as cs1
            on p.tax_residence_country = cs1.country_code
        left join country_info as cs2
            on p.residential_country = cs2.country_code
        left join country_info as cs3
            on p.citizen_country = cs3.country_code
)

-- All information to be present in table - represents the risk scoring
select
    -- General
    p.profile_id,
    p.profile_type,
    u.is_blocked, -- To give max risk if blocked
    -- Helper
    p.created_at,

    ------------ Features ------------
    -- Profile
    p.score_recent,
    p.score_login_recent,
    p.score_kyc_status,
    p.score_legal_status,
    p.score_auto_approve_withdrawal,

    -- Onboarding
    o.onboarding_current_step,
    p.first_withdrawal_date,

    -- Screening
    ce.card_status,
    p.tax_residence_country_risk,
    p.address_country_risk,
    p.citizen_country_risk,

    -- Client
    coalesce(os.number_of_steps_completed, 0) as number_of_steps_completed,
    coalesce(s.score_screening_type, 0) as score_screening_type,

    -- Contracts
    coalesce(s.score_screening_sanctions, 0) as score_screening_sanctions,
    coalesce(s.score_kyc_doc_expiration, 0) as score_kyc_doc_expiration,
    coalesce(s.score_kyc_doc_type, 0) as score_kyc_doc_type,
    coalesce(cl.score_client_exists, 1) as score_client_exists,
    coalesce(cl.score_client_kyc, 0) as score_client_kyc,

    -- Withdrawals (through profile_pre_combined_info cte)
    coalesce(c.score_recent_contract, 0) as score_recent_contract,
    coalesce(c.score_contract_scope, 0) as score_contract_scope,
    coalesce(c.score_contract_type, 0) as score_contract_type,

    -- Withdrawal Methods
    coalesce(c.score_contract_status, 0) as score_contract_status,
    coalesce(c.num_of_active_contracts, 0) as num_of_active_contracts,
    coalesce(p.used_risky_withdrawal_method_last_3_months, 0)
        as used_risky_withdrawal_method_last_3_months,

    -- Admin tag
    coalesce(p.num_of_successful_withdrawals, 0)
        as num_of_successful_withdrawals,

    -- Invoices / Payments
    coalesce(wm.num_of_withdrawal_methods, 0) as num_of_withdrawal_methods,
    coalesce(wm.added_risky_withdrawal_method_last_month, 0)
        as added_risky_withdrawal_method_last_month,
    coalesce(wm.score_beneficiary_name, 0) as score_beneficiary_name,
    coalesce(t.score_admin_tag, 0) as score_admin_tag,
    coalesce(i.score_failed_charge_back_last_7_months, 0)
        as score_failed_charge_back_last_7_months,

    -- RFI
    coalesce(i.num_of_payment_cycles_up_to_7, 0)
        as num_of_payment_cycles_up_to_7,

    -- Changed info
    coalesce(i.used_risky_payment_method_last_7_months, 0)
        as used_risky_payment_method_last_7_months,
    coalesce(i.num_of_aborted_payments_last_7_months, 0)
        as num_of_aborted_payments_last_7_months,
    coalesce(i.num_of_off_cycles_last_7_months, 0)
        as num_of_off_cycles_last_7_months,

    -- Blocked
    coalesce(r.score_rfi, 0) as score_rfi,

    -- Duplicate profiles
    coalesce(ec.score_changed_email_last_week, 0)
        as score_changed_email_last_week,
    coalesce(u.score_changed_password_last_week, 0)
        as score_changed_password_last_week,
    coalesce(nc.score_changed_name_after_kyc, 0)
        as score_changed_name_after_kyc,

    -- Deel Card
    coalesce(eb.score_ever_blocked, 0) as score_ever_blocked,

    -- Balance
    coalesce(d.num_of_duplicate_client, 0) as num_of_duplicate_client,

    -- Deel Advances
    coalesce(d.num_of_duplicate_ic, 0) as num_of_duplicate_ic,

    -- Location
    coalesce(d.num_of_duplicate_eor, 0) as num_of_duplicate_eor,
    coalesce(bi.score_negative_balance, 0) as score_negative_balance,
    coalesce(ai.num_of_overdue_advances, 0) as num_of_overdue_advances
from
    profile_pre_combined_info as p
    left join profile_onboarding_info as o
        on p.profile_id = o.profile_id
    left join profile_steps_onboarding_info as os
        on p.profile_id = os.profile_id
    left join screening_info as s
        on p.profile_id = s.entity_id
    left join contract_info as c
        on p.profile_id = c.contractor_profile_id
    left join withdrawal_method_info as wm
        on p.profile_id = wm.profile_id
    left join admin_tag_info as t
        on p.profile_id = t.profile_id
    left join invoices_info as i
        on p.profile_id = i.profile_id
    left join rfi_info as r
        on p.profile_id = r.profile_id
    left join client_info as cl
        on p.profile_id = cl.contractor_profile_id
    left join email_changed as ec
        on p.user_id = ec.user_id
    left join user_info as u
        on p.user_id = u.user_id
    left join name_changed as nc
        on p.profile_id = nc.profile_id
    left join ever_blocked as eb
        on p.user_id = eb.user_id
    left join duplicate_profiles as d
        on p.profile_id = d.profile_id
    left join card_eligibility as ce
        on p.profile_id = ce.profile_id
    left join balance_info as bi
        on p.profile_id = bi.profile_id
    left join advances_historical_overdue_info as ai
        on p.profile_id = ai.profile_id
