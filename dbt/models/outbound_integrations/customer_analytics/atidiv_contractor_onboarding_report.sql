-- atidiv_contractor_onboarding_report.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'customer_analytics',
    tags = ['daily']
) }}

with ids as (
    select
        hp.hris_profile_id,
        hp.hris_profile_oid as hris_profile_public_id,
        c.contract_oid,
        p.profile_id,
        p.profile_uuid as contractor_public_id,
        hp.email
    from {{ ref('stg_deel_public_stream__hris_profiles') }} as hp
        left join {{ ref('stg_deel_public_stream__profile') }} as p
            on p.user_id = hp.user_id
        left join {{ ref('stg_deel_public__hris_profile_static') }} as hps
            on hp.hris_profile_id = hps.hris_profile_id
        left join {{ ref('stg_deel_public_stream__contract') }} as c
            on c.contract_id = hps.primary_contract_id
    where
        hp.organization_id = '226786'
        and hp.email not in ('marietta.davis+1@deel.wtf', 'nick@deel.com', 'samiksha@atidiv.com', 'faisal.khan@atidiv.com', 'ayushi@guildcap.com')
    qualify row_number() over (partition by hp.hris_profile_id order by p.profile_id desc nulls last) = 1
),

email_sent as (
    select
        ids.hris_profile_public_id,
        ids.contractor_public_id,
        substring(fe.email_contract_oid, 1, charindex('?', fe.email_contract_oid) - 1) as contract_oid,
        ids.email,
        'CONTRACTOR_EMAIL_INVITATION' as current_step,
        fe.email_sent_at as current_step_completed_at,
        null as previous_step,
        null as previous_step_completed_at,
        null as minutes_spent_at_each_step
    from {{ ref('fact_emails') }} as fe
        inner join ids
            on fe.email_address = ids.email
    where fe.email_template_name = 'CONTRACTOR_ONLY_INVITE_SIGN_CONTRACT'
),

email_opened as (
    select
        ids.hris_profile_public_id,
        ids.contractor_public_id,
        substring(fe.email_contract_oid, 1, charindex('?', fe.email_contract_oid) - 1) as contract_oid,
        ids.email,
        'CONTRACTOR_EMAIL_OPENED' as current_step,
        fe.email_opened_at as current_step_completed_at,
        'CONTRACTOR_EMAIL_INVITATION' as previous_step,
        fe.email_sent_at as previous_step_completed_at,
        timestampdiff(minute, fe.email_sent_at, fe.email_opened_at) as minutes_spent_at_each_step
    from {{ ref('fact_emails') }} as fe
        inner join ids
            on fe.email_address = ids.email
    where fe.email_template_name = 'CONTRACTOR_ONLY_INVITE_SIGN_CONTRACT'
),

email_step_consolidation as (
    select *
    from email_sent

    union all

    select *
    from email_opened
    qualify row_number() over (partition by hris_profile_public_id, current_step order by current_step_completed_at desc) = 1

),

final as (
    select
        ids.hris_profile_public_id,
        ids.contractor_public_id,
        ids.contract_oid,
        ids.email,
        onb.current_step,
        onb.current_step_completed_at,
        onb.previous_step,
        onb.previous_step_completed_at,
        onb.minutes_spent_at_each_step


    from ids
        left join {{ ref('dim_signup_and_onboarding_profile_steps') }} as onb
            on onb.profile_id = ids.profile_id
    where onb.signup_or_onboarding_step = 'signup_step'

    union all

    select
        ids.hris_profile_public_id,
        ids.contractor_public_id,
        ids.contract_oid,
        ids.email,
        upper(onb.current_step) as current_step,
        onb.current_step_completed_at,
        upper(onb.previous_step) as previous_step,
        onb.previous_step_completed_at,
        onb.minutes_spent_at_each_step


    from ids
        left join {{ ref('dim_signup_and_onboarding_contract_steps') }} as onb
            on onb.contract_oid = ids.contract_oid
    where contains(current_step, 'contractor')

    union all

    select *
    from email_step_consolidation
)

select *
from final
order by hris_profile_public_id asc, current_step_completed_at asc
