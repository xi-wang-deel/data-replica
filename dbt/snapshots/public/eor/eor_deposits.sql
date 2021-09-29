{% snapshot eor_deposits_snapshot %} -- should this be eor?

{{ config(
    tags = ['deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'deposit_id',
    strategy='timestamp',
    updated_at='_fivetran_synced',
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
    _fivetran_synced,
    current_timestamp() as dbt_snapshot_at
from 
    {{ source('postgres_rds_public', 'deposits') }} 

{% endsnapshot %}
