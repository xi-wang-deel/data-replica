-- fact_deel_ai_wiki_sop_gaps_alerts

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'data_science',
    tags = ['ds_daily']
) }}

with final as (
    select
        -- Primary Key
        pk,

        -- IDs
        conversation_id,
        user_slack_id,
        manager_slack_id,

        -- Strings
        user_department,
        questions,
        country,
        link,
        user_name,
        required_sop_name,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        saved_at

        -- Semi-structured data

        -- Other

    from {{ ref('stg_data_science_deel__deel_ai_sop_gaps_alerts') }}
)

select *
from final
