-- stg_deel_mobility__quote_item_type_category.sql

{{ config(
    materialized = 'view',
    schema = 'deel_mobility',
    tags = ['hourly']
) }}


with final as (
    select
        --ids
        quote_item_type_id,
        quote_category_id,

        --strings

        --numerics

        --dates

        --timestamps
        created_at,
        updated_at

        --semi-structured

    from {{ source('deel_mobility', 'quote_item_type_categories') }}
    where _fivetran_deleted = false
)

select *
from final
