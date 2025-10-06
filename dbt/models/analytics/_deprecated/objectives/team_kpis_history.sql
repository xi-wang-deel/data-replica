{{ config(
    schema = 'okrs',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = 'view',
    tags = ['sheets', 'okr'],
    enabled = false
) }}

select
    kpi_id,
    dbt_valid_from as as_of_date,
    level,
    department,
    team,
    baseline,
    objective,
    goal,
    result,
    period,
    owner,
    state,
    metric_method,
    case 
        when dbt_valid_from = last_value(dbt_valid_from) over (partition by date_trunc('month', dbt_valid_from) order by dbt_valid_from) then true
        else false
    end as month_latest_result,
    dbt_valid_from as valid_from,
    dbt_valid_to as valid_to
from
    {{ ref('team_kpis_snapshot') }}
where
    is_active = true
