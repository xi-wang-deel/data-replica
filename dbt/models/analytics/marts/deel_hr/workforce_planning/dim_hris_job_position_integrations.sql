-- dim_hris_job_position_integrations.sql

{{ config(
    materialized = 'view',
    unique_key = 'hris_job_position_integration_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_hr',
    tags = ['daily']
) }}

with final as (
    select
        -- Primary Key
        hris_job_position_integration_id,

        -- IDs
        hris_job_position_id,
        organization_id,
        ats_integration_id,

        -- Strings
        ats_integration_type,
        hris_job_position_integration_status,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at

        -- Semi-structured data

        -- Other

    from {{ ref('stg_deel_public__hris_job_position_integrations') }}
)

select *
from final
