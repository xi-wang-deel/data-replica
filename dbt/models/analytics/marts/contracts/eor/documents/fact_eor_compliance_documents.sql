-- fact_eor_compliance_documents.sql

{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "eor",
    tags = ["hourly", "eor"]
) }}

select
    {{ dbt_utils.generate_surrogate_key(['base_compliance.eor_contract_id', 
        'base_compliance.is_delivered', 'base_compliance.contract_requirement_id']) }} as unique_key,
    base_compliance.eor_contract_id,
    base_compliance.employee_profile_id,
    base_compliance.contract_requirement_id,
    base_compliance.title,
    base_compliance.country,
    base_compliance.legal_status,
    base_compliance.description,
    base_compliance.required_type,
    base_compliance.is_optional,
    base_compliance.deel_fillable,
    base_compliance.template,
    base_compliance.state,
    base_compliance.is_required_for_payroll,
    base_compliance.is_required_in_30_days,
    base_compliance.is_obsolete,
    base_compliance.exclude_for_global_payroll,
    base_compliance.pages,
    base_compliance.file_name,
    base_compliance.file_created_at,
    base_compliance.file_updated_at,
    base_compliance.file_rejection_reason,
    int_compliance.count_file_rejections,
    int_compliance.file_first_rejected_at,
    int_compliance.first_rejection_reason,
    int_compliance.first_rejection_reason_message,
    base_compliance.file_approved_at,
    base_compliance.file_status,
    base_compliance.file_document_type,
    base_compliance.file_id,
    base_compliance.is_delivered,
    base_compliance.ai_override_justification,
    base_compliance.ai_validation_result,
    coalesce(base_compliance.is_submitted_on_platform, int_compliance.is_submitted_on_platform) as is_submitted_on_platform,
    int_compliance.is_custom_fillable_document,
    int_compliance.has_custom_fillable_template
from {{ ref('base_eor_compliance_documents') }} as base_compliance
    left join {{ ref('int_compliance_documents') }} as int_compliance
        on
            int_compliance.contractor_profile_id = base_compliance.employee_profile_id
            and int_compliance.requirement_id = base_compliance.contract_requirement_id
