with admin_queries as (
    select
        user_name,
        role_name,
        query_type,
        query_text,
        1 as query_count,
        is_client_generated_statement
    from raw.security_monitoring.admin_account_usage_query_history_archive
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
    from raw.security_monitoring.users_active
),

deel_org_chart as (
    select
        lower(deel_work_email) as deel_work_email,
        slack_user_id
    from analytics.data_internal.dim_deel_org_chart_relationships
),

final as (
    select
        admin_queries.user_name,
        coalesce(slack_user_id, 'S07T0112Q5U') as slack_user_id,
        role_name,
        query_type,
        sum(query_count) as query_count
    from admin_queries
        left join snowflake_users
            on admin_queries.user_name = snowflake_users.user_name
        left join deel_org_chart
            on deel_org_chart.deel_work_email = snowflake_users.user_email
    group by all
)

select *
from final
order by 1, 2, 3, 4
