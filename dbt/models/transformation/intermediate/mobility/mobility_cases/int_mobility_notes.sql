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

    union all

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
)

select *
from final
qualify row_number() over (partition by note_id order by updated_at desc) = 1
