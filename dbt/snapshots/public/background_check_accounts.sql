{% snapshot background_check_accounts_snapshot %}

{{ config(
    tags = ['hourly', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'background_check_account_id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

select
    id as background_check_account_id,
    reason,
    provider_status,
    organization_id,
    creator_id,
    created_at,
    updated_at,
    'null' as deleted_at,
    status,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_public', 'background_check_accounts') }}

{% endsnapshot %}
