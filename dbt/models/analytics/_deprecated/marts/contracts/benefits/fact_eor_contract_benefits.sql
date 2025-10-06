-- fact_eor_contract_benefits.sql

{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "eor",
    tags = ["hourly", "eor"],
    enabled = False
) }}

select
    eor_contract_benefit_id,
    eor_contract_id,
    status,
    client_contribution_total,
    final_employee_contribution,
    registration_number,
    client_selected_provider_id,
    client_selected_plan_id,
    employee_selected_provider_id,
    employee_selected_plan_id,
    offered_by_client,
    offered_at,
    number_of_dependents,
    client_contribution_type,
    client_selection_monthly_cost,
    employee_selection_monthly_cost,
    final_client_contribution,
    cover_all,
    cover_dependents,

    last_ingest_at,
    ended_at,
    created_at,
    updated_at
from
    {{ ref('stg_deel_public__eor_contract_benefits') }}
