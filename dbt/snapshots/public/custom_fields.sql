{% snapshot custom_fields_snapshot %}

{{ config(
    tags = ['deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'custom_field_id',
    strategy = 'timestamp',
    updated_at = '_fivetran_synced',
  )
}}

select
    id as custom_field_id,
    teamid as team_id,
    name as name,
    type as type,
    "VALUES" as "values",
    createdat as created_at,
    updatedat as updated_at,
    _fivetran_deleted,
    _fivetran_synced,
    current_timestamp() as dbt_snapshot_at -- do not use for the dbt test!!
from
     {{source('deel_public', 'customfields')}}

{% endsnapshot %}