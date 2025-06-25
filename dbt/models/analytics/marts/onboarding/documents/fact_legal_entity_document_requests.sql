-- fact_legal_entity_document_requests.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'onboarding',
    unique_key = 'document_request_id',
    tags = ['hourly', 'documents', 'onboarding']
) }}

with final as (
    select
        document_requests.document_request_id,
        document_requests.legal_entity_document_requirement_id, --noqa
        document_requests.organization_id, --noqa
        document_requests.legal_entity_document_submission_id, --noqa
        document_requests.legal_entity_id, --noqa
        document_submissions.reviewed_by_user_id,
        document_submissions.submitted_by_profile_id,

        -- Strings
        document_requests.matched_country, --noqa
        document_requests.time_to_be_submitted,
        document_requests.status, --noqa
        document_requirements.name as legal_entity_document_requirements_name, --noqa
        document_requirements.product_type as legal_entity_document_requirements_product_type,
        document_submissions.submission_reason,
        document_submissions.rejection_reason,
        document_submissions.source as submission_source,
        document_submissions.ai_review_result[0]::varchar as ai_review_result,
        dim_user.email as reviewed_by_user_email,
        dim_profile.email as submitted_by_profile_email,

        -- Booleans
        document_requirements.is_approval_required,
        document_requests.is_submission_required, --noqa

        -- Timestamps
        document_requests.reviewed_at,
        document_requests.submitted_at,
        document_requests.created_at,
        document_requests.updated_at
    from {{ ref('stg_deel_external_data__legal_entity_document_requests') }} as document_requests
        left join {{ ref('stg_deel_public__legal_entity_document_requirements') }} as document_requirements --noqa
            on document_requests.legal_entity_document_requirement_id = document_requirements.legal_entity_document_requirements_id
        left join {{ ref('stg_deel_public__legal_entity_document_submissions') }} as document_submissions
            on document_requests.legal_entity_document_submission_id = document_submissions.legal_entity_document_submissions_id
        left join {{ ref('dim_user') }} as dim_user
            on document_submissions.reviewed_by_user_id = dim_user.user_id
        left join {{ ref('dim_profile') }} as dim_profile
            on document_submissions.submitted_by_profile_id = dim_profile.profile_id

)

select * from final
