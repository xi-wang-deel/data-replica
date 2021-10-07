{% snapshot payment_cycle_snapshot %}

{{ config(
    tags = ['deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'payment_cycle_id',
    strategy='timestamp',
    updated_at='_fivetran_synced',
  )
}}

select
    id as payment_cycle_id,
    contract_id,

    is_reminder_sent,
    status,
    disable_withholding_tax,
    completed_by_amendment,

    "START" as start_at,
    end as end_at,
    due as due_at,
    invoice_issue_date as issue_at,

    created_at,

    _fivetran_deleted,
    _fivetran_synced,
     current_timestamp() as dbt_snapshot_at
from {{ source('postgres_rds_public', 'payment_cycle') }}

{% endsnapshot %}