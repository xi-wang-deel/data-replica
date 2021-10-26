{% snapshot eor_deposit_refunds_snapshot %}

{{ config(
    tags = ['deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'deposit_refund_id',
    strategy = 'timestamp',
    updated_at = '_fivetran_synced',
  )
}}

select 
    d.id as deposit_refund_id,
    d.eor_contract_id,
    d.deposit_id,
    d.deposit_accrual_id,
    null as hourly_report_id, -- TODO: drop when removed from PG
    d.refunded_at,
    d.months_accrued,
    d.months_refunded,
    d.amount_refunded,
    d.created_at,
    d.updated_at,
    d.deleted_at,
    d._fivetran_deleted,
    d._fivetran_synced,
    current_timestamp() as dbt_snapshot_at
from 
    {{ source('postgres_rds_public', 'eor_contract_deposit_refunds') }} d

{% endsnapshot %}
