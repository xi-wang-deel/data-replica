-- alert_braze_freshness.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts'],
) }}

with final as (
    select max(updated_at) as max_updated_at
    from {{ ref('braze_users') }}
)

select max_updated_at < current_timestamp - interval '5 minutes' as is_stale
from final
