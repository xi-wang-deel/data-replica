{% snapshot screenings_snapshot %}

{{ config(
    tags = ['daily', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'screening_id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false
  )
}}

select
    id as screening_id,
    updatedbyuserid as updated_by_user_id,
    entityid as entity_id,
    entitytype as entity_type,
    status,
    type,
    parameters,
    response,
    ismanual as is_manual_update,
    screeningat as screening_at,
    expiredat as expired_at,
    createdat as created_at,
    updatedat as updated_at,
    deletedat as deleted_at,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_public', 'screenings') }}

{% endsnapshot %}
