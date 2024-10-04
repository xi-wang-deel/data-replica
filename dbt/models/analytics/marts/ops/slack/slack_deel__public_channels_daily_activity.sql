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
    select
        *,
        iff(messages_posted_count > 0, true, false) as were_messages_posted_on_this_day,
        iff(messages_posted_by_members_count > 0, true, false) as were_messages_posted_by_members_on_this_day
    from {{ ref('stg_slack_deel__api_public_channels_daily_activity') }}
),

channels as (
    select *
    from {{ ref('base_slack_deel__channels') }}
),

base_organization as (
    select *
    from {{ ref('base_organization') }}
),

base_organization as (
    select *
    from {{ ref('base_organization') }}
),

final as (
    select

        --PK
        ca.unique_key,

        -- IDs
        ca.slack_channel_id,

        -- Strings
        ch.channel_name,
        bo.slack_node,
        bo.name as organization_name,
        bo.organization_id,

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
        ch.is_private,
        ca.were_messages_posted_on_this_day as was_active_on_this_day,
        ca.were_messages_posted_by_members_on_this_day as were_members_active_on_this_day,
        ch.is_cs_support_channel,
        iff(sum(ca.messages_posted_count)
            over (
                partition by ca.slack_channel_id
                order by ca.channel_activity_date
                rows between 29 preceding and current row
            )
        = 0,
        false, true) as was_active_last_30_days,
        iff(sum(ca.messages_posted_by_members_count)
            over (
                partition by ca.slack_channel_id
                order by ca.channel_activity_date
                rows between 29 preceding and current row
            )
        = 0,
        false, true) as were_members_active_last_30_days,


        -- Dates

        -- Timestamps
        ca.channel_activity_date,
        ca.channel_created_at,
        ca.channel_last_active_at

        -- JSON

    from
        channels_activity as ca
        left join channels as ch
            on ca.slack_channel_id = ch.slack_channel_id
        left join base_organization as bo
            on ca.slack_channel_id = bo.slack_channel_id
)

select *
from final
