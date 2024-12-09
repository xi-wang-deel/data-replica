-- zd_rca_groups.sql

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
        group_id,

        -- Strings
        group_name,
        group_summary,

        -- Numbers

        -- Booleans

        -- Dates
        analysed_month,

        -- Timestamps
        saved_at

        -- Semi-structured

    from {{ ref('stg_data_science_deel__zd_rca_groups') }}
)

select *
from final
