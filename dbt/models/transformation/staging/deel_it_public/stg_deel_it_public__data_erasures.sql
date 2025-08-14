-- stg_deel_it_public__data_erasures

{{
  config(
    materialized = 'view',
    schema = 'deel_it_public',
    tags = ['bi_daily']
  )
}}

with final as (

    select
        id,
        status,
        item_id,
        created_at,
        created_by,
        deleted_at,
        pending_at,
        updated_at,
        updated_by,
        cancelled_at,
        completed_at,
        assignment_id,
        organization_id,
        cancellation_comment
    from {{ source('deelit_public_stream', 'data_erasures') }}
    -- Estuary ingestion column to remove soft deletes
    where "_meta/op" != 'd'

)

select *
from final
