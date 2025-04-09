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
        {{ ref('dim_workers_source') }}
    where organization_id = 'a791b0d2-a87a-4e81-89c8-36908f7bd193'
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['f.worker_id', 'f.base_month']) }} as unique_key,
        f.base_month,
        f.worker_id,
        f.preferred_name,
        we.work_email,
        f.department_top_level,
        f.department_tier_2,
        f.department_tier_3,
        f.department_tier_4,
        f.contract_country,
        initcap(lower(trim(
            /* 4) collapse multiple spaces to one */
            regexp_replace(
                /* 3) remove all commas */
                regexp_replace(
                    /* 2) replace '&' with 'and' */
                    regexp_replace(
                        /* 1) remove unwanted tokens */
                        f.job_title,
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
        ))) as simplified_job_title,
        f.job_title,
        f.was_active_first_day_of_month

    from {{ ref('fact_workers_daily_activity') }} as f
        left join work_emails as we
            on f.worker_id = we.worker_id

    qualify row_number() over (partition by f.worker_id, f.base_month order by f.base_date desc) = 1 -- gets the latest monthly entry for the worker
)

select * from final
