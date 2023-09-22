{% snapshot profile_events_snapshot %}

{{ config(
    tags = ['hourly', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'profile_event_id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false,
  )
}}

-- this snapshot is disabled

select 
    id as profile_event_id,
    profileid as profile_id,
    actorid as actor_id,
    actortype as actor_type,
    type,
    payload,

    createdat as created_at,
    updatedat as updated_at,
    null as deleted_at,

    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_public', 'profileevents') }}

{% endsnapshot %}
