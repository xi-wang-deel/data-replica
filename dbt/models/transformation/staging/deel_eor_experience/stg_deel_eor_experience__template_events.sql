-- stg_deel_eor_experience__template_events.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_eor_experience',
    tags = ['hourly']
  )
}}


with final as (
    select
        -- IDs
        id as template_event_id,

        template_id,
        user_id,
        profile_id,

        -- Strings
        type,

        -- Timestamps
        created_at,
        updated_at
        -- Semi-structured data (details field is not useful for now)
    --         details

    from
        {{ source('deel_eor_experience', 'template_events') }}
    where _fivetran_deleted = false

)

select *
from final
