-- stg_deel_form_builder__forms.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_form_builder',
    unique_key = 'form_id',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as form_id,
        creator_profile_id as creator_profile_public_id,
        organization_public_id,

        -- Strings
        status,
        name,
        description,
        product,
        creator_user_type,


        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps

        created_at,
        updated_at,
        _fivetran_synced
        -- Semi-structured data

    from {{ source('deel_form_builder', 'forms') }}
    where
        _fivetran_deleted = false
)

select *
from final
