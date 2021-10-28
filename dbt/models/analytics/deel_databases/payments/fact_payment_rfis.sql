{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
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
    -- clean non valid dates
    and rfi_created_at not ilike '%Mon%'
    and rfi_created_at not ilike '%Tue%'
    and rfi_created_at not ilike '%Wed%'
    and rfi_created_at not ilike '%Thu%'
    and rfi_created_at not ilike '%Fri%'
    and rfi_created_at not ilike '%Sat%'
    and rfi_created_at not ilike '%Sun%'