
with alter_wh_queries as (
    select
        user_name,
        role_name,
        query_type,
        count(1) as query_count,

    from raw.security_monitoring.t_account_usage_query_history_archive
    where
        (start_time::date = current_date - 1 or end_time::date = current_date - 1)
        and query_text ilike '%alter warehouse%'
        and lower(query_type) not in ('select')
        and lower(execution_status) = 'success'
    group by all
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
        alter_wh_queries.user_name,
        coalesce(slack_user_id, 'S07T0112Q5U') as slack_user_id,
        role_name,
        query_type,
        sum(query_count) as query_count
    from alter_wh_queries
        left join snowflake_users
            on alter_wh_queries.user_name = snowflake_users.user_name
        left join deel_org_chart
            on deel_org_chart.deel_work_email = snowflake_users.user_email
    group by all
)

select *
from final
order by 1, 2, 3, 4
