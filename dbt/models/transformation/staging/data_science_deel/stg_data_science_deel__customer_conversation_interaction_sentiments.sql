-- stg_data_science_deel__customer_conversation_interaction_sentiments

{{
  config(
    materialized = 'view',
    schema = 'data_science_deel',
    tags = ['daily']
  )
}}

with final as (
    select
        -- IDs
        interaction_key,

        -- Strings
        channel,

        -- Numerics
        frustration,
        gratitude,
        urgency,
        confusion,
        satisfaction,
        total_sentiment_score,

        -- Booleans
        -- Dates

        -- Timestamps
        saved_at

        -- Semi-structured data

    from {{ source('data_science', 'customer_conversation_interaction_sentiments') }}
)

select *
from final
qualify row_number() over (partition by interaction_key order by saved_at desc) = 1 -- temp hotifx
