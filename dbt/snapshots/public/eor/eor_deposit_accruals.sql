{% snapshot eor_deposit_accruals_snapshot %}

{{ config(
    tags = ['deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'deposit_accrual_id',
    strategy='timestamp',
    updated_at='_fivetran_synced',
  )
}}

select 
    id as deposit_accrual_id,
    eorcontractid as eor_contract_id,
    totalmonths as total_months,
    monthsleft as months_left,
    status,
    total,
    createdat as created_at,
    updatedat as updated_at,
    _fivetran_deleted,
    _fivetran_synced,
    current_timestamp() as dbt_snapshot_at
from 
    {{ source('postgres_rds_public', 'depositaccruals') }} 

{% endsnapshot %}
