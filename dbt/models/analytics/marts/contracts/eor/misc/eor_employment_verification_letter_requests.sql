-- eor_employment_verification_letter_requests.sql

{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "eor",
    tags = ['hourly', 'eor']
) }}

with final as (

    select

        -- IDs
        employment_verification_letter_request_id,
        eor_contract_id,
        jira_ticket_id,
        letter_type_id,
        zendesk_ticket_id,
        parent_evl_request_id,
        employee_document_id,

        -- String
        jira_ticket_key,
        description,
        custom_letter_type_name,
        custom_letter_type_country,
        custom_letter_type_key,
        template_document_name,

        -- Booleans
        is_custom,
        include_qr_code,
        is_downloaded,

        -- Timestamps
        created_at,

        -- Semi-Structured Data
        requested_fields,
        supporting_files

    from {{ ref('int_eor_employment_verification_letter_requests') }}
)

select *
from final
