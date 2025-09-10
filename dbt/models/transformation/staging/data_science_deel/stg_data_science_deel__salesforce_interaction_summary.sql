-- stg_data_science_deel__salesforce_interaction_summary

{{ config(
    materialized = 'view',
    schema = 'data_science_deel',
    tags = ['daily']
) }}


with final as (
    select
        -- IDs
        interaction_key,
        -- Strings
        issue_summary,
        issue_itemised,

        -- Numbers
        -- Booleans
        -- Timestamps
        saved_at

        -- Semi-structured
    from {{ source('data_science', 'salesforce_interaction_summary') }}
)

select *
from final
