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
        created_at::timestamp_ntz as created_at,
        updated_at::timestamp_ntz as updated_at

        --semi-structured

    from {{ source('deel_mobility_stream', 'quote_categories') }}
    where "_meta/op" != 'd'
)

select *
from final
