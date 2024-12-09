-- zd_keywords.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'data_science',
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
        saved_at

        -- Semi-structured
    from {{ ref('stg_data_science_deel__zd_keywords') }}
)

select *
from final
