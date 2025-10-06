-- stg_deel_public__hris_profile_demographic_options

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        id as hris_profile_demographic_option_id,
        name,
        demographic_option_type,
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        _record_merged_at::timestamp_tz as _fivetran_synced
    from {{ source('deel_public_stream', 'hris_profile_demographic_options') }}
    where "_meta/op" != 'd'
)

select *
from final
