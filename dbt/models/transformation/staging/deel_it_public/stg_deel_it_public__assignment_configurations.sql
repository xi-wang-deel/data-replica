-- stg_deel_it_public__assignment_configurations

{{
  config(
    materialized = 'view',
    schema = 'deel_it_public',
    tags = ['bi_daily']
  )
}}

with final as (

    select
        user_name,
        pending_at,
        created_at,
        created_by,
        configured_by_admin_id,
        assignment_id,
        configured_at,
        completed_at,
        updated_at,
        updated_by,
        id,
        checklist_completed,
        status
    from {{ source('deelit_public_stream', 'assignment_configurations') }}
    -- Estuary ingestion column to remove soft deletes
    where "_meta/op" != 'd'
)

select *
from final
