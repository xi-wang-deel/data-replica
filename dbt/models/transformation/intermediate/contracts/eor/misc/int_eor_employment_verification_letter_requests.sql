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

        -- Booleans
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
)

select *
from final
