{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "eor",
    tags = ["hourly", "eor"]
) }}

select
    termination_id,
    end_date,
    severance_state,
    legal_fee_amount,
    termination_type,
    pto_state,
    tags,
    final_invoice_type,
    ex_assignee_id,
    severance_amount,
    client_desired_end_date,
    pto_amount,
    eor_contract_id,
    legal_fee_state,
    requester_id,
    status,
    created_at,
    updated_at,
    deleted_at
from
    {{ active_snapshot('eor_terminations_snapshot') }}
