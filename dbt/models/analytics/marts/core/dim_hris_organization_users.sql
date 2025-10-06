-- dim_hris_organization_users.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'core',
    tags = ['daily', 'product']
) }}

with final as (
    select
        -- Primary Key
        hris_organization_user_id,

        -- IDs
        last_user_id,
        hris_profile_id,
        organization_id,
        last_hris_profile_id,
        user_id,
        last_profile_id,
        profile_id,

        -- Strings
        type,

        -- Timestamps
        updated_at,
        created_at,
        deactivated_at
    from {{ ref('stg_deel_public__hris_organization_users') }}
)

select *
from final
