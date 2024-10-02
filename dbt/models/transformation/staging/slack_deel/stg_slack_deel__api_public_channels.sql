-- stg_slack_deel__api_public_channels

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
        channel_id as slack_channel_id,

        -- IDs

        -- Strings
        name as channel_name,
        topic as topic_value,
        description as channel_description,

        -- Numerics


        -- Booleans

        -- Dates
        "DATE" as channel_updated_date,


        -- Timestamps
        to_timestamp(_ingested_at) as api_ingested_at

        -- JSON

    from
        {{ source('slack_api', 'analytics_public_channels_metadata') }}

)

select *
from final
