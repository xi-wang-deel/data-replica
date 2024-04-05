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
    goal,
    objective,
    result,
    period,
    owner,
    state,
    metric_method
from
    {{ ref('team_kpis_snapshot') }}
where
    is_active = true
    and dbt_valid_to is null
