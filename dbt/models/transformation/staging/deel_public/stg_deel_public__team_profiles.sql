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
        approver,
        itemapprover as has_item_approver,
        itemadjuster as has_item_adjuster,
        _fivetran_deleted,
        _fivetran_synced
    from {{ source('deel_public', 'teamprofiles') }}
    where
        _fivetran_deleted = false
        and {{ filter_out_test_profile_id('profileid') }}
)

select *
from final
