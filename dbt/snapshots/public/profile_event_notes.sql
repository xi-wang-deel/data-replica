{% snapshot profile_event_notes_snapshot %}

{{ config(
    tags = ['hourly', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'profile_event_note_id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false
  )
}}

-- this snapshot is disabled

-- Table is empty today 2022-05-10 so won't push downstream to analytics

select 
    id as profile_event_note_id,
    profileeventid as profile_event_id,
    userid as profile_id,  -- table is empty so this is a guess
    text,

    createdat as created_at,
    createdat as updated_at,
    null as deleted_at,

    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_public', 'profileeventnotes') }}

{% endsnapshot %}
