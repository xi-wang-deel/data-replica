-- dim_deel_engage_ai_creation.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'engage',
    tags = ['daily', 'engage']
  )
}}

with final as (
    select
        ai_creation_id,

        -- IDs
        ai_creatable_id,
        ai_creatable_engage_id,
        ai_creation_request_id,
        requested_by_hris_organization_user_id,
        follow_up_to_ai_creation_request_id,
        organization_id,
        ai_action_id,

        -- Strings
        ai_creatable_type,
        ai_creatable_request_type,
        status_slug,

        -- Timestamps
        ai_creation_created_at,
        ai_creation_updated_at,
        ai_creation_request_created_at
    from {{ ref('int_deel_engage_ai_creations') }}
)

select * from final
