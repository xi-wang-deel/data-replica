-- stg_deel_public__hris_profile_nationalities.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        id as hris_profile_nationality_id,
        hris_profile_id,
        code,
        created_at::timestamp_tz as created_at,
        _record_merged_at::timestamp_tz as _fivetran_synced
    from {{ source('deel_public_stream', 'hris_profile_nationalities') }}
    where "_meta/op" != 'd'
)

select *
from final
