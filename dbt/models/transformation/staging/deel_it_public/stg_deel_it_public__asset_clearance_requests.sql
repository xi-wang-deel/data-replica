-- stg_deel_it_public__asset_clearance_requests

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
        data,
        item_id,
        author_id,
        'CLR-' || upper(left(id, 8)) as public_id,
        created_at,
        created_by,
        updated_at,
        updated_by,
        organization_id
    from {{ source('deelit_public_stream', 'asset_clearance_requests') }}

)

select *
from final
