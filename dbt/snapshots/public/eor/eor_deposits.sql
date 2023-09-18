{% snapshot eor_deposits_snapshot %} -- should this be eor?

{{ config(
    tags = ['bi-daily', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'deposit_id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

select
    id as deposit_id,
    eorcontractid as eor_contract_id,
    invoiceid as invoice_id,
    due as due_date,
    createdat as created_at,
    updatedat as updated_at,
    deletedat as deleted_at,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_public', 'deposits') }} 

{% endsnapshot %}
