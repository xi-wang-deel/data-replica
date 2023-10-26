-- stg_deel_admin__profile_notes.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_admin',
    tags = ['hourly'],
    persist_docs = {'relation': true, 'columns': true}
  )
}}

with final as (
    select
        --primary key
        id as profile_note_id,

        --ids
        profileid as profile_id,
        eorcontractid as eor_contract_id,
        "VALUES"[0]['reporterId'] as reporter_id,
        reporter_id as backend_reporter_id,

        --strings
        "VALUES"[0]['reporterEmail']::string as reporter_email,
        "VALUES"[0]['text']::string as note_text,

        --booleans
        can_delete,
        can_update,

        --timestamps
        createdat as created_at,
        updatedat as updated_at,
        _fivetran_synced as fivetran_sync_timestamp,

        --semi structured data
        "VALUES" as profile_note_values

    from
        {{ source('deel_admin', 'profilenotes') }}
    where
        _fivetran_deleted = false
)

select *
from final
