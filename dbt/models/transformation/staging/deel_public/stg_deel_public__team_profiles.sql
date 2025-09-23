-- stg_deel_public__team_profiles.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        {{ dbt_utils.generate_surrogate_key(['profileid', 'teamid']) }} as unique_key,
        profileid as profile_id,
        teamid as team_id,
        role_id,
        role,
        null::boolean as approver,
        null::boolean as has_item_approver,
        null::boolean as has_item_adjuster,
        "_meta/op" = 'd' as _fivetran_deleted,
        _record_merged_at::timestamp_tz as _fivetran_synced
    from {{ source('deel_public_stream', 'teamprofiles') }}
    where
        "_meta/op" != 'd'
        and {{ filter_out_test_profile_id('profileid') }}
)

select *
from final
