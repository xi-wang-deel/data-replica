{% snapshot team_kpis_snapshot %}

{{ config(
    tags = ['okr_snapshot', 'okr'],
    target_schema = 'deel_objectives',
    unique_key = 'kpi_id',
    strategy = 'check',
    check_cols = ['goal', '_fivetran_synced'],
  )
}}

-- TODO: Change strategy back to timestamp

select
    _row as kpi_id,
    nullIf(level, '-') as level,
    nullIf(department, '-') as department,
    nullIf(team, '-') as team,
    nullIf(baseline, '-') as baseline,
    nullIf(goal, '-') as goal,
    nullIf(objective, '-') as objective,
    nullIf(result, '-') as result,
    nullIf(period, '-') as period,
    nullIf(owner, '-') as owner,
    nullIf(state, '-') as state,
    nullIf(looker_or_manual_, '-') as metric_method,
    active as is_active,
    _fivetran_synced,
    current_timestamp() as dbt_snapshot_at
from 
    {{ source('google_sheets', 'team_kpis') }}

{% endsnapshot %}