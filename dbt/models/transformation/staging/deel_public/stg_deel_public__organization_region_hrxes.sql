-- stg_deel_public__organization_region_hrxes.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        id as organization_assignment_id,
        admin_profile_id,
        organization_id,
        region as assignment_area
    from {{ source('deel_public', 'organization_region_hrxes') }}
    where
        _fivetran_deleted = false
)

select *
from final
