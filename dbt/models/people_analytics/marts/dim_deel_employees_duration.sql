-- dim_deel_employees_duration
{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'marts',
    tags = ['people'],
    )
}}

with final as (
    select
        worker_id,
        department_tier_2,
        start_date,
        end_date,
        termination_type,
        -- Flag only voluntary terminations
        case
            when coalesce(end_date > start_date, false) and termination_type = 'Voluntary' then 1
            else 0
        end as is_terminated,
        greatest(datediff(day, start_date, coalesce(end_date, current_date())), 0) as duration_days
    from {{ ref('im_worker_profile') }}
    where
        start_date is not null
        and start_date >= dateadd(year, -3, current_date())

)

select * from final
