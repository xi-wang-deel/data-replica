-- stg_deel_public__employment_cost_countries.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['daily']
  )
}}

with final as (
    select
        --primarykey
        id as country_id,

        --strings
        code as country_code,

        --booleans
        supports_automatic_quote as supports_automatic_quote_generation,
        is_published,

        --timestamps
        created_at,
        updated_at,

        --semi structured data
        additional_data

    from {{ source('deel_public', 'employment_cost_countries') }}
    where _fivetran_deleted = false
)

select *
from final
