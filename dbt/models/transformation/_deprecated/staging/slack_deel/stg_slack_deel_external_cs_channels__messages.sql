-- stg_slack_deel_external_cs_channels__messages.sql

{{
  config(
    materialized = 'view',
    schema = 'slack_deel',
    tags = ['hourly'],
    enabled = False
  )
}}

with final as (
    select distinct -- adding distinct here as we are getting duplicates at the moment. Jira: https://letsdeel.atlassian.net/browse/DR-28345, Slack: https://letsdeel.slack.com/archives/C06BXR86VJ7/p1758205040689119
        -- PK
        {{ dbt_utils.generate_surrogate_key(['channel_id', 'client_msg_id', 'user', 'ts']) }} as unique_key,

        -- IDs
        channel_id as slack_cs_message_channel_id,
        channel as slack_cs_message_channel,
        client_msg_id as slack_cs_message_client_msg_id,
        user as slack_cs_message_user_id,
        inviter as slack_cs_message_inviter_id,
        parent_user_id as slack_cs_message_parent_user_id,
        bot_id as slack_cs_message_bot_id,
        app_id as slack_cs_message_app_id,
        tab_id as slack_cs_message_tab_id,
        tab_added_user_id as slack_cs_message_tab_added_user_id,
        trigger_id as slack_cs_message_trigger_id,
        team as slack_cs_message_team_id,
        source_team as slack_cs_message_source_team_id,
        user_team as slack_cs_message_user_team_id,

        -- Strings
        text as slack_cs_message_text,
        permalink as slack_cs_message_permalink,
        subtype as slack_cs_message_subtype,
        username as slack_cs_message_username,
        topic as slack_cs_message_topic,
        name as slack_cs_message_name,
        old_name as slack_cs_message_old_name,
        purpose as slack_cs_message_purpose,
        latest_reply as slack_cs_message_latest_reply,
        type as slack_cs_message_type,

        -- Numerics
        reply_count as slack_cs_message_reply_count,
        reply_users_count as slack_cs_message_reply_users_count,

        -- Booleans
        is_locked as slack_cs_message_is_locked,
        hidden as slack_cs_message_is_hidden,
        upload as slack_cs_message_is_upload,
        display_as_bot as slack_cs_message_is_displayed_as_bot,
        no_notifications as slack_cs_message_has_no_notifications,
        subscribed as slack_cs_message_is_subscribed,

        -- Timestamps
        to_timestamp(_filter_from) as slack_cs_message_filter_from_at,
        to_timestamp(_filter_to) as slack_cs_message_filter_to_at,
        to_timestamp(to_number(ts)) as slack_cs_message_at,
        to_timestamp(to_number(thread_ts)) as slack_cs_message_thread_at,

        -- JSON / Variants
        canvas_update_section_ids as slack_cs_message_canvas_update_section_ids,
        canvas_update_user_ids as slack_cs_message_canvas_update_user_ids,
        canvas_update_canvas_id as slack_cs_message_canvas_update_canvas_id,
        canvas_update_ai_summary_blocks as slack_cs_message_canvas_update_ai_summary_blocks,
        attachments as slack_cs_message_attachments,
        pinned_to as slack_cs_message_pinned_to,
        blocks as slack_cs_message_blocks,
        reply_users as slack_cs_message_reply_users,
        reactions as slack_cs_message_reactions,
        files as slack_cs_message_files,
        x_files as slack_cs_message_x_files,
        pinned_info as slack_cs_message_pinned_info,
        user_profile as slack_cs_message_user_profile,
        bot_profile as slack_cs_message_bot_profile,
        language as slack_cs_message_language,
        root as slack_cs_message_root,
        edited as slack_cs_message_edited,
        icons as slack_cs_message_icons,
        room as slack_cs_message_room,
        metadata as slack_cs_message_metadata

    from
        {{ source('slack_deel_external_stream', 'messages') }}
)

select *
from final
