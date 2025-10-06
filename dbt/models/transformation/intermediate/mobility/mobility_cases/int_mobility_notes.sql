-- int_mobility_notes

{{
  config(
    materialized = 'table',
    schema = 'mobility',
    unique_key = 'note_id',
    tags = ['hourly', 'mobility']
  )
}}

with source as (
    select
        note_id,
        process_id,
        external_profile_id,
        message,
        note_type,
        created_at,
        updated_at
    from {{ ref('stg_deel_mobility__notes') }}
    where process_id is not null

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
        action in ('NOTE_ADDED', 'NOTE_UPDATED')
        and process_id is not null
),

final as (
    select distinct
        note_id,
        process_id,
        external_profile_id,
        message,
        note_type,
        created_at,
        max(updated_at) as updated_at
    from source
    group by all
)

select *
from final
