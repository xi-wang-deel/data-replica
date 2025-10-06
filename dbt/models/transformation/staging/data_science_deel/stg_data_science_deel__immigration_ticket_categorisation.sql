-- stg_data_science_deel__immigration_ticket_categorisation.sql

{{ config(
    materialized = 'view',
    schema = 'data_science_deel',
    tags = ['daily']
) }}


with final as (
    select
        -- IDs
        unique_key,

        -- Strings
        message,
        summary,
        category,
        method_used,

        -- Numbers

        -- Booleans

        -- Timestamps
        saved_at::date as saved_at
        -- Semi-structured

    from {{ source('data_science', 'immigration_ticket_categorisation') }}
)

select *
from final
