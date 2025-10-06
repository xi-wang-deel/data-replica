-- base_slack_deel__channels

{{
  config(
    materialized = 'view',
    schema = 'ops',
    tags = ['hourly']
  )
}}
--this intermediate layer is used to add the channel metadata from the slack API

with channels_from_api as (
    select *
    from {{ ref('stg_slack_deel__api_public_channels') }}
),

channels as (
    select *
    from {{ ref('stg_slack_deel__channel') }}
),

base_organization as (
    select *
    from {{ ref('base_organization') }}
),

final as (
    select

        -- IDs
        coalesce(cfa.slack_channel_id, ch.slack_channel_id) as slack_channel_id,

        -- strings
        coalesce(ch.channel_name, cfa.channel_name) as channel_name,
        coalesce(ch.topic_value, cfa.topic_value) as channel_topic,
        coalesce(ch.purpose_value, cfa.channel_description) as channel_description,
        bo.slack_node,
        bo.name as organization_name,
        bo.organization_id,

        -- booleans
        coalesce(ch.is_externally_shared, false) as is_externally_shared,
        coalesce(ch.is_org_shared, false) as is_org_shared,
        coalesce(ch.is_private, false) as is_private,
        coalesce(ch.is_archived, false) as is_archived,
        iff(coalesce(ch.channel_name, cfa.channel_name) like 'cs-%-deel' and bo.slack_node is not null, true, false) as is_cs_support_channel,

        -- dates
        ch.created_at as created_at

        -- Timestamps


        -- JSON

    from channels as ch
        full outer join channels_from_api as cfa
            on ch.slack_channel_id = cfa.slack_channel_id
        left join base_organization as bo
            on coalesce(cfa.slack_channel_id, ch.slack_channel_id) = bo.slack_channel_id
)

select *
from final
