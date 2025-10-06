-- stg_data_science_deel__zendesk_ticket_summary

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
        issue_summary,
        issue_itemised,

        -- Numerics

        -- Booleans

        -- Timestamps
        saved_at

    from {{ source('data_science', 'zendesk_ticket_summary') }}
)

select *
from final
