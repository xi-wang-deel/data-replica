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

        -- Strings
        document_requests.matched_country, --noqa
        document_requests.time_to_be_submitted,
        document_requests.status, --noqa
        document_requirements.name as legal_entity_document_requirements_name, --noqa
        document_requirements.product_type as legal_entity_document_requirements_product_type,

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
)

select * from final
