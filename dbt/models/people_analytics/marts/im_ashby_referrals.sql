-- im_ashby_referrals

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'information_mart',
    tags = ['people'],
    )
}}

with referrals as (
    select
        au.email as referrer_email,
        au.first_name || ' ' || au.last_name as referrer_name,
        parse_json(r.submitted_referral_form):submittedValues."_systemfield_name"::string as referred_name,
        parse_json(r.submitted_referral_form):submittedValues."_systemfield_email"::string as referred_email,
        r.referral_created_at,
        r.application_id,
        row_number() over (
            partition by parse_json(r.submitted_referral_form):submittedValues."_systemfield_email"::string
            order by r.referral_created_at desc
        ) as rn
    from
        {{ ref('stg_ashby_deel__employees') }} as e
        inner join
            {{ ref('stg_ashby_deel__app_users') }} as au
            on e.user_id = au.app_user_id
        inner join
            {{ ref('stg_ashby_deel__referrals') }} as r
            on e.user_id = r.referrer_id
    where
        r.referral_id is not null
),

applications as (
    select 
        r.application_id,
        ah.archive_reason_type,
        ah.archive_reason_text,
        ah.sequence_number as total_stages,
        ah.source_title,
        ah.source_type_title,
        case when ah.interview_stage_type = 'Hired' then true else false end as was_referral_hired

    from referrals as r
    left join {{ ref('int_ashby_applications_history') }} as ah
        on r.application_id = ah.application_id
    where ah.is_application_current_stage

)

select
    r.referrer_name,
    r.referrer_email,
    r.referred_name,
    r.referred_email,
    r.referral_created_at as referral_date,
    c.worker_id,
    h.worker_start_date,
    h.job_title,
    h.department_top_level,
    a.archive_reason_type,
    a.archive_reason_text,
    a.total_stages,
    a.was_referral_hired,
    a.source_type_title,
    a.source_title

from
    referrals as r
    left join
        {{ ref('fact_ashby_candidates') }} as c
        on lower(c.candidate_email_address) = lower(r.referred_email)
    left join
        {{ ref('dim_deel_employees_hris_cleaned') }} as h
        on c.worker_id = h.worker_id
    left join applications as a
        on r.application_id = a.application_id
where
    r.rn = 1 and c.worker_id is not null
    and h.worker_status = 'active'
group by all
