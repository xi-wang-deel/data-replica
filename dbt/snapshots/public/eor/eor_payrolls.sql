{% snapshot eor_payrolls_snapshot %}

{{ config(
    tags = ['deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'payroll_id',
    strategy='timestamp',
    updated_at='_fivetran_synced',
  )
}}

select 
    id as payroll_id,
    EORContractId as eor_contract_id,
    PaymentCycleId as payment_cycle_id,
    status,
    "START" as "start",
    lock,
    end,
    netPayment as net_payment,
    modifierUserId as amendment_user_id,
    amended as is_amended,
    createdAt as created_at,
    updatedAt as updated_at,
    deletedAt as deleted_at,
    _fivetran_deleted,
    _fivetran_synced,
    current_timestamp() as dbt_snapshot_at
    
from 
    {{ source('postgres_rds_public', 'payrolls') }}

{% endsnapshot %}