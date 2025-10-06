-- stg_deel_public__organization_settings.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    unique_key = 'organization_settings_id',
    tags = ['hourly']
  )
}}



with final as (
    select
        -- IDs
        id as organization_settings_id,
        organization_id,

        -- strings
        key,
        value,

        -- numerics

        -- booleans

        -- dates

        -- timestamps
        created_at,
        updated_at,
        _fivetran_synced

        -- semi-structured data

    from {{ source('deel_public', 'organization_settings') }}
    where
        _fivetran_deleted = false
)

select *
from final
