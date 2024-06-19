-- stg_deel_public__organization_main_pocs.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    unique_key = 'organization_main_poc_id',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as organization_main_poc_id,
        organization_id,
        profile_id
    from {{ source('deel_public', 'organization_main_pocs') }}
    where
        _fivetran_deleted = false
)

select *
from final
