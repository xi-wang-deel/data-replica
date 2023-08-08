-- stg_deel_mobility__quote_category.sql

{{ config(
    materialized = 'view',
    schema = 'deel_mobility',
    tags = ['hourly']
) }}


with final as (
    select
        --ids
        id as quote_category_id,
        parent_id as quote_category_parent_id,

        --strings
        name,
        tag,

        --numerics

        --dates

        --timestamps
        created_at,
        updated_at

        --semi-structured

    from {{ source('deel_mobility', 'quote_categories') }}
    where _fivetran_deleted = false
)

select *
from final
