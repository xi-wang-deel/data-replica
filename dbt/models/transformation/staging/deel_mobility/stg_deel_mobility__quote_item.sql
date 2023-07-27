-- stg_deel_mobility__quote_item.sql

{{ config(
    materialized = 'view',
    schema = 'deel_mobility',
    tags = ['hourly']
) }}


with final as (
    select
        --ids
        id as quote_item_id,
        quote_item_type_id,
        quote_id,

        --strings
        fee['currency'] as transaction_currency,

        --numerics
        fee['amount']::string as amount,

        --dates

        --timestamps
        created_at,
        updated_at,

        --semi-structured
        fee

    from {{ source('deel_mobility', 'quote_items') }}
    where _fivetran_deleted = false
)

select *
from final
