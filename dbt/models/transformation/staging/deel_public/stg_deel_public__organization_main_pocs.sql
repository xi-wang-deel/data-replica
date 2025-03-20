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
        profile_id,
        -- Strings
        poc_type,
        poc_name,
        poc_email,
        poc_region,
        country_code as poc_country_code,
        notes as poc_notes,
        level as poc_level,
        products,
        -- Timestamps
        created_at,
        updated_at
    from {{ source('deel_public', 'organization_main_pocs') }}
    where
        _fivetran_deleted = false
        and {{ filter_out_test_profile_id('profile_id') }}
)

select *
from final
