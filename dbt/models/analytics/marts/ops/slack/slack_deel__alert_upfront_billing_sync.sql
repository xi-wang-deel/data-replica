-- slack_deel__alert_upfront_billing_sync.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'ops',
    tags = ['hourly']
  )
}}

with final as (
    select
        channel_message_id,
        slack_channel_id,
        slack_channel_name,
        created_at,
        message_data,
        message_analytics,
        message_analytics['Message']::text as message,
        message_analytics['Opportunity_ID']::text as opportunity_id,
        message_analytics['User']::text as slack_user,
        message_analytics['Error']::text as error,
        iff(error is null, true, false) as is_error_alert
    from {{ ref('stg_slack_deel__knime_channel_messages') }}
    where slack_channel_name = 'alert-upfront-billing-sync'
)

select *
from final
