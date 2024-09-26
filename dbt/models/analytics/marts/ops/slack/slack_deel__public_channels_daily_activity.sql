-- slack_deel__public_channels_daily_activity.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'ops',
    tags = ['hourly']
  )
}}

with channels_activity as (
    select *
    from {{ ref('stg_slack_deel__api_public_channels_daily_activity') }}
),

channels as (
    select *
    from {{ ref('stg_slack_deel__channel') }}
),

final as (
    select

        --PK
        ca.unique_key,

        -- IDs
        ca.slack_channel_id,

        -- Strings
        ch.channel_name,

        -- Numerics
        ca.total_members_count,
        ca.full_members_count,
        ca.guest_members_count,
        ca.messages_posted_count,
        ca.messages_posted_by_members_count,
        ca.members_who_viewed_count,
        ca.reactions_added_count,


        -- Booleans
        ch.is_externally_shared,
        ch.is_org_shared,
        iff(ch.channel_name like 'cs-%-deel', true, false) as is_cs_support_channel,


        -- Dates

        -- Timestamps
        ca.calendar_date,
        ca.channel_created_at,
        ca.channel_last_active_at

        -- JSON

    from
        channels_activity as ca
        left join channels as ch
            on ca.slack_channel_id = ch.slack_channel_id
)

select *
from final
