-- fact_cdd2_screenings.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'postgres_rds',
   tags = ['hourly', 'transform']
) }}

with final as (
    select
        screening_id,
        profile_id,
        organization_id,
        legal_entity_id,
        rejected_by_id,
        status,
        is_active,
        full_name,
        linkedin_url,
        client_contractor_relationship,
        website_url,
        operation_type,
        comment,
        created_at,
        updated_at,
        rejected_at
    from
        {{ ref('stg_deel_public__cdd2_screenings') }}
    where is_active = true
)

select *
from final
