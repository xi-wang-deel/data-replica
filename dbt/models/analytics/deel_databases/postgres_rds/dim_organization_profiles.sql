-- dim_organization_profiles.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'postgres_rds',
    tags = ['postgres_rds_dimensions', 'hourly', 'transform']
) }}

with organization_profile as (
    select *
    from {{ ref('stg_deel_public__organization_profiles') }}
),

profile as (
    select *
    from {{ ref('stg_deel_public__profile') }}
),

manager_sequence_number as (
    select distinct
        organization_id,
        profile_id,
        organization_profile_id,
        created_at,
        row_number() over (partition by organization_id order by created_at) as sequence_number_of_manager_per_org
    from organization_profile
    where lower(role) like '%admin%'
),

final as (
    select distinct
        -- IDs
        organization_profile.organization_profile_id,
        organization_profile.profile_id,
        organization_profile.organization_id,
        organization_profile.job_seniority_id,

        -- Strings
        organization_profile.role,
        organization_profile.department,
        organization_profile.job_title,
        profile.name,
        profile.email,

        -- Numerics
        manager_sequence_number.sequence_number_of_manager_per_org,

        -- Timestamps
        organization_profile.created_at,
        organization_profile.updated_at,
        organization_profile.deleted_at

    from
        organization_profile
        left join manager_sequence_number
            on organization_profile.organization_profile_id = manager_sequence_number.organization_profile_id
        left join profile
            on organization_profile.profile_id = profile.profile_id
)

select *
from final
