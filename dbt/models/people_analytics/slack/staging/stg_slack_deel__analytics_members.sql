-- stg_slack_deel__analytics_members

{{
  config(
    materialized = 'view',
     database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'slack_deel',
    tags = ['people']
  )
}}

with final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['user_id', 'date']) }} as unique_key,
        user_id as slack_user_id,
        enterprise_id as slack_enterprise_id,
        team_id as slack_team_id,
        -- Strings
        email_address as work_email,

        -- Numerics
        channel_messages_posted_count,
        files_added_count,
        messages_posted_count,
        reactions_added_count,
        search_count,
        slack_calls_count,
        slack_huddles_count,
        total_calls_count,
        -- Booleans
        is_active,
        is_active_android,
        is_active_apps,
        is_active_desktop,
        is_active_ios,
        is_active_slack_connect,
        is_active_workflows,
        is_billable_seat,
        is_guest,

        -- Dates
        date,
        -- Timestamps
        to_timestamp_ntz(date_claimed) as user_claimed_at

        -- JSON

    from
        {{ source('slack_api', 'analytics_members') }}

)

select *
from final
