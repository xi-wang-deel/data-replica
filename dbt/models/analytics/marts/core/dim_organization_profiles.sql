-- dim_organization_profiles

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'postgres_rds',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        organization_profile_id,
        profile_id,
        organization_id,
        job_seniority_id,

        -- Strings
        role,
        department,
        job_title,
        name,
        email,

        -- Numerics
        sequence_number_of_manager_per_org,

        -- Timestamps
        created_at,
        updated_at,
        deleted_at
    from {{ ref('int_organization_profiles') }}
)

select *
from final
