-- stg_slack_deel__public_channels_daily_activity

{{
  config(
    materialized = 'view',
    schema = 'slack_deel',
    tags = ['daily']
  )
}}

with final as (
    select

        -- PK
        {{ dbt_utils.generate_surrogate_key(['channel_id', "DATE"]) }} as unique_key,

        -- IDs
        enterprise_id as slack_enterprise_id,
        team_id as slack_team_id,
        channel_id as slack_channel_id,

        -- Strings

        -- Numerics
        total_members_count,
        full_members_count,
        guest_members_count,
        messages_posted_count,
        messages_posted_by_members_count,
        members_who_viewed_count,
        reactions_added_count,


        -- Booleans
        iff(visibility = 'public', true, false) as is_public,
        is_shared_externally,

        -- Dates

        -- Timestamps
        to_timestamp("DATE") as calendar_date,
        to_timestamp(date_created) as channel_created_at,
        to_timestamp(date_last_active) as channel_last_active_at,
        to_timestamp(_ingested_at) as api_ingested_at,

        -- JSON
        originating_team,
        shared_with,
        externally_shared_with_organizations

    from
        {{ source('slack_api', 'analytics_public_channels') }}

)

select *
from final
