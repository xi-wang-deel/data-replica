-- stg_deel_admin__profile_notes.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_admin',
    tags = ['hourly'],
  )
}}

with final as (
    select
        --primary key
        id as profile_note_id,

        --ids
        profileid as profile_id,
        eorcontractid as eor_contract_id,
        "values"[0]['reporterId'] as reporter_id,
        reporter_id as backend_reporter_id,

        --strings
        "values"[0]['reporterEmail']::string as reporter_email,
        "values"[0]['text']::string as note_text,

        --booleans
        can_delete,
        can_update,

        --timestamps
        createdat::timestamp_tz as created_at,
        updatedat::timestamp_tz as updated_at,
        _record_merged_at::timestamp_tz as fivetran_sync_timestamp,

        --semi structured data
        "values" as profile_note_values

    from
        {{ source('deel_admin_stream', 'profilenotes') }}
    where
        "_meta/op" != 'd'
)

select *
from final
