{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "eor",
    tags = ["hourly", "eor"]
) }}

select
    deposit_refund_id,
    eor_contract_id,
    refund_invoice_id,
    client_method_id,
    amount,
    total,
    is_refunded_off_platform,
    confirmed_at,
    created_at,
    updated_at
from
    {{ active_snapshot('eor_deposit_refunds_snapshot') }}
