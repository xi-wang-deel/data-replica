-- stg_deel_dos__change_requests.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_dos',
    unique_key = 'change_request_id',
    tags = ['daily']
  )
}}

with final as (
    select
        -- IDs
        id as change_request_id,
        reason_id,
        main_object_id,

        -- Strings
        initiator as change_request_initiator,
        type as change_request_type,
        main_object_type,
        status as change_request_status,
        null::varchar as change_request_reason,

        -- Timestamps
        effective_time::timestamp_tz as effective_time,
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        _record_merged_at::timestamp_tz as _fivetran_synced

    from {{ source('deel_dos_stream', 'change_requests') }}
    where
        "_meta/op" != 'd'
)

select *
from final
