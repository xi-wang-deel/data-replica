-- alert_customer_conversation_interactions.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts']
) }}

with interactions as (

    select *
    from {{ ref('fact_customer_conversation_interactions') }}
    where channel not in ('hubspot', 'braze', 'admin')

),

final as (

    select
        channel,
        'data_freshness' as metric,
        max(start_at) as most_recent_record,
        'U05LV7MKGKT' as slack_user_id
    from interactions
    group by all
    having most_recent_record < current_date - 2

    union all

    select
        channel,
        'sentiment_score_freshness' as metric,
        max(start_at) as most_recent_record,
        'U08R11MF8HY' as slack_user_id
    from interactions
    where sentiment_score_total_sentiment_score is not null
    group by all
    having most_recent_record < current_date - 2

    union all

    select
        channel,
        'ai_summary_freshness' as metric,
        max(start_at) as most_recent_record,
        'U07DVA9NDLH' as slack_user_id
    from interactions
    where ai_conversation_summary is not null
    group by all
    having most_recent_record < current_date - 2

    union all

    select
        channel,
        'root_cause_freshness' as metric,
        max(start_at) as most_recent_record,
        'U07DVA9NDLH' as slack_user_id
    from interactions
    where ai_root_cause_category is not null
    group by all
    having most_recent_record < current_date - 7

)

select *
from final
order by channel, metric
