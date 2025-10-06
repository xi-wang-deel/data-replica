-- alert_zendesk_no_chats_in_the_last_hour.sql


{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts']
) }}


with base as (
    select
        created_at,
        ticket_id
    from {{ ref('stg_zendesk_support_deel__tickets') }}
    where
        via_channel in ('native_messaging', 'sunshine_conversations_api', 'chat')
        and date_trunc('hour', created_at) = date_trunc('hour', current_timestamp) - interval '2 hour'
    order by created_at desc
)

select iff(count(*) = 0, true, false) as send_if_true
from
    base
