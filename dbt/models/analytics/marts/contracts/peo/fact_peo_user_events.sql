-- fact_peo_user_events.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_peo',
    tags = ['hourly'],
  )
}}

with final as (
    select

        -- IDs
        peo_user_event_id,
        public_id,
        deel_contract_id,
        deel_profile_id,
        resource_id,

        -- Strings
        description,
        event_type,
        user_type,

        -- Numerics

        -- Booleans

        -- Dates
        event_date,

        -- Timestamps
        created_at,
        updated_at

    from {{ ref('stg_deel_peo__peo_user_events') }}
)

select *
from final
