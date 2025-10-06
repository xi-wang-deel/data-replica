-- alert_zendesk_audit_log_changes.sql


{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts']
) }}


select
    al.created_at,
    al.actor_name,
    al.source_type,
    al.action,
    al.source_label,
    al.change_description
from
    {{ ref('stg_api__zendesk_audit_logs') }} as al
where
    al.source_type in (
        'automation',
        'group',
        'macro',
        'rule',
        'sla/policy',
        'trigger'
    )
    and date_trunc('day', al.created_at) = current_date() - 1
order by al.created_at asc
