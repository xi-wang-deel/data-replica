-- cih_organizations_profiles.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'client_intelligence_hub',
    tags = ['client_intelligence_hub']
) }}

with final as (
    select
        organization_profile_id,
        organization_id,
        name as profile_name,
        job_title as profile_job_title,
        department as profile_department,
        email as profile_email
    from {{ ref('dim_organization_profiles') }}
    where
        role = 'ORGANIZATION_ADMIN'
        and deleted_at is null
)

select *
from final
order by organization_id
