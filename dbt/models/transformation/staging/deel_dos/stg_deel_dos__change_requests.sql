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
        reason as change_request_reason,

        -- Timestamps
        effective_time,
        created_at,
        updated_at,
        _fivetran_synced

    from {{ source('deel_dos', 'change_requests') }}
    where
        _fivetran_deleted = false
)

select *
from final
