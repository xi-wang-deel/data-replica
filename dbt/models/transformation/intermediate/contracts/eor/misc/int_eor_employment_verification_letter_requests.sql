-- int_eor_employment_verification_letter_requests.sql

{{
  config(
    materialized = 'table',
    schema = 'contracts',
    tags = ['hourly']
  )
}}

with final as (

    select

        -- IDs
        req.employment_verification_letter_request_id,
        req.eor_contract_id,
        req.jira_ticket_id,
        req.letter_type_id,
        req.zendesk_ticket_id,
        req.parent_evl_request_id,
        req.employee_document_id,

        -- String
        req.jira_ticket_key,
        req.description,
        types.name as custom_letter_type_name,
        types.country as custom_letter_type_country,
        types.key as custom_letter_type_key,
        null as template_document_name,

        -- Booleans
        false as is_downloaded,
        types.custom_employment_verification_letter_type_id is not null as is_custom,
        req.include_qr_code,

        -- Timestamps
        req.created_at,

        -- Semi-Structured Data
        req.requested_fields,
        req.supporting_files

    from
        {{ ref('stg_deel_eor_experience__employment_verification_letter_requests') }} as req
        left join {{ ref('stg_deel_eor_experience__custom_employment_verification_letter_types') }} as types
            on req.letter_type_id = types.custom_employment_verification_letter_type_id

    union all

    select

        -- IDs
        downloaded_employee_document_id as employment_verification_letter_request_id,
        eor_contract_id,
        null as jira_ticket_id,
        null as letter_type_id,
        null as zendesk_ticket_id,
        null as parent_evl_request_id,
        null as employee_document_id,

        -- String
        null as jira_ticket_key,
        null as description,
        null as custom_letter_type_name,
        null as custom_letter_type_country,
        null as custom_letter_type_key,
        document_name as template_document_name,

        -- Booleans
        true as is_downloaded,
        false as is_custom,
        null as include_qr_code,

        -- Timestamps
        downloaded_at as created_at,

        -- Semi-Structured Data
        null as requested_fields,
        null as supporting_files

    from
        {{ ref('stg_deel_eor_experience__downloaded_employee_documents') }}

)

select *
from final
