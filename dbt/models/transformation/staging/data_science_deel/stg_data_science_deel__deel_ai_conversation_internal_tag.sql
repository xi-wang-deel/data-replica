-- stg_data_science_deel__deel_ai_conversation_internal_tag.sql

{{ config(
    materialized = 'view',
    schema = 'data_science_deel',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        conversation_id,

        -- Strings
        question,

        -- Numbers

        -- Booleans

        -- Timestamps
        saved_at::date as saved_at,

        -- Semi-structured
        tag

    from {{ source('data_science', 'deel_ai_conversation_internal_tag') }}
    --temporarily fix, data science team will addres the duplication
    --https://letsdeel.slack.com/archives/C06BXR86VJ7/p1740073811177559?thread_ts=1740072903.802789&cid=C06BXR86VJ7
    qualify row_number() over (partition by conversation_id order by 1) = 1
)

select *
from final
