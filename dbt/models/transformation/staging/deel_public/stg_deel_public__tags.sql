-- stg_deel_public__tags.sql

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
        name,
        description,
        created_at,
        cast(null as timestamptz) as deleted_at,
        _fivetran_deleted,
        _fivetran_synced
    from {{ source('deel_public', 'tags') }}
    where _fivetran_deleted = false
)

select *
from final
