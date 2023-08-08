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
    created_at,
    updated_at,
    cast(null as timestamptz) as deleted_at,
    cancelled_at,
    activated_at,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_public', 'wework_accesses') }}


{% endsnapshot %}
