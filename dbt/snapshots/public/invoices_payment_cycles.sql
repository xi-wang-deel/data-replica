{% snapshot invoices_payment_cycles_snapshot %}

{{ config(
    tags = ['daily', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = "invoice_id || ' - ' || payment_cycle_id",
    strategy = 'check',
    check_cols = 'all',
    enabled = false,
  )
}}

-- this snapshot is disabled

select 
    invoiceid as invoice_id,
    paymentcycleid as payment_cycle_id,

    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_public', 'invoicepaymentcycles') }}

{% endsnapshot %}
