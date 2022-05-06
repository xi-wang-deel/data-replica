{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "eor",
    tags = ["hourly", "eor"]
) }}

select 
    payroll_id,
    hourly_report_id
from
    {{ active_snapshot('eor_payroll_hourly_report_snapshot') }}
