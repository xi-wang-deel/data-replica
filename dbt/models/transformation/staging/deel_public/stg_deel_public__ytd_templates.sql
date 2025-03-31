-- stg_deel_public__ytd_templates.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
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

    from {{ source('deel_public', 'ytd_templates') }}
    where
        _fivetran_deleted = false
)

select *
from final
