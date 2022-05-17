{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "eor",
    tags = ["hourly", "eor"]
) }}

select
    eor_contract_id,
    employee_profile_id,
    contract_requirement_id,
    title,
    country,
    legal_status,
    description,
    type,
    is_optional,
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
    is_delivered
from
    {{ ref('base_eor_compliance_documents') }}