-- stg_slack_deel__channel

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
        ch.id as slack_channel_id,

        -- Strings
        ch.creator as channel_creator,
        ch.name as channel_name,
        ch.name_normalized as channel_name_normalized,
        ch.topic_value,
        ch.topic_creator,
        ch.purpose_value,
        ch.purpose_creator,

        -- Numerics


        -- Booleans
        ch.is_ext_shared as is_externally_shared,
        ch.is_archived,
        ch.is_private,
        ch.is_group,
        ch.is_shared,
        ch.is_pending_ext_shared as is_pending_externally_shared,
        ch.is_mpim,
        ch.is_org_shared,
        ch.is_channel,
        ch.is_im,
        iff(ch.is_moved = 0, false, true) as is_moved,
        iff(ch.unlinked = 0, false, true) as is_unlinked,

        -- Dates

        -- Timestamps
        to_timestamp(ch.created) as created_at,
        to_timestamp(ch.topic_last_set) as topic_last_set_at,
        to_timestamp(ch.purpose_last_set) as purpose_last_set_at,
        ch._fivetran_synced
    -- ch._fivetran_deleted not working as expected, using archived instead

    -- JSON

    from
        {{ source('slack', 'channel') }} as ch
    where ch.is_archived = false
)

select *
from final
