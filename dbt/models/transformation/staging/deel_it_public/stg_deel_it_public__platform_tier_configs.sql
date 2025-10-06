-- stg_deel_it_public__platform_tier_configs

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
        organization_id,
        platform_tier,
        manager_only_organization_enabled,
        auto_approval_enabled,
        device_tracked_limit

    from {{ source('deelit_public_stream', 'platform_tier_configs') }}
    -- Estuary ingestion column to remove soft deletes
    where "_meta/op" != 'd'

)

select *
from final
