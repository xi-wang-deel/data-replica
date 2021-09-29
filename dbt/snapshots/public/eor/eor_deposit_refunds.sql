{% snapshot eor_deposit_refunds_snapshot %}

{{ config(
    tags = ['deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'deposit_refund_id',
    strategy='timestamp',
    updated_at='_fivetran_synced',
  )
}}

select 
    d.id as deposit_refund_id,
    d.eor_contract_id,
    d.deposit_id,
    d.deposit_accrual_id,
    r.hourly_report_id,
    d.refunded_at,
    d.months_accrued,
    d.months_refunded,
    d.amount_refunded,
    d.created_at,
    d.updated_at,
    d.deleted_at,
    d._fivetran_deleted,
    greatest(ifNull(d._fivetran_synced, '1/1/1900'), ifNull(r._fivetran_synced, '1/1/1900')) as _fivetran_synced,
    current_timestamp() as dbt_snapshot_at
from 
    {{ source('postgres_rds_public', 'eor_contract_deposit_refunds') }} d
    left join {{ source('postgres_rds_public', 'eor_contract_deposit_refund_reports') }} r
        on d.id = r.eor_contract_deposit_refund_id
        and r._fivetran_deleted is null

{% endsnapshot %}
