-- stg_vitally_deel__users

{{
  config(
    materialized = 'view',
    schema = 'vitally_deel',
    tags = ['hourly'],
  )
}}

with final as (
    select
        -- IDs
        vitally_user_id,
        profile_id,

        -- Strings
        name,
        email,
        avatar,

        -- Numerics
        nps_last_feedback,
        nps_last_score,

        -- Booleans
        is_unsubscribed_from_conversations,

        -- Dates

        -- Timestamps
        joined_at,
        last_seen_at,
        deactivated_at,
        firstk_nown as first_known_at,
        last_inbound_message_at,
        last_outbound_message_at,
        nps_last_responded_at,
        created_at,
        updated_at,

        -- JSON
        segments,
        accounts,
        traits
    from {{ ref('vitally_api_users') }}
)

select *
from final
