-- stg_deel_public__ytd_templates.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['testing_tag','hourly']
  )
}}

with final as (
    select
        -- IDs
        id::string as template_id,


        -- Strings
        name as template_name,
        description as template_description,


        -- Numerics
        created_by as template_created_by_user_id,

        -- Booleans

        -- Dates
        created_at as template_created_at,
        updated_at as template_updated_at

        -- Timestamps

        -- Semi-structured data

    from {{ source('deel_public_stream', 'ytd_templates') }}
    where
        "_meta/op" != 'd'
)

select *
from final
