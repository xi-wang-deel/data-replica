-- fact_eor_compliance_documents.sql

{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "eor",
    tags = ["hourly", "eor"]
) }}

select
    {{ dbt_utils.surrogate_key(['b.eor_contract_id', 'b.is_delivered', 'b.contract_requirement_id']) }} as unique_key,
    b.eor_contract_id,
    b.employee_profile_id,
    b.contract_requirement_id,
    b.title,
    b.country,
    b.legal_status,
    b.description,
    b.type,
    b.is_optional,
    b.deel_fillable,
    b.template,
    b.state,
    b.is_required_for_payroll,
    b.is_required_in_30_days,
    b.is_obsolete,
    b.exclude_for_global_payroll,
    b.pages,
    b.file_name,
    b.file_created_at,
    b.file_updated_at,
    b.file_rejection_reason,
    i.count_file_rejections,
    i.file_first_rejected_at,
    i.first_rejection_reason,
    b.file_approved_at,
    b.file_status,
    b.file_document_type,
    b.file_id,
    b.is_delivered,
    coalesce(b.is_submitted_on_platform, i.is_submitted_on_platform) as is_submitted_on_platform,
    i.is_custom_fillable_document,
    i.has_custom_fillable_template
from
    {{ ref('base_eor_compliance_documents') }} as b
    left join {{ ref('int_compliance_documents') }} as i
        on i.contractor_profile_id = b.employee_profile_id
        and i.requirement_id = b.contract_requirement_id
