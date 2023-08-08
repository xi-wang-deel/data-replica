{% snapshot accounting_bills_snapshot %}

{{ config(
    tags = ['hourly', 'accounting_snapshot', 'snapshot'],
    target_schema = 'deel_accounting',
    unique_key = 'accounting_bill_id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false
  )
}}

-- this snapshot is disabled

select
    id as accounting_bill_id,
    integrationid as accounting_integration_id,
    lower(status) as status,
    invoiceref as invoice_reference,
    vendorid as vendor_id,
    data,
    createdat as created_at,
    updatedat as updated_at,
    deletedat as deleted_at,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_accounting', 'bills') }}

{% endsnapshot %}
