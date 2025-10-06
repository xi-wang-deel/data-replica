-- dim_snowflake_users.sql

{{
  config(
    materialized = 'table',
    schema = 'data_internal',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    tags = ['daily']
  )
}}

with snowflake_users as (
    select
        name,
        login_name,
        email,
        default_warehouse,
        default_role,
        disabled,
        created_at,
        last_success_login,
        is_service_user
    from {{ ref('stg_snowflake_security_monitoring__users_active') }}
),

org_chart as (
    select
        deel_work_email,
        name,
        job_title,
        department
    from {{ ref('int_deel_employees') }}
),

monthly_usage as (
    select
        user_name,
        count(distinct query_id) as query_last_3m
    from {{ ref('stg_snowflake_security_monitoring__access_history_archive') }}
    where
        query_start_time >= date_trunc(month, current_date) - interval '3 month'
        and query_start_time <= date_trunc(month, current_date)
    group by 1
),

final as (
    select
        lower(su.name) as snowflake_username,
        oc.deel_work_email,
        oc.name as org_chart_name,
        oc.job_title,
        oc.department,
        su.default_warehouse,
        su.default_role,
        su.disabled,
        su.created_at,
        su.last_success_login,
        su.is_service_user,
        ma.query_last_3m
    from
        snowflake_users as su
        left join org_chart as oc
            on lower(su.email) = lower(oc.deel_work_email)
        left join monthly_usage as ma
            on su.name = ma.user_name
)

select *
from final
