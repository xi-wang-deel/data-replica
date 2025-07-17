-- base_slack_deel__deal_desk_requests_resolution_rating.sql

{{ config(
    materialized = 'table',
    schema = 'ops',
    tags = ['hourly']
) }}

with stg_data as (
    select *
    from {{ ref('stg_google_sheets_deel__slack_deal_desk_requests_resolution_rating') }}
),

final as (
    select
        -- IDs
        slack_deal_desk_requests_resolution_rating_id,
        regexp_substr(slack_channel_message_url, '/p([0-9]+)', 1, 1, 'e', 1) as channel_message_id,

        -- Strings
        agent_name,
        resolution_rating_submitted_by_email,
        slack_channel_message_url,

        -- Numerics
        resolution_rating,
        row_number,

        -- Timestamps
        resolution_rating_submitted_at,
        inserted_at
    from stg_data
    qualify
        row_number()
            over (partition by regexp_substr(slack_channel_message_url, '/p([0-9]+)', 1, 1, 'e', 1) order by resolution_rating_submitted_at asc)
        = 1
)

select *
from final
