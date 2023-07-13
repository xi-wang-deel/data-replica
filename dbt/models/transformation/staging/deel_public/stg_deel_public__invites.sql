-- stg_deel_public__invites.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as invite_id,
        inviterid as inviter_id,
        inviteeid as invitee_id,
        workstatementid as work_statement_id,

        -- Strings
        message,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        createdat as created_at,
        updatedat as updated_at

        -- Semi-structured data

    from {{ source('deel_public', 'invites') }}
    where _fivetran_deleted = false
)

select *
from final
