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
        {{ dbt_utils.generate_surrogate_key(['f.worker_id', 'f.base_date']) }} as unique_key,
        f.base_date,
        f.base_month,
        f.worker_id,
        f.contract_oid,
        f.preferred_name,
        we.work_email,
        f.department_top_level,
        f.ops_department,
        f.department_tier_2,
        f.department_tier_3,
        f.department_tier_4,
        f.contract_country,
        f.simplified_job_title,
        f.job_title,
        f.manager_preferred_name,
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

    qualify row_number() over (partition by f.worker_id, f.base_date order by f.was_terminated_this_day asc, f.base_date desc) = 1 -- remove workers with two contracts active at the same time
)

select * from final
