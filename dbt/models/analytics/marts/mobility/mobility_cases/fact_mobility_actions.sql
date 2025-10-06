-- fact_mobility_actions

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'action_id',
    tags = ['daily', 'mobility']
  )
}}

with final as (
    select
        action_id,
        process_id,
        submitted_by,

        --strings
        user_type,
        action_type,
        name,
        type,

        --boolean
        is_optional,
        has_ai_decision,

        --timestamps
        created_at,
        updated_at,
        due_date,

        --semi-structured
        meta_data

    from {{ ref('stg_deel_mobility__actions') }}
)

select *
from final
