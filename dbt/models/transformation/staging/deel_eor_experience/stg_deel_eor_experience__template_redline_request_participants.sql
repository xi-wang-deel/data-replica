-- stg_deel_eor_experience__template_redline_request_participants.sql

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
        id as template_redline_request_participant_id,
        template_redline_request_id,

        -- Strings
        email as requestor_email,
        name as requestor_full_name,
        title as requestor_title,

        -- Booleans
        is_creator,

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

    from
        {{ source('deel_eor_experience_stream', 'template_redline_request_participants') }}

    where
        "_meta/op" != 'd'
)

select *
from final
