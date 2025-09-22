-- stg_data_science_deel__gainsight_interaction_summary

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
        issue_summary,
        issue_itemised,

        -- Numerics

        -- Booleans

        -- Timestamps
        saved_at

    from {{ source('data_science', 'gainsight_interaction_summary') }}
)

select *
from final
