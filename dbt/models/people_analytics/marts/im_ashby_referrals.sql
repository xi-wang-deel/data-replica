-- im_ashby_referrals

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'information_mart',
    tags = ['people'],
    )
}}

with workers as (
    select
        e.worker_id,
        e.worker_status,
        e.preferred_name,
        e.work_email,
        e.personal_email,
        e.worker_start_date,
        e.acquired_org,
        e.department_top_level,
        e.job_title,
        c.candidate_id,
        c.candidate_email_address
    from {{ ref('dim_deel_employees_hris_cleaned') }} as e
        left join {{ ref('int_ashby_candidates') }} as c
            on
                lower(c.candidate_email_address) = lower(e.personal_email)
                or lower(e.preferred_name) = lower(c.candidate_name)
),

sources as (
    select
        s.source_id,
        s.source_title,
        a.source_type_title
    from
        {{ ref('stg_ashby_deel__sources') }} as s
        left join {{ ref('stg_ashby_deel__source_types') }} as a
            on s.source_type_id = a.source_type_id
),

ashby_users as (
    select
        e.user_id,
        au.email as referrer_email,
        au.first_name || ' ' || au.last_name as referrer_name
    from {{ ref('stg_ashby_deel__employees') }} as e
        left join
            {{ ref('stg_ashby_deel__app_users') }} as au
            on e.user_id = au.app_user_id
),

referrals as (
    select
        r.application_id as referral_application_id,
        parse_json(r.submitted_referral_form):submittedValues."_systemfield_name"::string as referred_name,
        parse_json(r.submitted_referral_form):submittedValues."_systemfield_email"::string as referred_email,
        r.referral_created_at as referral_date
    from {{ ref('stg_ashby_deel__referrals') }} as r
),

applications as (
    select
        a.application_id,
        s.source_title,
        s.source_type_title,
        a.application_status,
        a.candidate_id,
        a.credited_to,
        au.referrer_email,
        case
            when s.source_title ilike '%referral%' then 1
            else 2
        end as application_referral_order,
        case
            when a.application_status ilike '%hired%' then 1
            else 2
        end as application_status_order
    from {{ ref('stg_ashby_deel__applications') }} as a
        inner join sources as s on a.source_id = s.source_id
        left join ashby_users as au on a.credited_to = au.user_id
),

final as (
    select
        w.preferred_name as referred_name,
        w.work_email as referred_email,
        a.referrer_email,
        r.referral_date,
        w.worker_id,
        w.worker_start_date,
        w.worker_status,
        w.job_title,
        w.department_top_level,
        a.source_title,
        a.source_type_title,
        a.application_status
    from workers as w
        left join applications as a
            on w.candidate_id = a.candidate_id
        left join referrals as r on
            a.application_id = r.referral_application_id
    where (a.source_title ilike '%referral%' or r.referral_date is not null) and w.worker_status in ('active')
    qualify row_number() over (partition by w.worker_id order by r.referral_date desc nulls last, a.application_status_order desc) = 1
)

select * from final
