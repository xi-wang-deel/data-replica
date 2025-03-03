-- alert_jira_audit_log_changes.sql


{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts']
) }}


select
    l.created_at,
    l.category,
    u.user_name,
    l.summary,
    l.object_item,
    l.associated_items,
    l.changed_values
from
    {{ ref('stg_api__jira_audit_logs') }} as l
    left join {{ ref('stg_jira_deel__user') }} as u
        on l.author_account_id = u.id
where
    l.category in (
        'projects',
        'workflows',
        'applications',
        'notifications',
        'custom field context'
    )
    and date_trunc('day', l.created_at) = current_date() - 1
order by l.created_at asc
