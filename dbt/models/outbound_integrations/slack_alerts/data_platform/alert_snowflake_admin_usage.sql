-- alert_snowflake_admin_usage.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts'],
) }}

with admin_queries as (
    select
        user_name,
        role_name,
        query_type,
        query_text,
        1 as query_count,
        is_client_generated_statement
    from {{ ref('stg_security_monitoring__admin_account_usage_query_history_archive') }}
    where
        start_time::date = current_date - 1
        and upper(user_name) not in ('ADAPTIVE_MONITOR')
        and role_name not in ('USERADMIN')
        and is_client_generated_statement = false
    group by all
    order by 1, 2
),

snowflake_users as (
    select
        name as user_name,
        lower(email) as user_email
    from {{ ref('stg_snowflake_security_monitoring__users_active') }}
),

deel_org_chart as (
    select
        lower(deel_work_email) as deel_work_email,
        slack_user_id
    from {{ ref('dim_deel_org_chart_relationships') }}
),

final as (
    select
        admin_queries.user_name,
        coalesce(deel_org_chart.slack_user_id, 'S07T0112Q5U') as slack_user_id,
        admin_queries.role_name,
        admin_queries.query_type,
        sum(admin_queries.query_count) as query_count
    from admin_queries
        left join snowflake_users
            on admin_queries.user_name = snowflake_users.user_name
        left join deel_org_chart
            on snowflake_users.user_email = deel_org_chart.deel_work_email
    group by all
)

select *
from final
order by 1, 2, 3, 4
