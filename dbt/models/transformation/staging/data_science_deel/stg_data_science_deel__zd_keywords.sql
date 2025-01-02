-- stg_data_science_deel__zd_keywords.sql

{{ config(
    materialized = 'view',
    schema = 'data_science_deel',
    tags = ['ds_monthly']
) }}

with final as (
    select
        -- IDs
        ticket_id,

        -- Strings
        problem_statement,
        extract,
        keyword_pair,
        keywords,

        -- Numbers

        -- Booleans

        -- Timestamps
        saved_at::date as saved_at

        -- Semi-structured

    from {{ source('data_science', 'zd_keywords') }}
)

select *
from final
