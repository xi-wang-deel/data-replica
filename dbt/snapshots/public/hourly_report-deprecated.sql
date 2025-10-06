{% snapshot hourly_report_snapshot %}

{{ config(
    tags = ['hourly', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'hourly_report_id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false
  )
}}

-- this snapshot is disabled

select
    id as hourly_report_id,
    contract_id,
    invoice_id,
    shield_source_invoice_id,
    shield_source_contract_id,
    reporter_id as reporter_profile_id,
    reviewer_profile_id,
    remover_profile_id,
    deposit_id,
    payment_cycle_id,
    recurring_report_id,
    service_report_id,
    
    "WHEN" as reported_at,
    confirmed as is_confirmed,
    description,
    status,
    
    bonus as bonus_amount,
    amount,    
    total,
    revenue,
    currency,
    
    filename,
    deel_commission,
    title,
    review_reason,
    reviewed_at,
    type,
    accounting_integrations_data,
    invoice_report_category_id,
    
    created_at,
    delete_reason,
    deleted_at,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_public_stream', 'hourly_report') }}

{% endsnapshot %}
