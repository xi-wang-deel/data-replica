-- stg_deel_public__organization_profiles.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        id as organization_profile_id,
        {{ dbt_utils.generate_surrogate_key(['profileid', 'organizationid']) }} as surrogate_key,
        profileid as profile_id,
        organizationid as organization_id,
        job_seniority_id,
        role_id,
        role,
        department,
        job_title,
        createdat as created_at,
        updatedat as updated_at,
        null::timestamp_tz as deleted_at,
        _fivetran_deleted,
        _fivetran_synced
    from {{ source('deel_public', 'organizationprofiles') }}
    where
        _fivetran_deleted = false
        and {{ filter_out_test_profile_id('profileid') }}
        and {{ filter_out_test_org_id('organizationid') }}
)

select *
from final
