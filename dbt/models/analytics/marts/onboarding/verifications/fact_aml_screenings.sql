-- fact_aml_screenings.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'onboarding',
    tags = ['hourly', 'product']
) }}

with final as (
    select
        -- Primary Key
        aml_screening_id,

        -- IDs
        entity_id,
        provider,
        organization_id,

        -- Strings
        pep_screening_status,
        client_reference,
        entity_type,
        adverse_media_screening_status,
        sanctions_screening_status,
        trigger_source,

        -- Numerics

        -- Booleans
        is_referred,
        request_succeed,

        -- Dates

        -- Timestamps
        created_at,
        updated_at
    from {{ ref('stg_deel_compliance__aml_screenings') }}
)

select *
from final
