{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    tags = ["hourly", "product", "tags"]
) }}

select
    bc.background_check_id,
    fc.contract_id,
    fc.created_at as contract_created_at,
    bc.contract_oid,
    bc.applicant_id,
    bc.background_check_account_id,
    bc.organization_id,
    bc.status,
    bc.application_url,
    bc.created_at,
    bc.updated_at
from  {{ active_snapshot('background_checks_snapshot') }} bc
left join {{ ref('fact_contracts') }} fc on fc.contract_oid = bc.contract_oid