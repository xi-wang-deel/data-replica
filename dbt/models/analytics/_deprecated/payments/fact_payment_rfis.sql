-- fact_payment_rfis.sql

{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['sheets_payments', 'sheets'],
    enabled = false
) }}

select
    -- IDs
    _row as rfi_id,
    nullif(deel_invoice_id, '-') as deel_invoice_id,
    nullif(deel_withdrawal_id, '-') as deel_withdrawal_id,

    -- Strings
    nullif(psp, '-') as psp,
    nullif(type, '-') as type,
    nullif(link, '-') as link,
    nullif(deel_responed, '-') as deel_responed,
    nullif(psp_last_status, '-') as psp_last_status,
    nullif(rfi_created_at, '-') as rfi_created_at,
    nullif(rfi_subject, '-') as rfi_subject

    -- Numerics

    -- Booleans

    -- Dates

    -- Timestamps

    -- Semi-structured data
from
    {{ source('google_sheets_inhouse_ingestion', 'payment_rfis') }}
where
    -- clean non valid dates
    rfi_created_at not ilike '%Mon%'
    and rfi_created_at not ilike '%Tue%'
    and rfi_created_at not ilike '%Wed%'
    and rfi_created_at not ilike '%Thu%'
    and rfi_created_at not ilike '%Fri%'
    and rfi_created_at not ilike '%Sat%'
    and rfi_created_at not ilike '%Sun%'
