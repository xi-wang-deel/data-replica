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
        updated_at::timestamp_tz as updated_at,
        name,
        description,
        created_at::timestamp_tz as created_at,
        cast(null as timestamptz) as deleted_at,
        "_meta/op" = 'd' as _fivetran_deleted,
        _record_merged_at::timestamp_tz as _fivetran_synced
    from {{ source('deel_public_stream', 'tags') }}
    where "_meta/op" != 'd'
)

select *
from final
