-- stg_data_science_deel__deel_ai_sop_gaps_alerts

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
        {{ dbt_utils.generate_surrogate_key(['conversation_id', 'created_at']) }} as pk,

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
        sop_required as required_sop_name,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at::timestamp as created_at,
        saved_at::timestamp as saved_at

        -- Semi-structured data

        -- Other

    from {{ source('data_science', 'deel_ai_sop_gaps_alerts') }}
)

select distinct * --hotfix to remove duplicates from source data until is solved from origin
from final
