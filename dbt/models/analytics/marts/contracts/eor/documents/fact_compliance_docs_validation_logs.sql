-- fact_compliance_docs_validation_logs.sql

{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "eor",
    tags = ["hourly", "eor"]
) }}

with doc_validation_logs as (
    select *
    from {{ ref('stg_deel_public__compliance_docs_validation_logs') }}
),

final as (
    select
        --IDs
        compliance_doc_validation_id,
        contract_id,
        public_id,
        contract_requirement_id,

        --Strings
        document_type,
        ai_service,
        firstwork_rejection_reason,

        --Booleans
        is_validation_passed,
        is_submitted_with_failure,
        is_rejected_for_wrong_document,
        is_rejected_for_poor_quality,
        is_rejected_for_document_expired,
        is_rejected_for_inaccurate_data,
        has_valid_date_of_birth,
        has_valid_first_name,
        has_valid_last_name,
        has_valid_nationality,

        -- Timestamps
        validation_expires_at,
        validation_created_at,
        validation_updated_at

    from
        doc_validation_logs
)

select *
from final
