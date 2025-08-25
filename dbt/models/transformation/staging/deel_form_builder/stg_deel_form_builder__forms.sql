-- stg_deel_form_builder__forms.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_form_builder',
    unique_key = 'form_id',
    tags = ['hourly','test-tag']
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

        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        flow_published_at::timestamp_tz as _fivetran_synced
        -- Semi-structured data

    from {{ source('deel_form_builder_stream', 'forms') }}
    where
        "_meta/op" != 'd'
)

select *
from final
