{% snapshot entity_tags_snapshot %}

{{ config(
    tags = ['hourly', 'entity_tags_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

select
    id,
    updated_at,
    profile_id,
    contract_id,
    organization_id,
    creator_id,
    tag_id,
    created_at,
    cast(null as timestamptz) as deleted_at,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_public', 'entity_tags') }}

{% endsnapshot %}