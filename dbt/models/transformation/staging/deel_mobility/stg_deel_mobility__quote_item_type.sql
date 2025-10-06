-- stg_deel_mobility__quote_item_type.sql

{{ config(
    materialized = 'view',
    schema = 'deel_mobility',
    tags = ['hourly']
) }}


with final as (
    select
        --ids
        id as quote_item_type_id,

        --strings
        name,
        description,
        report_type,

        --numerics

        --dates

        --timestamps
        created_at::timestamp_ntz as created_at,
        updated_at::timestamp_ntz as updated_at

        --semi-structured

    from {{ source('deel_mobility_stream', 'quote_item_types') }}
    where "_meta/op" != 'd'
)

select *
from final
