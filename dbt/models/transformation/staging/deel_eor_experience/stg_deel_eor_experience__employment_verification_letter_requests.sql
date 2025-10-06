-- stg_deel_eor_experience__employment_verification_letter_requests.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_eor_experience',
    tags = ['hourly']
  )
}}


with final as (
    select
        -- IDs
        id as employment_verification_letter_request_id,
        eor_contract_id,
        jira_ticket_id,
        letter_type_id,
        zendesk_ticket_id,
        parent_evl_request_id,
        employee_document_id,

        -- String
        jira_ticket_key,
        description,

        -- Booleans
        include_qr_code,

        -- Timestamps
        created_at::timestamp_tz as created_at,

        -- Semi-Structured Data
        parse_json(requested_fields) as requested_fields,
        parse_json(supporting_files) as supporting_files

    from
        {{ source('deel_eor_experience_stream', 'employment_verification_letter_requests') }}
    where "_meta/op" != 'd'

)

select *
from final
