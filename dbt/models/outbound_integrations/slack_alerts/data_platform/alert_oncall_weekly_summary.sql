-- alert_oncall_weekly_summary.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts'],
) }}


with dag_stats as ( -- get dag stats for last completed week
    select
        dag_id,
        date_trunc('week', execution_date) as week,
        min(execution_date)::date as min_date,
        max(execution_date)::date as max_date,
        count_if(state = 'failed') as dag_failures,
        count_if(state = 'success') as dag_successes,
        count(*) as dag_runs,
        round(round(count_if(state = 'success') / nullif(count(*), 0), 2) * 100, 0) || '%' as success_rate
    from {{ ref('airflow_logs') }}
    where
        date_trunc('week', execution_date) = date_trunc('week', current_date)
        and dag_id in ('dbt_core_midnight', 'dbt_core_deel_databases')
        and task_id = 'dbt_build'
    group by all
    order by 1, 2
),

dag_summary as ( -- create messaging
    select
        '`' || dag_id || '`' || ' had a success rate of ' || success_rate
        || ' (' || dag_successes || '/' || dag_runs || ' runs successful)' as message
    from dag_stats
),

dag_summary_one_row as ( -- turn messaging into two columns and single row
    select
        max(case when message like '%dbt_core_deel_databases%' then message end) as dbt_core_deel_databases,
        max(case when message like '%dbt_core_midnight%' then message end) as dbt_core_midnight
    from dag_summary
),

weekly_assignments as ( -- get weekly assignments for pipeline (current week)
    select
        max(assignment_start_date) as assignment_start_date,
        max(assignment_end_date) as assignment_end_date,
        listagg('<@' || slack_user_id || '>', ' and ') as assignees
    from {{ ref('ae_pipeline_schedule') }}
    where date_trunc(week, assignment_start_date) = date_trunc(week, current_date + interval '1 day')
),

final as ( -- turn into a single row of data to pull from in message output
    select
        wa.assignment_start_date,
        wa.assignment_end_date,
        wa.assignees,
        ds.dbt_core_deel_databases,
        ds.dbt_core_midnight
    from
        weekly_assignments as wa
        left join dag_summary_one_row as ds
)

select 'Last week, we had the following performance on our two primary DAGs:
    • ' || dbt_core_deel_databases || '
    • ' || dbt_core_midnight || '

For the week of `' || assignment_start_date || ' - ' || assignment_end_date || '` the AEs assigned are ' || assignees || '.' as message


from final
