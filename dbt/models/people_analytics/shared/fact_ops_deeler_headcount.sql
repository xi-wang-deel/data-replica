-- fact_ops_deeler_headcount.sql

{{
  config(
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    materialized = 'table',
    schema = 'shared',
    tags = ['daily']
  )
}}

with work_emails as (
    select
        worker_id,
        work_email
    from
        {{ source('ddd_people', 'dim_workers_source') }}
    where organization_id = 'a791b0d2-a87a-4e81-89c8-36908f7bd193'
),

managers_job_titles as (
    select distinct
        work_email,
        job_title
    from {{ ref('fact_workers_daily_activity') }}
    where is_manager = true
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['f.worker_id', 'f.base_date']) }} as unique_key,
        f.base_date,
        f.base_month,
        f.worker_id,
        f.contract_oid,
        f.preferred_name,
        we.work_email,
        f.department_top_level,
        f.ops_department,
        f.ops_subteam,
        f.department_tier_2,
        f.department_tier_3,
        f.department_tier_4,
        f.division,
        f.contract_country,
        f.simplified_job_title,
        f.job_title,
        f.manager_preferred_name,
        f.manager_work_email,
        jt.job_title as manager_job_title,
        initcap(lower(trim(
        /* 4) collapse multiple spaces to one */
            regexp_replace(
            /* 3) remove all commas */
                regexp_replace(
                /* 2) replace '&' with 'and' */
                    regexp_replace(
                    /* 1) remove unwanted tokens */
                        jt.job_title,
                        '(\\b(Senior|Junior|I|II|lI|l|APAC|EMEA|Americas|NAM|US|MM|SMB|ENT|Ghostbuster|Associate|/|Enterprise)\\b)',
                        '',
                        1,
                        0,
                        'i'
                    ),
                    '&',
                    'and',
                    1,
                    0,
                    'i'
                ),
                ',',
                ''
            )
        ))) as manager_simplified_job_title,
        f.was_active_first_day_of_month,
        f.was_active_last_day_of_month,
        f.was_active_whole_month,
        f.was_hired_this_day,
        f.was_hired_this_month,
        f.was_terminated_this_day,
        f.was_terminated_this_month

    from {{ ref('fact_workers_daily_activity') }} as f
        left join work_emails as we
            on f.worker_id = we.worker_id
        left join managers_job_titles as jt
            on f.manager_work_email = jt.work_email

    qualify row_number() over (partition by f.worker_id, f.base_date order by f.was_terminated_this_day asc, f.base_date desc) = 1 -- remove workers with two contracts active at the same time
)

select * from final
