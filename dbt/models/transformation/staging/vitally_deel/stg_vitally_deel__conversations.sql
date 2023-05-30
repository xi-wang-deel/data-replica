-- stg_vitally_deel__conversations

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
        conversation_id,
        external_id,

        -- Strings
        subject,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at,
        dbt_updated_at

        -- JSON
    from {{ ref('vitally_api_conversations') }}
)

select *
from final
