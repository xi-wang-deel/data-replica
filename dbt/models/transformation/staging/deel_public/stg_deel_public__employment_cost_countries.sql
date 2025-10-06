-- stg_deel_public__employment_cost_countries.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['daily','test-tag']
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
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,

        --semi structured data
        parse_json(additional_data) as additional_data

    from {{ source('deel_public_stream', 'employment_cost_countries') }}
    where "_meta/op" != 'd'
)

select *
from final
