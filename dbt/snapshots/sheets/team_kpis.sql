{% snapshot team_kpis_snapshot %}

{{ config(
    tags = ['okr_snapshot', 'okr'],
    target_schema = 'deel_objectives',
    unique_key = 'kpi_id',
    strategy = 'check',
    check_cols = 'all',
    enabled = False
  )
}}

-- TODO: Change strategy back to timestamp

select
    _row as kpi_id,
    nullif(level, '-') as level,
    nullif(department, '-') as department,
    nullif(team, '-') as team,
    nullif(baseline, '-') as baseline,
    nullif(goal, '-') as goal,
    nullif(objective, '-') as objective,
    nullif(result, '-') as result,
    nullif(period, '-') as period,
    nullif(owner, '-') as owner,
    nullif(state, '-') as state,
    nullif(looker_or_manual_, '-') as metric_method,
    active as is_active,
    _fivetran_synced
from
    {{ source('google_sheets_inhouse_ingestion', 'team_kpis') }}

{% endsnapshot %}