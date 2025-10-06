-- stg_deel_mobility__quote_item_type_category

{{ config(
    materialized = 'view',
    schema = 'deel_mobility',
    tags = ['hourly']
) }}


with final as (
    select
        --ids
        {{ dbt_utils.generate_surrogate_key(['quote_item_type_id', 'quote_category_id']) }} as unique_key,
        quote_item_type_id,
        quote_category_id,

        --strings

        --numerics

        --dates

        --timestamps
        created_at::timestamp_ntz as created_at,
        updated_at::timestamp_ntz as updated_at

        --semi-structured

    from {{ source('deel_mobility_stream', 'quote_item_type_categories') }}
    where "_meta/op" != 'd'
)

select *
from final
