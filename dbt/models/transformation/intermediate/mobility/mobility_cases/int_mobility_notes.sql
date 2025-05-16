-- int_mobility_notes

{{
  config(
    materialized = 'table',
    schema = 'mobility',
    unique_key = 'note_id',
    tags = ['hourly', 'mobility']
  )
}}

with final as (
    select
        note_id,
        process_id,
        external_profile_id,
        message,
        note_type,
        created_at,
        updated_at
    from {{ ref('stg_deel_mobility__notes') }}

    union distinct

    select
        activity_event_id,
        process_id,
        external_profile_id,
        message,
        note_type,
        created_at,
        updated_at
    from {{ ref('stg_deel_mobility__activity_events') }}
    where type = 'CM_NOTE'

    union distinct

    select
        activity_event_id,
        process_id,
        external_profile_id,
        message,
        note_type,
        created_at,
        updated_at
    from {{ ref('stg_deel_mobility__activity_events') }}
    where
        action = 'UPDATED'
        and
        resource = 'NOTE'
)

select *
from final
