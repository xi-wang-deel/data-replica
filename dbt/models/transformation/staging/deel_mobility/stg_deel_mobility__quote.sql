-- stg_deel_mobility__quote.sql

{{ config(
    materialized = 'view',
    schema = 'deel_mobility',
    tags = ['hourly']
) }}


with final as (
    select
        --ids
        id as quote_id,
        invoice_id,
        contract_id,
        process_id,

        --strings
        process_type,
        status,
        description,
        note,

        --numerics
        monthly_fee,


        --dates

        --timestamps
        created_at,
        updated_at,
        processed_at as quote_processed_at,
        accepted_at as quote_accepted_at

        --semi-structured

    from {{ source('deel_mobility', 'quotes') }}
    where _fivetran_deleted = false
)

select *
from final
