-- stg_deel_public__new_hris_profile_demographics

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        id as hris_profile_demographics_id,
        hris_profile_id,
        hris_profile_demographic_option_id,
        other_value,
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        _record_merged_at::timestamp_tz as _fivetran_synced
    from {{ source('deel_public_stream', 'new_hris_profile_demographics') }}
    where "_meta/op" != 'd'
)

select *
from final
