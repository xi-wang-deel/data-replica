{% snapshot eor_time_offs_snapshot %}

{{ config(
    tags = ['deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'eor_time_off_id',
    strategy = 'timestamp',
    updated_at = '_fivetran_synced',
  )
}}

select 
    id as eor_time_off_id,
    eor_contract_id,
    start_date,
    end_date,
    status,
    type,
    description,
    days_used_start_year,
    days_used_end_year,
    reason,
    denial_reason,
    is_start_date_half_day,
    is_end_date_half_day,
    requested_at,
    requester,
    reviewed_at,
    reviewer,
    days_used,
    created_at,
    updated_at,
    deleted_at,
    _fivetran_deleted,
    _fivetran_synced,
    current_timestamp() as dbt_snapshot_at
from 
    {{ source('deel_public', 'eor_time_offs') }}

{% endsnapshot %}