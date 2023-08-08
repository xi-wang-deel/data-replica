-- stg_deel_public__entity_tags.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        id,
        updated_at,
        profile_id,
        contract_id,
        organization_id,
        creator_id,
        tag_id,
        created_at,
        cast(null as timestamptz) as deleted_at,
        _fivetran_deleted,
        _fivetran_synced
    from {{ source('deel_public', 'entity_tags') }}
    where _fivetran_deleted = false
)

select *
from final
