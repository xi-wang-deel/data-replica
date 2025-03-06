-- alert_fintech_dbt_unreferenced_models

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts'],
) }}

select
    s.node_name as table_name,
    s.database,
    s.schema,
    s.node_file_path as path
from {{ ref('stg_dbt_manifest_deel__nodes') }} as s
    left join {{ ref('stg_dbt_manifest_deel__nodes') }} as dependency
        on dependency.depends_on ilike concat('%', s.node_id, '%')
where
    s.schema in ('finance', 'payments', 'treasury', 'fintech')
    and dependency.node_id is null
