{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "eor",
    tags = ["hourly", "eor"]
) }}

select
    payslip_id,
    approver_user_id,
    created_at
from
    {{ active_snapshot('eor_payslip_approvals_snapshot') }}
