-- stg_data_science_deel__deel_ai_tagging_contextual_root_cause_ai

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
        conversation_id,

        -- Strings
        lower(contextual_root_cause) as ai_root_cause_category,
        lower(contextual_subcategory) as ai_root_cause_subcategory,

        -- Numerics
        -- Booleans
        -- Dates

        -- Timestamps
        saved_at

        -- Semi-structured data

    from {{ source('data_science', 'deel_ai_tagging_contextual_root_cause_ai') }}
)

select *
from final
