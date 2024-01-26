-- fact_gp_customer_deliverables.sql

{{ config(
    materialized = 'table',
    unique_key = 'unique_key',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        unique_key,
        customer_deliverable_id,
        document_type_id,
        legal_entity_id,

        -- Strings
        country_code,
        region_code,
        document_name,
        document_name_local,
        document_type_label,
        document_description,
        document_type_description,
        cadence,
        delivery_method,
        document_status,

        -- Numerics
        days_after_approval,

        -- Booleans
        -- Dates
        customer_deliverable_created_at,
        entity_document_created_at,
        customer_deliverable_updated_at,
        entity_document_updated_at

    from {{ ref('int_gp_customer_deliverables') }}

)

select *
from final
