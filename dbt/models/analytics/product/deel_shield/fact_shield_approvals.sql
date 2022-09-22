{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    tags = ["hourly", "product", "tags"]
) }}

select
    shield_approval_id,
    contract_id,
    type,
    is_active,
    contract_name,
    job_title,
    contract_scope,
    additional_documents,
    seniority_level,
    special_clauses,
    notice_period,
    created_at,
    updated_at,
    null as deleted_at,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ active_snapshot('shield_approvals_snapshot') }}