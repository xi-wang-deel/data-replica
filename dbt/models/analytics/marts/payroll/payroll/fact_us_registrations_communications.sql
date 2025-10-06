-- fact_us_registrations_communications.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = 'middesk_communication_id',
    schema = 'payroll',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        middesk_communication_id,
        middesk_communication_oid,
        organization_id,
        middesk_registration_oid,

        -- Strings
        state,
        agency,
        communication_type,
        document_url,
        subject,

        --Booleans

        -- Timestamps
        created_at,
        updated_at

        -- Semi-structured data

    from {{ ref('stg_deel_managed_hr__middesk_communications') }}
)

select *
from final
