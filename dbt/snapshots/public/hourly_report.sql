{% snapshot hourly_report_snapshot %}

{{ config(
    tags = ['deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'hourly_report_id',
    strategy='timestamp',
    updated_at='_fivetran_synced',
  )
}}

select
    id as hourly_report_id,
    contract_id,
    invoice_id,
    reporter_id as reporter_profile_id,
    reviewer_profile_id,
    remover_profile_id,
    deposit_id,
    payment_cycle_id,
    recurring_report_id,
    
    "WHEN" as reported_at,
    confirmed as is_confirmed,
    description,
    status,
    
    bonus as bonus_amount,
    amount,    
    total,
    
    filename,
    deel_commission,
    title,
    review_reason,
    reviewed_at,
    type,
    accounting_integrations_data,
    
    created_at,
    delete_reason,
    deleted_at,
    _fivetran_deleted,
    _fivetran_synced,
    current_timestamp() as dbt_snapshot_at
from 
    {{ source('postgres_rds_public', 'hourly_report') }}

{% endsnapshot %}