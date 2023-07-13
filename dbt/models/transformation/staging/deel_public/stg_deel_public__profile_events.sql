-- stg_deel_public__profile_events.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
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
    from {{ source('deel_public', 'profileevents') }}
    where _fivetran_deleted = false
)

select *
from final
