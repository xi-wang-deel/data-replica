{% snapshot accounting_bills_snapshot %}

{{ config(
    tags = ['accounting_snapshot', 'snapshot'],
    target_schema = 'deel_accounting',
    unique_key = 'accounting_bill_id',
    strategy='timestamp',
    updated_at='_fivetran_synced',
  )
}}

select
    id as accounting_bill_id,
    IntegrationId as accounting_integration_id,
    lower(status) as status,
    invoiceRef as invoice_reference,
    VendorId as vendor_id,
    data,
    createdat as created_at,
    updatedat as updated_at,
    deletedat as deleted_at,
    _fivetran_deleted,
    _fivetran_synced,
    current_timestamp() as dbt_snapshot_at
from
    {{ source('deel_accounting', 'bills') }}

{% endsnapshot %}