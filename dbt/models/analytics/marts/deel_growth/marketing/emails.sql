-- emails

{{ config(
    schema = 'marketing',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = 'table',
    tags = ['salesforce']
) }}

with email_events as (
    select * from {{ ref('int_email_events') }}
),

final as (
    select
        source,
        email_campaign_id,
        email_chain_id,
        min(case when email_event = 'Sent' then created_at end) as sent_at,
        min(case when email_event = 'Delivered' then created_at end) as delivered_at,
        min(case when email_event = 'Opened' then created_at end) as opened_at,
        min(case when email_event = 'Clicked' then created_at end) as clicked_at,
        min(case when email_event = 'Bounced' then created_at end) as bounced_at,
        min(case when email_event = 'Opted Out' then created_at end) as opted_out_at,
        min(case when email_event = 'Marked Spam' then created_at end) as marked_spam_at
    from email_events
    group by 1, 2, 3
)

select * from final
