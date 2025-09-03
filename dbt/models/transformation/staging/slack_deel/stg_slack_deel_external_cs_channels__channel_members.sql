-- stg_slack_deel_external_cs_channels__channel_members

{{
  config(
    materialized = 'view',
    schema = 'slack_deel',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- PK
        {{ dbt_utils.generate_surrogate_key(['member_id', 'channel_id']) }} as unique_key,

        -- IDs
        member_id as slack_cs_channel_member_member_id,
        channel_id as slack_cs_channel_member_channel_id,

        -- Strings

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        to_timestamp(flow_published_at) as slack_cs_channel_member_published_at,

        -- JSON
        flow_document as slack_cs_channel_member_flow_document

    from
        {{ source('slack_deel_external_stream', 'channel_members') }}
)

select *
from final
