{{ config(
    materialized = "table",
    schema = "machine_learning",
    tags = ["ml"]
) }}

-- Withdrawals scoring
with withdrawal_info_per_withdrawal as (
    select
        withdrawer_profile_id,
        case when payment_method in ('pay_pal', 'binance', 'coinbase') then 1 else 0 end as score_payment_method, --what about eth
        case when status = 'paid' then 1 else 0 end as successful_withdrawal
    from 
        {{ ref('withdrawals') }}
),

withdrawal_info as (
    select
        withdrawer_profile_id,
        max(score_payment_method) as score_withdrawal_payment_method,
        case when sum(successful_withdrawal) > 3 then -1 else 1 end as score_successful_withdrawal
    from 
        withdrawal_info_per_withdrawal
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
        case contract_type
            when 'eor' then 1
            when 'pay_as_you_go_time_based' then 1
            else 0
        end as score_contract_type,
        -- status as contract_status,
        case status
            when 'cancelled' then 1
            when 'user_cancelled' then 1
            when 'rejected' then 1
            else 0
        end as score_contract_status,
        row_number() over (partition by contract_id order by updated_at desc) as row_num
    from 
        {{ active_snapshot('contract_snapshot') }}
    where 
        contractor_profile_id is not null
    qualify row_num = 1 -- for every contract keep only last updated state
),

contract_info as ( -- from contract level to profile level
    select 
        contractor_profile_id,
        max(score_recent_contract) as score_recent_contract,
        max(score_contract_scope) as score_contract_scope,
        max(score_contract_type) as score_contract_type,
        max(score_contract_status) as score_contract_status,
        case when sum(is_active) > 4 then 1 else 0 end as score_number_of_active_contracts
    from 
        contract_info_per_contract
    group by
        contractor_profile_id
),

-- Screening / KYC scoring
screening_info as (
    select 
        entity_id,
        case when type = 'manually' then 1 else 0 end as score_screening_type, --highest risk for veriff
        case when (type = 'sanctionsIO' and status = 'failed') then 1 else 0 end as score_screening_sanctions, --highest risk for sanction if failed
        row_number() over (partition by entity_id order by screening_at desc) as row_num
    from 
        {{ active_snapshot('screenings_snapshot') }}
    where 
        entity_type = 'Profile'
    qualify row_num = 1 -- for every screening keep only last
),

-- Onboarding scoring
onboarding_info as (
    select
        profile_id,
        case current_step
            when 'CREATE_A_CONTRACT' then 0.15
            when 'SIGN_YOUR_CONTRACT' then 0.25
            when 'VERIFY_YOUR_IDENTITY' then 0.5
            when 'UPLOAD_COMPLIANCE_DOCUMENTS' then 0.75
            when 'SET_A_WITHDRAWAL_METHOD' then 1
            else 0
        end as score_onboarding_step,
        row_number() over (partition by profile_id order by current_step_completed_datetime desc) as row_num
    from 
        {{ ref('dim_signup_and_onboarding_steps') }} -- check that this profile does not include only profiles with finished onboarding status
    where 
        profile_type = 'contractor'
    qualify row_num = 1 -- for every onboarding status keep the last one
),

-- Profile scoring
profile_info as (
    select
        profile_id,
        case when has_auto_approve_withdrawal = true then -1 else 0 end as score_auto_approve_withdrawal,
        case when created_at > dateadd(month, -1, current_date()) then 1 else 0 end as score_recent,
        case when last_login > dateadd(month, -1, current_date()) then 1 else 0 end as score_login_recent,
        case when kyc = 'approved' then -1 when kyc = 'rejected' then 1 else 0 end as score_kyc_status,
        row_number() over (partition by profile_id order by updated_at desc) as row_num
    from 
        {{ active_snapshot('profile_snapshot') }}
    where 
        profile_type = 'contractor' --and profile_id > 800000
    qualify row_num = 1 -- for every profile id status keep the last updated status
),

scoring as (
    select
        -- Scores
        p.profile_id,
        p.score_recent,
        p.score_login_recent,
        p.score_kyc_status,
        p.score_auto_approve_withdrawal,
        ifnull(o.score_onboarding_step, 0) as score_onboarding_step,
        ifnull(s.score_screening_type, 0) as score_screening_type,
        ifnull(s.score_screening_sanctions, 0) as score_screening_sanctions,
        ifnull(c.score_recent_contract, 0) as score_recent_contract,
        ifnull(c.score_contract_scope, 0) as score_contract_scope,
        ifnull(c.score_contract_type, 0) as score_contract_type,
        ifnull(c.score_contract_status, 0) as score_contract_status,
        ifnull(c.score_number_of_active_contracts, 0) as score_number_of_active_contracts,
        ifnull(w.score_successful_withdrawal, 0) as score_successful_withdrawal,
        ifnull(w.score_withdrawal_payment_method, 0) as score_withdrawal_payment_method,
        -- Risk Score
            (
            p.score_recent
            + p.score_login_recent
            + p.score_kyc_status
            + p.score_auto_approve_withdrawal
            + coalesce(o.score_onboarding_step, 0)
            + coalesce(s.score_screening_type, 0)
            + coalesce(s.score_screening_sanctions, 0)
            + coalesce(c.score_recent_contract, 0)
            + coalesce(c.score_contract_scope, 0)
            + coalesce(c.score_contract_type, 0)
            + coalesce(c.score_contract_status, 0)
            + coalesce(c.score_number_of_active_contracts, 0)
            + coalesce(w.score_successful_withdrawal, 0)
            + coalesce(w.score_withdrawal_payment_method, 0)
            )
        as risk_score
    from 
        profile_info p
        left join onboarding_info o on p.profile_id = o.profile_id
        left join screening_info s on p.profile_id = s.entity_id
        left join contract_info c on p.profile_id = c.contractor_profile_id
        left join withdrawal_info w on p.profile_id = w.withdrawer_profile_id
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
    smm.* exclude (min_score, max_score),
    round((2 * (risk_score - min_score) / (max_score - min_score)) - 1, 2) as normalized_risk_score
from
    scores_min_max smm
