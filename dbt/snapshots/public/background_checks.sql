{% snapshot background_checks_snapshot %}

{{ config(
    tags = ['hourly', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'background_check_id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

select
    id as background_check_id,
    contract_oid,
    applicant_id,
    background_check_account_id,
    organization_id,
    status,
    application_url,
    created_at,
    updated_at,
    'null' as deleted_at,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_public', 'background_checks') }}

{% endsnapshot %}
