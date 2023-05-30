-- stg_vitally_deel__category

{{
  config(
    materialized = 'view',
    schema = 'vitally_deel',
    tags = ['hourly'],
  )
}}

with final as (
    select
        -- IDs
        categoryid as category_id,

        -- Strings
        trim(regexp_replace(name, '[^[:ascii:]]')) as name,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at,
        dbt_updated_at

        -- JSON
    from {{ ref('vitally_api_category') }}
)

select *
from final
