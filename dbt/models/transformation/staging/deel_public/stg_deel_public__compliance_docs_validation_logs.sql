-- stg_deel_public__compliance_docs_validation_logs.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as compliance_doc_validation_id,
        contract_id,
        public_id,
        contract_requirement_id,

        -- Strings
        s3_key,
        trim(verification_response['document_type'], '"')::string as document_type,
        ai_service,
        iff(ai_service = 'FIRSTWORK', replace(rejection_reasons[0]:rejection_reason::string, 'Failed: '), null) as firstwork_rejection_reason,

        -- Booleans
        submitted_with_failure as is_submitted_with_failure,
        is_validation_passed,
        contains(rejection_reasons, 'WRONG_DOCUMENT') as is_rejected_for_wrong_document,
        contains(rejection_reasons, 'POOR_QUALITY') as is_rejected_for_poor_quality,
        contains(rejection_reasons, 'DOCUMENT_EXPIRED') as is_rejected_for_document_expired,
        contains(rejection_reasons, 'INACCURATE_DATA') as is_rejected_for_inaccurate_data,
        verification_response['details_validation']['date_of_birth']::boolean as has_valid_date_of_birth,
        verification_response['details_validation']['first_name']::boolean as has_valid_first_name,
        verification_response['details_validation']['last_name']::boolean as has_valid_last_name,
        verification_response['details_validation']['nationality']::boolean as has_valid_nationality,

        -- Timestamps
        expires_at::timestamp_tz as validation_expires_at,
        request_start_time::timestamp_tz as request_started_at,
        request_end_time::timestamp_tz as request_ended_at,
        updated_at::timestamp_tz as validation_updated_at,
        created_at::timestamp_tz as validation_created_at,

        -- Semi structured data types
        parse_json(rejection_reasons) as rejection_reasons,
        parse_json(verification_response) as verification_response

    from {{ source('deel_public_stream', 'compliance_docs_validation_logs') }}
    where "_meta/op" != 'd'
)

select *
from final
