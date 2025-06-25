-- fact_compliance_certifications

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'marts',
    tags = ['people'],
    )
}}

with workers as (
    select distinct
        o.hris_organization_user_id as user_id,
        e.worker_id,
        e.preferred_name,
        e.work_email,
        e.worker_status
    from {{ ref('dim_deel_employees_hris_cleaned') }} as e
        left join {{ ref('dim_hris_organization_users') }} as o
            on e.hris_profile_id = o.hris_profile_id
    where worker_status in ('active', 'onboarding', 'terminated')
),

course_standardization_map as (
    select * from (
        values
        ('Anti-Corruption', 'Anti-Corruption', 'Compliance at Deel'),
        ('Global Anti-Money Laundering (AML)/Counter-Terrorist Financing (CTF) and Sanctions', 'Anti-Money Laundering', 'Compliance at Deel'),
        ('Anti-Money Laundering', 'Anti-Money Laundering', 'Compliance at Deel'),
        ('Risk Reporting', 'Risk Reporting', 'Compliance at Deel'),
        ('Privacy and Data Protection Compliance', 'Privacy and Data Protection', 'Compliance at Deel'),
        ('Deel Code of Conduct Policy', 'Code of Conduct Policy', 'Deel Policies'),
        ('Deel\'s Acceptable Use Policy', 'Acceptable Use Policy', 'Deel Policies'),
        ('Deel Acceptable Use Policy', 'Acceptable Use Policy', 'Deel Policies'),
        ('Compliance at Deel', 'Anti-Corruption', 'Compliance at Deel'),
        ('Compliance at Deel', 'Anti-Money Laundering', 'Compliance at Deel'),
        ('Compliance at Deel', 'Privacy and Data Protection', 'Compliance at Deel'),
        ('Compliance at Deel', 'Risk Reporting', 'Compliance at Deel'),
        ('Deel Policies', 'Code of Conduct Policy', 'Deel Policies'),
        ('Deel Policies', 'Acceptable Use Policy', 'Deel Policies')
    )
        as mapping (course_name, cleaned_course_name, course_category)
),


course_categorization_map as (
    select distinct
        cleaned_course_name,
        course_category
    from course_standardization_map
),

workers_courses as (
    select
        w.*,
        cleaned_course_name as course_name,
        course_category,
        'Not Started' as status
    from workers as w
        cross join course_categorization_map
),

filtered_journeys as (
    select
        j.* exclude step_title,
        case
            when j.journey_title ilike any ('Compliance at Deel%', 'Deel Policies%') and step_title ilike any (
                '%Deel\'s Acceptable Use Policy%',
                '%Deel Code of Conduct Policy%',
                '%Global Anti-Money Laundering (AML)/Counter-Terrorist Financing (CTF) and Sanctions%',
                '%Anti-Corruption%',
                '%Privacy and Data Protection Compliance%',
                '%Risk Reporting%'
            ) then 'Deel Journeys'
            when j.journey_title ilike any (
                'Compliance: Risk Reporting%',
                'Compliance: Global Anti-Money Laundering (AML)/Counter-Terrorist Financing (CTF) and Sanctions Compliance Training%',
                'Compliance: Anti-Corruption%',
                'Compliance: Privacy and Data Protection%',
                'Deel\'s Acceptable Use Policy%',
                'Deel Code of Conduct Policy%'
            ) and step_title ilike any (
                '%Deel\'s Acceptable Use Policy%',
                '%Deel Code of Conduct Policy%',
                '%Global Anti-Money Laundering (AML)/Counter-Terrorist Financing (CTF) and Sanctions%',
                '%Anti-Corruption%',
                '%Privacy and Data Protection Compliance%',
                '%Risk Reporting%'
            ) then 'Deel Learning - Single Courses'
            when
                j.journey_title ilike 'Welcome to Deel: Get to Know Us%' and step_title ilike any ('%Compliance at Deel%', '%Deel Policies%')
                then 'Safeguard'
            when
                j.journey_title ilike 'Welcome to Deel - Your Onboarding Journey!%'
                and step_title ilike any ('%Compliance at Deel%', '%Deel Policies%')
                then 'Atlantic Money'
            when
                j.journey_title ilike 'Deel: Compliance and Policies%' and step_title ilike any ('%Compliance at Deel%', '%Deel Policies%')
                then 'EAG'
        end as source,
        trim(regexp_replace(replace(step_title, 'Welcome to ', ''), '[^[:ascii:]]', '')) as step_title
    from {{ ref('dim_deel_engage_journey_structure') }} as j
    where
        j.organization_id = 3536
        and source is not null
),

assignments as (
    select *
    from {{ ref('stg_deel_hr_suite__assignments') }} as a
        inner join filtered_journeys as j
            on a.assignable_id = j.journey_id
    where a.assignable_type ilike 'journey'
),

latest_completions as (
    select *
    from {{ ref('stg_deel_hr_suite__completions') }}
    qualify row_number()
        over
        (partition by completable_id, completion_by_hris_organization_user_id order by updated_at desc)
    = 1
),

engage_courses as (
    select
        w.worker_id,
        w.work_email,
        a.step_title as course_name,
        a.source,
        a.created_at::date as enrollment_date,
        c.updated_at::date as completion_date,
        coalesce(c.percentage, 0) as percentage
    from assignments as a
        left join latest_completions as c
            on
                a.step_id = c.completable_id
                and a.assignee_hris_organization_user_id = c.completion_by_hris_organization_user_id
        inner join workers as w on a.assignee_hris_organization_user_id = w.user_id
),

bigdot_courses as (
    select
        worker_id,
        bigdot_email as work_email,
        course_name,
        'Big DOT' as source,
        enrollment_date,
        completion_date,
        percentage
    from {{ ref('int_bigdot_compliance_courses') }}
),

all_courses as (
    select * from engage_courses
    union all
    select * from bigdot_courses
),

standard_courses as (
    select
        worker_id,
        work_email,
        cleaned_course_name as course_name,
        source,
        enrollment_date,
        completion_date,
        percentage,
        dateadd(day, 365, completion_date) as renewal_date,
        case
            when current_date() > renewal_date then 'Overdue'
            when percentage = 100 then 'Completed'
            when percentage > 0 then 'In Progress'
            else 'Not Started'
        end as status,
        case
            when status = 'Completed' then 1
            when status = 'Not Started' then 2
            when status = 'In Progress' then 3
            when status = 'Overdue' then 4
        end as status_order
    from all_courses as a
        left join course_standardization_map as m on a.course_name = m.course_name
    qualify row_number() over (partition by worker_id, cleaned_course_name order by status_order asc nulls last) = 1
),

final as (
    select
        w.user_id,
        w.worker_id,
        w.work_email,
        w.preferred_name,
        w.worker_status,
        w.course_name,
        w.course_category,
        s.source,
        s.enrollment_date,
        s.completion_date,
        s.renewal_date,
        coalesce(s.status, 'Not Started') as course_status
    from workers_courses as w
        left join standard_courses as s on w.worker_id = s.worker_id and w.course_name = s.course_name
)

select * from final
