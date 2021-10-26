{{ config(
    schema = 'okrs',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = 'view',
    tags = ['sheets', 'okr']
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
    dbt_valid_from as valid_from,
    dbt_valid_to as valid_to
from
    {{ ref('team_kpis_snapshot') }}
where
    is_active = true
    and dbt_valid_to is not null