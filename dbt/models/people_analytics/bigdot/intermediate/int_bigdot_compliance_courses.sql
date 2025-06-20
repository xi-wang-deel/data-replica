-- int_bigdot_compliance_courses

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'int_compliance',
    tags = ['people']
  )
}}

with workers as (
    select distinct
        o.hris_organization_user_id as user_id,
        e.work_email
    from {{ ref('dim_deel_employees_hris_cleaned') }} as e
        left join {{ ref('dim_hris_organization_users') }} as o
            on e.hris_profile_id = o.hris_profile_id
    where worker_status in ('active', 'onboarding', 'terminated')
),

cleaned as (
    select
        *,
        replace(lower({{ english_characters_only('username') }}), '@del.com', '@deel.com') as bigdot_email
    from {{ ref('stg_bigdot_deel__courses') }}
),

final as (
    select
        w.user_id,
        w.work_email,
        bigdot_email,
        course_name,
        enrollment_at::date as enrollment_date,
        completion_date as completion_date,
        case
            when completion_date is null then 0
            else 100
        end as percentage
    from cleaned
        left join workers as w on bigdot_email = w.work_email
    where course_name in (
        'Anti-Corruption',
        'Anti-Money Laundering',
        'Risk Reporting',
        'Privacy and Data Protection Compliance',
        'Deel Code of Conduct Policy',
        'Deel Acceptable Use Policy'
    )
    and username <> '' and username is not null
)

select *
from final
