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
        created_at,
        updated_at

    from
        {{ source('deel_eor_experience', 'template_redline_request_participants') }}

    where
        _fivetran_deleted = false
)

select *
from final
