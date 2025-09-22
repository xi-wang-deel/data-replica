-- stg_deel_eor_experience__termination_support_thread_messages.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_eor_experience',
    tags = ['hourly']
  )
}}

with final as (
    select

        -- Primary Key
        id as termination_support_thread_message_id,
        consolidation_id,
        outgoing_sync_job_id,
        termination_flow_id,

        -- ID's
        created_by_organization_id,
        created_by_profile_id,

        -- Strings
        content,
        created_by_name,
        created_by_type,

        -- Booleans
        created_by_deel as is_created_by_deel,
        is_synced_to_zendesk,

        -- Timestamps
        seen_at::timestamp_tz as seen_at,
        sent_at::timestamp_tz as sent_at,
        sent_to_integration_at::timestamp_tz as sent_to_integration_at,
        created_at::timestamp_tz as created_at,
        deleted_at::timestamp_tz as deleted_at,
        updated_at::timestamp_tz as updated_at

    from {{ source('deel_eor_experience_stream', 'termination_support_thread_messages') }}
    where "_meta/op" != 'd'
)

select *
from final
