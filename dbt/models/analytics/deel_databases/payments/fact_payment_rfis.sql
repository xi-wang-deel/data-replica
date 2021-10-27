{{ config(
    schema = 'okrs',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = 'view',
    tags = ['sheets_payments', 'sheets']
) }}

select
    rfi_id,
    psp,
    type,
    link,
    deel_invoice_id,
    deel_withdrawal_id,
    deel_responed,
    psp_last_status,
    rfi_created_at,
    rfi_subject
from
    {{ ref('payment_rfis_snapshot') }}
where
    dbt_valid_to is null