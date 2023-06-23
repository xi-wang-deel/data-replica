{{ config(
    materialized = "incremental",
    unique_key = "profile_id",
    schema = "machine_learning",
    tags = ["twice_a_day"]
) }}

with attackers_ids as (
    select profile_id
    from {{ ref('dim_profile') }}
    where
        email regexp '[0-9]+@qq.com'
        and created_at < '2023-12-01'::date
        and company_personal_citizen is null
),

profile_screening as (
    select
        screening_id,
        entity_id,
        screening_at,
        status
    from {{ ref('fact_screenings') }}
    where entity_type = 'Profile'
),

screening_last as (
    select
        entity_id,
        max(screening_at) as last_screening_at
    from profile_screening
    group by entity_id
),

all_withdraw_methods as (
    select 
        profile_id, -- add in yml and sql -> stg_deel_public__withdrawal
        array_agg(payment_method) as withdraw_payment_method,
        --array_agg(payload) as withdraw_payload,
        array_agg(ifnull(payload:email, payload:paypal)) as withdraw_email,
        array_agg(payload['accountNumber']) as withdraw_account_number -- REPLACE IBAN WITH ACCOUNT NUMBER
    from {{ active_snapshot('withdraw_method_snapshot') }}
    group by profile_id
),

contract_info as (
    select 
        contractor_profile_id as profile_id, 
        count(case when status = 'in_progress' then 0 end) > 0 as has_active_contract
    from {{ ref('fact_contracts') }}
    where contractor_profile_id > 0
    group by contractor_profile_id

    union

    select
        client_profile_id as profile_id, 
        count(case when status = 'in_progress' then 0 end) > 0 as has_active_contract
    from {{ ref('fact_contracts') }}
    where client_profile_id > 0
    group by client_profile_id
)

select
    -- Metadata
    p.profile_id,
    u.user_id,
    p.email,
    p.profile_type,
    p.created_at,
    -- Basic personal data
    p.first_name,
    p.middle_name,
    p.last_name,
    p.username,
    p.phone_number,
    p.birth_date,
    -- Digital identifiers
    u.finger_print as user_fingerprint,
    u.ip as user_ip,
    case when u.ip is not null then concat(split_part(u.ip, '.', 1), '.', split_part(u.ip, '.', 2), '.', split_part(u.ip, '.', 3)) end
        as user_ip_network, -- indicates which network the device is on
    case when u.ip is not null then concat(split_part(u.ip, '.', 4)) end
        as user_ip_host, -- refers to the specific device on that network
    u.user_agent,  -- needs to be parsed for OS + browser info
    -- u.password_digest as user_password,
    -- Addresses (parsed from company)
    p.zip,
    p.city,
    p.street,
    p.legal_company_name,
    p.company_tax_id,
    p.company_personal_citizen,
    p.company_personal_id_type,
    p.company_personal_id,
    -- Location
    p.company_timezone,
    p.country,
    -- Withdraw Method info
    awm.withdraw_payment_method,
    --awm.withdraw_payload,
    awm.withdraw_email,
    awm.withdraw_account_number,
    -- Screening info
    ls.status as last_screen_status,
    p.kyc as kyc_status,
    -- Other statuses
    ci.has_active_contract,
    ls.status = 'blocked' as is_blocked,
    split_part(p.email, '@', -1) = 'deel.com' as is_deeler,
    u.verified_at is not null as is_verified
from
    {{ ref('dim_profile') }} as p
    left join {{ ref('dim_user') }} as u
        on p.user_id = u.user_id
    -- last screening info
    left join screening_last as sl
        on sl.entity_id = p.profile_id
    left join profile_screening as ls
        on ls.entity_id = p.profile_id
            and ls.screening_at = sl.last_screening_at
    left join all_withdraw_methods as awm
        on p.profile_id = awm.profile_id
    left join contract_info as ci
        on p.profile_id = ci.profile_id
    -- profile filters
    left join attackers_ids att
        on att.profile_id = p.profile_id
    left join {{ ref('stg_test_profiles') }} testp
        on testp.test_profile_id = p.profile_id
where 
    att.profile_id is null
    and testp.test_profile_id is null
    {% if is_incremental() %}
    and p.created_at > (select max(created_at) from {{ this }})
    {% endif %}
