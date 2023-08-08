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
        created_at,
        updated_at

        --semi-structured

    from {{ source('deel_mobility', 'quote_item_types') }}
    where _fivetran_deleted = false
)

select *
from final

