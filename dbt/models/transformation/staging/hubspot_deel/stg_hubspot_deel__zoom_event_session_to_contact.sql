-- stg_hubspot_deel__zoom_event_session_to_contact

{{
  config(
    materialized = 'view',
    schema = 'hubspot_deel',
    tags = ['salesforce']
  )
}}

with final as (
    select
        -- IDs
        from_id as zoom_session_id,
        to_id as hubspot_id

    from {{ source('hubspot_deel', 'ze_session_to_contact') }}
    )

select *
from final
