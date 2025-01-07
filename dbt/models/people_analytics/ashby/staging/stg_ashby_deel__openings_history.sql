-- stg_ashby_deel__openings_history.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'ashby_deel',
    tags = ['people','ashby']
  )
}}

with final as (
    select
        -- IDs
        opening_history_id,
        organization_id,
        opening_id,
        state_changed_by_user_id,
        close_reason_id,

        -- Strings
        new_state,

        -- Timestamps
        opening_history_created_at,
        opening_history_updated_at,
        state_changed_at
    from
        {{ source('shares', 'opening_history') }}
)

select *
from final
