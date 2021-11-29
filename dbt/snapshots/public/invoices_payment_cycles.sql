{% snapshot invoices_payment_cycles_snapshot %}

{{ config(
    tags = ['deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = "invoice_id || ' - ' || payment_cycle_id",
    strategy='timestamp',
    updated_at='_fivetran_synced',
  )
}}

select 
    invoiceid as invoice_id,
    paymentcycleid as payment_cycle_id,

    _fivetran_deleted,
    _fivetran_synced,
    current_timestamp() as dbt_snapshot_at
from 
    {{ source('deel_public', 'invoicepaymentcycles') }}

{% endsnapshot %}