-- stg_slack_deel_external_cs_channels__channels

{{
  config(
    materialized = 'view',
    schema = 'slack_deel',
    tags = ['hourly']
  )
}}

with final as (
    select

        -- IDs
        id as slack_cs_channel_id,
        creator as slack_cs_channel_creator_id,
        "purpose/creator" as slack_cs_channel_purpose_creator_id,
        "topic/creator" as slack_cs_channel_topic_creator_id,

        -- Strings
        name as slack_cs_channel_name,
        name_normalized as slack_cs_channel_name_normalized,
        locale as slack_cs_channel_locale,
        "purpose/value" as slack_cs_channel_purpose_value,
        "topic/value" as slack_cs_channel_topic_value,
        last_read as slack_cs_channel_last_read,

        -- Numerics
        unlinked as slack_cs_channel_unlinked,
        num_members as slack_cs_channel_num_members,

        -- Timestamps
        to_timestamp(flow_published_at) as slack_cs_channel_published_at,
        to_timestamp(created) as slack_cs_channel_created_at,
        to_timestamp("topic/last_set") as slack_cs_channel_topic_last_set_at,
        to_timestamp("purpose/last_set") as slack_cs_channel_purpose_last_set_at,

        -- Booleans
        is_pending_ext_shared as slack_cs_channel_is_pending_ext_shared,
        is_member as slack_cs_channel_is_member,
        is_shared as slack_cs_channel_is_shared,
        is_channel as slack_cs_channel_is_channel,
        is_org_shared as slack_cs_channel_is_org_shared,
        is_private as slack_cs_channel_is_private,
        is_im as slack_cs_channel_is_im,
        is_general as slack_cs_channel_is_general,
        is_read_only as slack_cs_channel_is_read_only,
        is_ext_shared as slack_cs_channel_is_ext_shared,
        is_mpim as slack_cs_channel_is_mpim,
        is_group as slack_cs_channel_is_group,
        is_archived as slack_cs_channel_is_archived,

        -- JSON / Variants
        pending_shared as slack_cs_channel_pending_shared,
        previous_names as slack_cs_channel_previous_names,
        flow_document as slack_cs_channel_flow_document

    from
        {{ source('slack_deel_external_stream', 'channels') }}
)

select *
from final
