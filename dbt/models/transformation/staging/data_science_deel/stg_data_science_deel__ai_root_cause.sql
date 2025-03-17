-- stg_data_science_deel__ai_root_cause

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
        ticket_id,

        -- Strings
        root_cause as ai_root_cause,

        -- Numerics

        -- Booleans

        -- Timestamps
        saved_at::timestamp as ai_root_cause_created_at

    from {{ source('data_science', 'agent_root_cause') }}
)

select *
from final
