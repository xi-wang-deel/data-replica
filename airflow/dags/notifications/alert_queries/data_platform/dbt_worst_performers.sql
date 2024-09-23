with dbt_executions as (
    select
        model,
        lower(schema) as schema,
        lower(database) as database,
        dbt_run_started_at,
        total_run_time_seconds_dbt
    from analytics.data_internal.fact_dbt_model_executions
    where
        dbt_run_started_at >= current_date - interval '30 days'
        and (tags::text ilike '%"hourly"%'
            or tags::text ilike '%"daily"%')
),

monthly_run_time as (
    select
        model,
        schema,
        database,
        round(avg(total_run_time_seconds_dbt) / 60, 2) as monthly_run_time
    from dbt_executions
    group by all
),

last_week_run_time as (
    select
        model,
        schema,
        database,
        round(avg(total_run_time_seconds_dbt) / 60, 2) as last_week_run_time
    from dbt_executions
    where dbt_run_started_at >= current_date - interval '7 days'
    group by all
),

compare_model_performance as (
    select
        model,
        schema,
        database,
        monthly_run_time,
        last_week_run_time,
        round((last_week_run_time - monthly_run_time) / nullif(monthly_run_time, 0), 2) as pct_change
    from
        monthly_run_time as mrt
        left join last_week_run_time as lwrt
            using(model, schema, database)
),

node_attributes as (
    select *
    from transformation.data_internal.int_dbt_models
)

select
    coalesce(na.group_name, 'no_group') as group_name,
    coalesce(na.slack_group_id, 'S06H6R3UG7K') as slack_group_id,
    cmp.model,
    cmp.schema,
    cmp.database,
    cmp.monthly_run_time,
    cmp.last_week_run_time,
    cmp.pct_change
from compare_model_performance as cmp
    inner join node_attributes as na
        on cmp.database || '.' || cmp.schema || '.' || cmp.model = na.table_reference
where
    cmp.pct_change >= .25
    and greatest(cmp.monthly_run_time, cmp.last_week_run_time) >= 3
    and cmp.database in ('analytics', 'transformation')
order by na.group_name, cmp.database, cmp.schema, cmp.model desc
