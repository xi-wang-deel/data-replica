{% snapshot wework_access_snapshot %}

{{ config(
    tags = ['hourly', 'wework_access_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false
  )
}}

-- this snapshot is disabled

select
    id,
    status,
    jira_ticket_id,
    jira_ticket_key,
    jira_ticket_type,
    contract_id,
    created_at::timestamp_tz as created_at,
    updated_at::timestamp_tz as updated_at,
    cast(null as timestamptz) as deleted_at,
    cancelled_at::timestamp_tz as cancelled_at,
    activated_at::timestamp_tz as activated_at,
    "_meta/op" = 'd' as _fivetran_deleted,
    _record_merged_at::timestamp_tz as _fivetran_synced
from
    {{ source('deel_public_stream', 'wework_accesses') }}


{% endsnapshot %}
