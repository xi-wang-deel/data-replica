-- fact_payment_rfis.sql

{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['sheets_payments', 'sheets']
) }}

select
    _row as rfi_id,
    nullif(psp, '-') as psp,
    nullif(type, '-') as type,
    nullif(link, '-') as link,
    nullif(deel_invoice_id, '-') as deel_invoice_id,
    nullif(deel_withdrawal_id, '-') as deel_withdrawal_id,
    nullif(deel_responed, '-') as deel_responed,
    nullif(psp_last_status, '-') as psp_last_status,
    nullif(rfi_created_at, '-') as rfi_created_at,
    nullif(rfi_subject, '-') as rfi_subject
from
    {{ source('google_sheets', 'payment_rfis') }}
where
    -- clean non valid dates
    rfi_created_at not ilike '%Mon%'
    and rfi_created_at not ilike '%Tue%'
    and rfi_created_at not ilike '%Wed%'
    and rfi_created_at not ilike '%Thu%'
    and rfi_created_at not ilike '%Fri%'
    and rfi_created_at not ilike '%Sat%'
    and rfi_created_at not ilike '%Sun%'
