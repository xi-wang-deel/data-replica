-- base_contract_requirements.sql

{{ config(
    materialized = "table",
    schema = "base",
    tags = ["hourly"],
    unique_key = "contract_requirement_id",
) }}

-- Description:
-- Base table for pulling fields from the contract requirements snapshot.

select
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
    deleted_at,
    is_obsolete,
    exclude_for_global_payroll,
    pages,
    category
from
    {{ active_snapshot('contract_requirements_snapshot') }}
