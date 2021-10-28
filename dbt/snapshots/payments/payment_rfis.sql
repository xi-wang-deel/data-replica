{% snapshot payment_rfis_snapshot %}

{{ config(
    tags = ['google_sheets_snapshot', 'sheets_payments'],
    target_schema = 'deel_payment',
    unique_key = 'rfi_id',
    strategy = 'check',
    check_cols = ['type', '_fivetran_synced'],
  )
}}
    
select
    _row as rfi_id,
    nullIf(psp, '-') as psp,
    nullIf(type, '-') as type,
    nullIf(link, '-') as link,
    nullIf(deel_invoice_id, '-') as deel_invoice_id,
    nullIf(deel_withdrawal_id, '-') as deel_withdrawal_id,
    nullIf(deel_responed, '-') as deel_responed,
    nullIf(psp_last_status, '-') as psp_last_status,
    nullIf(rfi_created_at, '-') as rfi_created_at,
    nullIf(rfi_subject, '-') as rfi_subject,
    _fivetran_synced,
    current_timestamp() as dbt_snapshot_at
from 
    {{ source('google_sheets', 'payment_rfis') }}

{% endsnapshot %}