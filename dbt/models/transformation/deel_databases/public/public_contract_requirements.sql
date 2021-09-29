{{config(
    materialized = "view",
    schema = "public",
    tags = ["postgres_rds"]
)}}

select 
    contract_requirement_id,
    country,
    state,
    type,
    title,
    description,
    legal_status,
    template,
    is_optional,
    is_required_for_payroll,
    is_required_in_30_days
from 
    {{ ref('contract_requirements_snapshot') }} 
where
    {{ active_snapshot('contract_requirements_snapshot') }} 
