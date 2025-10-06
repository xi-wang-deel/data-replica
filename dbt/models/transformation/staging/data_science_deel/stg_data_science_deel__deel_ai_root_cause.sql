-- stg_data_science_deel__deel_ai_root_cause

{{
  config(
    materialized = 'table',
    schema = 'data_science_deel',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key

        -- IDs
        deel_ai_conversation_id,

        -- Strings
        root_cause,
        split_part(root_cause, '__', 1) as zd_root_cause_domain_title,
        split_part(root_cause, '__', 2) as zd_root_cause_issue,


        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        saved_at

        -- Semi-structured data

        -- Other

    from {{ source('data_science', 'deel_ai_root_cause') }}

    qualify row_number() over (partition by deel_ai_conversation_id order by saved_at desc) = 1
)

select *
from final
