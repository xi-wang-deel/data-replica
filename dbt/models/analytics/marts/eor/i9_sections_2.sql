-- i9_sections_2.sql

{{ config(
    materialized = 'table',
    unique_key = 'id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'eor',
    tags = ['hourly', 'eor']
) }}

with final as (
    select

        -- IDs
        id,
        contract_id,
        i9_representative_invitation_id,

        -- Strings
        representative_zip,
        employee_last_name,
        employee_middle_name,
        representative_title,
        representative_first_name,
        employee_citizenship,
        representative_city,
        supporting_document_type,
        representative_business_name,
        representative_last_name,
        representative_business_address,
        rejection_reason,
        documents_additional_info,
        representative_state,
        employee_first_name,
        status,

        -- Numerics
        -- Dates
        -- Timestamps
        rejected_at,
        created_at,
        updated_at,
        approved_at


    from
        {{ ref('stg_deel_public__i9_sections_2') }}
)

select *
from final
