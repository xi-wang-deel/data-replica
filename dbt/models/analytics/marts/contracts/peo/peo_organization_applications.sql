-- peo_organization_applications.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'peo',
    tags = ['hourly'],
  )
}}

with final as (

    select
        -- IDs
        peo_organization_application_id,
        organization_id,
        legal_entity_public_id,

        -- Strings
        status,

        -- Booleans
        has_epli_insurance,
        is_new_entity_creation_required,
        is_medical_dental_vision_enabled,
        is_compensation_insurance_enabled,
        is_401_retirement_enabled,

        -- Dates
        peo_start_date,

        -- Timestamps
        created_at,
        updated_at,

        -- Semi-structured data
        services


    from {{ ref('stg_deel_peo__peo_organization_applications') }}

)

select *
from final
