{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "eor",
    tags = ["hourly", "eor"]
) }}

select
    {{ dbt_utils.surrogate_key(['eor_contract_id', 'is_delivered', 'contract_requirement_id']) }} as unique_key,
    eor_contract_id,
    employee_profile_id,
    contract_requirement_id,
    title,
    country,
    legal_status,
    description,
    type,
    is_optional,
    deel_fillable,
    template,
    state,
    is_required_for_payroll,
    is_required_in_30_days,
    is_obsolete,
    exclude_for_global_payroll,
    pages,
    file_name,
    file_created_at,
    file_updated_at,
    file_rejection_reason,
    file_approved_at,
    file_status,
    file_document_type,
    file_id,
    is_delivered,
    is_submitted_on_platform
from
    {{ ref('base_eor_compliance_documents') }}