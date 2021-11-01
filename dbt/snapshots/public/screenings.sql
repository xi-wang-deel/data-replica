{% snapshot screenings_snapshot %}

{{ config(
    tags = ['deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'screening_id',
    strategy='timestamp',
    updated_at='_fivetran_synced',
  )
}}

select
    id as screening_id,
    UpdatedByUserId as updated_by_user_id,
    entityId as entity_id,
    entityType as entity_type,
    status,
    type,
    parameters,
    response,
    isManual as is_manual_update,
    screeningAt as screening_at,
    expiredAt as expired_at,
    createdAt as created_at,
    updatedAt as updated_at,
    deletedAt as deleted_at,
    _fivetran_deleted,
    _fivetran_synced,
    current_timestamp() as dbt_snapshot_at
from 
    {{ source('postgres_rds_public', 'screenings') }}

{% endsnapshot %}