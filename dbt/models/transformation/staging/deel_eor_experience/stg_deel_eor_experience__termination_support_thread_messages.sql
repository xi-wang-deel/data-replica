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
        seen_at,
        sent_at,
        sent_to_integration_at,
        created_at,
        deleted_at,
        updated_at

    from {{ source('deel_eor_experience', 'termination_support_thread_messages') }}
    where _fivetran_deleted = false
)

select *
from final
