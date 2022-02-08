{% snapshot payment_rfis_snapshot %}

{{ config(
    tags = ['google_sheets_snapshot', 'sheets_payments'],
    target_schema = 'deel_payment',
    unique_key = 'rfi_id',
    strategy = 'check',
    check_cols = 'all',
  )
}}
    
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
    nullif(rfi_subject, '-') as rfi_subject,
    _fivetran_synced
from
    {{ source('google_sheets', 'payment_rfis') }}

{% endsnapshot %}